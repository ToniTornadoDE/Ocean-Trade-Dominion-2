## Export `LWEX` aus den zuletzt bestätigten oder geladenen Bytes (GDD spielstand.md Regel 15;
## ADR-0002 §13; Story 016).
##
## Reine Byte-Logik im Speicher des Tabs: kein Adapter, kein Kern, keine Regeldaten, kein
## Warten. Der Host (oder das Laden und das Schreiben) meldet die Bytes mit [method platz_merken]
## und [method eintrag_merken]; [method exportieren] liest nur diesen Stand. Eine offene
## Transaktion ändert ihn nicht, solange sie nicht bestätigt ist.
##
## Gültiger Block (`LWEX`): Kennung (4 Byte), dann int64 Little Endian: Formatversion, Länge des
## ganzen Blocks, Datenprüfsumme (Feld zählt als Nullen), Länge des Platzes, Anzahl der
## Journal-Einträge; dann der Platz bytegleich und je Eintrag Länge (int64) und Bytes.
##
## Rohexport (`LWRO`, ohne gültigen Platz; Eigenentscheidung, die ADR legt ihn nicht fest):
## Kennung, dann int64: Formatversion, Länge, Datenprüfsumme, Länge von Platz A, Länge von
## Platz B, Anzahl der Einträge; dann Platz A, Platz B und alle Einträge unverändert, je mit Länge.
class_name SpielstandExport
extends RefCounted

## Kennung des Exportblocks.
const KENNUNG: PackedByteArray = [0x4C, 0x57, 0x45, 0x58]
## Kennung des Rohexports.
const KENNUNG_ROH: PackedByteArray = [0x4C, 0x57, 0x52, 0x4F]
## Formatversion von `LWEX` und `LWRO`.
const FORMAT_VERSION: int = 1
## Länge des Kopfes von `LWEX` in Byte (Kennung plus fünf int64).
const KOPF_BYTES: int = 44
## Länge des Kopfes des Rohexports in Byte (Kennung plus sechs int64).
const KOPF_ROH_BYTES: int = 52
## Versatz des Prüfsummenfelds in beiden Blöcken.
const OFFSET_PRUEFSUMME: int = 20
## Platzname A.
const PLATZ_A: StringName = &"A"
## Platzname B.
const PLATZ_B: StringName = &"B"
## Sekunden eines Eintags für die Datumsrechnung des Dateinamens.
const SEKUNDEN_JE_EINTAG: int = 86400


## Ein gemerkter Journal-Eintrag mit dem Schlüssel, unter dem er im Store liegt.
class Eintrag:
	extends RefCounted
	var log_index: int = 0
	var generation: int = 0
	var bytes: PackedByteArray = PackedByteArray()


# Platz 0 = A, 1 = B: Bytes und Log-Ende.
var _plaetze: Array[PackedByteArray] = [PackedByteArray(), PackedByteArray()]
var _log_enden: Array[int] = [0, 0]
# Schlüssel "log_index:generation" -> Eintrag.
var _eintraege: Dictionary = {}


## Merkt die Bytes eines bestätigten oder geladenen Platzes ([param name] &"A" oder &"B").
## [param log_ende] ist das Log-Ende dieses Platzes (Einträge ab diesem Index folgen ihm).
## Ein späterer Aufruf für denselben Platz ersetzt den früheren. Andere Namen werden ignoriert.
func platz_merken(name: StringName, bytes: PackedByteArray, log_ende: int) -> void:
	var platz: int = _platz_index(name)
	if platz < 0:
		return
	_plaetze[platz] = bytes.duplicate()
	_log_enden[platz] = log_ende


## Merkt die Bytes eines bestätigten oder geladenen Journal-Eintrags unter seinem Schlüssel
## ([param log_index], [param generation]). Auch ein beschädigter Wert wird gemerkt: Er
## begrenzt den Export und geht in den Rohexport.
func eintrag_merken(log_index: int, generation: int, bytes: PackedByteArray) -> void:
	var eintrag: Eintrag = Eintrag.new()
	eintrag.log_index = log_index
	eintrag.generation = generation
	eintrag.bytes = bytes.duplicate()
	_eintraege["%d:%d" % [log_index, generation]] = eintrag


## Vergisst die Einträge unterhalb von [param log_ende] (das Journal hat sie gekürzt).
func eintraege_bis_vergessen(log_ende: int) -> void:
	for schluessel: String in _eintraege.keys():
		var eintrag: Eintrag = _eintraege[schluessel]
		if eintrag.log_index < log_ende:
			_eintraege.erase(schluessel)


## Gilt ein Platz? Falsch heißt: [method exportieren] liefert den Rohexport.
func hat_gueltigen_platz() -> bool:
	return _gewaehlter_platz() != null


## Baut den Block aus dem gemerkten Stand: `LWEX` mit dem neuesten gültigen Platz und genau
## den Einträgen, die das Laden wiedergäbe (Regel 15), sonst den Rohexport. Wartet nie.
func exportieren() -> PackedByteArray:
	var platz: LadePipeline.GelesenerPlatz = _gewaehlter_platz()
	if platz == null:
		return _roh_bauen()
	var platz_bytes: PackedByteArray = platz.roh_bytes
	var gueltige: Array[Eintrag] = _gueltige_eintraege(
			_log_enden[0 if platz.name == PLATZ_A else 1], platz.journal_basis)
	var rumpf: PackedByteArray = platz_bytes.duplicate()
	for eintrag: Eintrag in gueltige:
		rumpf.append_array(_int64(eintrag.bytes.size()))
		rumpf.append_array(eintrag.bytes)
	var block: PackedByteArray = KENNUNG.duplicate()
	block.append_array(_int64(FORMAT_VERSION))
	block.append_array(_int64(KOPF_BYTES + rumpf.size()))
	block.append_array(_int64(0))
	block.append_array(_int64(platz_bytes.size()))
	block.append_array(_int64(gueltige.size()))
	block.append_array(rumpf)
	return _pruefsumme_setzen(block)


## Prüft einen Importblock auf einer Kopie und vergleicht ihn mit dem gemerkten Stand
## (Regel 16; Story 018). Schreibt nichts. [param fachabschnitte] und [param quellen] sind die
## Ports der Ladereihenfolge Schritt 5; die Logik steht in [ImportPruefung].
func importieren_pruefen(block: PackedByteArray,
		fachabschnitte: Array[AbschnittMigration.Fachabschnitt] = [],
		quellen: Dictionary = {}) -> ImportPruefung:
	return ImportPruefung.pruefen(block, self, fachabschnitte, quellen)


## Der Platz, den das Laden wählte (null ohne gültigen Platz); für den Vergleich des Imports.
func gewaehlter_platz() -> LadePipeline.GelesenerPlatz:
	return _gewaehlter_platz()


## Datenprüfsumme eines Blocks: über den Block mit dem Prüfsummenfeld als Nullen.
static func pruefsumme_fuer(block: PackedByteArray) -> int:
	if block.size() < OFFSET_PRUEFSUMME + DatenPruefsumme.FELD_BYTES:
		return DatenPruefsumme.ueber_bytes(block)
	var kopie: PackedByteArray = block.duplicate()
	for i: int in DatenPruefsumme.FELD_BYTES:
		kopie[OFFSET_PRUEFSUMME + i] = 0
	return DatenPruefsumme.ueber_bytes(kopie)


## Base64-Text eines Blocks (Spielstand Regel 15, AC-11): derselbe Block wie die Datei, ohne
## Zeilenumbrüche. Ein leerer Block ergibt den leeren Text, ohne `raw_to_base64` aufzurufen
## (ADR-0002 §5, Wächter gegen die Engine-Fehlerzeile).
static func text_aus_block(block: PackedByteArray) -> String:
	if block.is_empty():
		return ""
	return Marshalls.raw_to_base64(block)


## Block aus einem Base64-Text; der leere Text ergibt einen leeren Block ohne Dekodieren.
static func block_aus_text(text: String) -> PackedByteArray:
	if text.is_empty():
		return PackedByteArray()
	return Marshalls.base64_to_raw(text)


## Dateiname des Exports: `otd-JJJJ-MM-TT.otd`, beim Rohexport
## `otd-roh-JJJJ-MM-TT.otd` (Regel 15, AC-27). Das Datum ist die lokale Zeit:
## Sekunden aus [param uhr] plus [param versatz_s] (Zeitzonenversatz, Osten positiv, vom Host
## beim Export übergeben). Kein Zugriff auf Systemzeit.
static func dateiname(uhr: UhrPort, versatz_s: int, roh: bool = false) -> String:
	var lokal_s: int = uhr.jetzt_s() + versatz_s
	var anzahl_eintage: int = (lokal_s - posmod(lokal_s, SEKUNDEN_JE_EINTAG)) / SEKUNDEN_JE_EINTAG
	var datum: Array[int] = _datum_aus_zaehlung(anzahl_eintage)
	var vorsatz: String = "otd-roh-" if roh else "otd-"
	return "%s%04d-%02d-%02d.otd" % [vorsatz, datum[0], datum[1], datum[2]]


## Bürgerliches Datum [Jahr, Monat, Tag im Monat] aus der Zählung ganzer Eintage seit
## 1970-01-01 (proleptisch gregorianisch, nur Ganzzahlen).
static func _datum_aus_zaehlung(zaehlung: int) -> Array[int]:
	var z: int = zaehlung + 719468
	var zyklus: int = (z - posmod(z, 146097)) / 146097
	var im_zyklus: int = z - zyklus * 146097
	var jahr_im_zyklus: int = (im_zyklus - im_zyklus / 1460 + im_zyklus / 36524
			- im_zyklus / 146096) / 365
	var jahr: int = jahr_im_zyklus + zyklus * 400
	var im_jahr: int = im_zyklus - (365 * jahr_im_zyklus + jahr_im_zyklus / 4
			- jahr_im_zyklus / 100)
	var mp: int = (5 * im_jahr + 2) / 153
	var im_monat: int = im_jahr - (153 * mp + 2) / 5 + 1
	var monat: int = mp + 3 if mp < 10 else mp - 9
	if monat <= 2:
		jahr += 1
	return [jahr, monat, im_monat]


func _platz_index(name: StringName) -> int:
	if name == PLATZ_A:
		return 0
	if name == PLATZ_B:
		return 1
	return -1


func _gewaehlter_platz() -> LadePipeline.GelesenerPlatz:
	var a: LadePipeline.GelesenerPlatz = null
	var b: LadePipeline.GelesenerPlatz = null
	if not _plaetze[0].is_empty():
		a = LadePipeline.platz_pruefen(PLATZ_A, _plaetze[0])
	if not _plaetze[1].is_empty():
		b = LadePipeline.platz_pruefen(PLATZ_B, _plaetze[1])
	return LadePipeline.platz_waehlen(a, b)


# Regel 15: Log-Index ab dem Log-Ende des Platzes, Generation mindestens journal_basis, je
# Log-Index die höchste Generation, aufsteigend, bis vor den ersten beschädigten Eintrag.
func _gueltige_eintraege(log_ende: int, journal_basis: int) -> Array[Eintrag]:
	var je_index: Dictionary = {}
	for eintrag: Eintrag in _eintraege.values():
		if eintrag.log_index < log_ende or eintrag.generation < journal_basis:
			continue
		if not je_index.has(eintrag.log_index) \
				or (je_index[eintrag.log_index] as Eintrag).generation < eintrag.generation:
			je_index[eintrag.log_index] = eintrag
	var indizes: Array = je_index.keys()
	indizes.sort()
	var aus: Array[Eintrag] = []
	var generation: int = journal_basis
	for index: int in indizes:
		var eintrag: Eintrag = je_index[index]
		# Rest hinter einer abgeschnittenen Stelle, wie [method JournalLeser.auswaehlen].
		if eintrag.generation < generation:
			continue
		generation = eintrag.generation
		var gelesen: Journal.Eintrag = Journal.eintrag_lesen(eintrag.bytes)
		if not gelesen.ok or gelesen.log_index != eintrag.log_index \
				or gelesen.generation != eintrag.generation:
			break
		aus.append(eintrag)
	return aus


func _roh_bauen() -> PackedByteArray:
	var alle: Array = _eintraege.values()
	alle.sort_custom(func(x: Eintrag, y: Eintrag) -> bool:
		return x.log_index < y.log_index or (x.log_index == y.log_index and x.generation < y.generation))
	var rumpf: PackedByteArray = _plaetze[0].duplicate()
	rumpf.append_array(_plaetze[1])
	for eintrag: Eintrag in alle:
		rumpf.append_array(_int64(eintrag.bytes.size()))
		rumpf.append_array(eintrag.bytes)
	var block: PackedByteArray = KENNUNG_ROH.duplicate()
	block.append_array(_int64(FORMAT_VERSION))
	block.append_array(_int64(KOPF_ROH_BYTES + rumpf.size()))
	block.append_array(_int64(0))
	block.append_array(_int64(_plaetze[0].size()))
	block.append_array(_int64(_plaetze[1].size()))
	block.append_array(_int64(alle.size()))
	block.append_array(rumpf)
	return _pruefsumme_setzen(block)


func _pruefsumme_setzen(block: PackedByteArray) -> PackedByteArray:
	block.encode_s64(OFFSET_PRUEFSUMME, pruefsumme_fuer(block))
	return block


static func _int64(wert: int) -> PackedByteArray:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(8)
	bytes.encode_s64(0, wert)
	return bytes
