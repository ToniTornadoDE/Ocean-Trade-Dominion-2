## Journal des Spielstands: Einträge anhängen, Kürzen und `log_beginn`
## (GDD spielstand.md Regeln 9, 14; Formel `log_beginn`; ADR-0002 §2, §6, §11; Story 013).
##
## Ein Eintrag liegt im Store `journal` unter dem Schlüssel aus Log-Index und Generation
## ([method AdapterFormat.journal_schluessel]). Sein Wert: vier int64 in 8 Byte Little Endian
## (Log-Index, Generation, Länge des Wertbaums, Datenprüfsumme über den Wertbaum), danach das
## Kommando als Wertbaum. Die Kommandoart steht darin als Text, nie als Nummer (Befund K1).
##
## Einträge entfallen erst, wenn beide Plätze sie enthalten und beide Schreibvorgänge bestätigt
## sind (Regel 9): Das Journal merkt sich je Platz das bestätigte Log-Ende und kürzt bis zum
## kleineren der beiden Werte.
class_name Journal
extends RefCounted

## Ein Eintrag ist beendet. [param ergebnis] wie bei [signal SpeicherAdapter.fertig].
signal angehaengt(auftrag_id: int, log_index: int, ergebnis: StringName)

## Das Kürzen ist beendet; bei &"ok" fehlen die Einträge unter [param log_ende].
signal gekuerzt(auftrag_id: int, log_ende: int, ergebnis: StringName)

## Ergebnis eines gelungenen Auftrags (wie [constant FakeAdapter.OK]).
const OK: StringName = &"ok"

## Vorschlag für `journal_eintraege_max` (ADR-0002 §11, vorläufig). Nur Zähler und Protokoll.
const EINTRAEGE_MAX_VORSCHLAG: int = 1024

## Bytes der vier Kopffelder eines Eintragswerts.
const KOPF_BYTES: int = 32

## Größte Generation; als Obergrenze des Schlüssels beim Kürzen.
const GENERATION_MAX: int = 9223372036854775807


## Ein gelesener Eintragswert.
class Eintrag:
	extends RefCounted
	## true, wenn Länge und Prüfsumme stimmen und der Wertbaum lesbar ist.
	var ok: bool = false
	var log_index: int = 0
	var generation: int = 0
	## Das Kommando als Wertbaum (Tabelle mit `art`, `besitzer`, `zeitstempel`, `eingriff_id`,
	## `nutzdaten`).
	var kommando: Variant = null


## Ist der Spielstand gesperrt (ohne Speicher, gesperrt, Laden gescheitert)? Dann beginnt kein
## Eintrag und kein Kürzen; [method anhaengen] liefert -1 (Story 022). Der [Spielstand] setzt es.
var gesperrt: bool = false

var _adapter: SpeicherAdapter
var _zaehler: AuftragsZaehler
var _generation: int
var _schreiber: PlatzSchreiber
var _eintraege_max: int
# Platz (0 = A, 1 = B) -> bestätigtes Log-Ende; UNGUELTIG, wenn der Platz nichts enthält.
var _ende: Array[int] = [SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG]
# Auftrags-ID -> Log-Index der offenen Einträge.
var _offene: Dictionary = {}
var _kuerzen_id: int = -1
var _kuerzen_ziel: int = 0
# Log-Enden bis hierhin sind aus dem Store entfernt.
var _gekuerzt_bis: int = 0
# Log-Indizes der bestätigten Einträge, die noch im Store liegen (aufsteigend).
var _indizes: Array[int] = []
var _ueberschritten: bool = false
var _protokoll: PackedStringArray = PackedStringArray()


## [param adapter] ist der rohe Speicher, [param zaehler] der gemeinsame Zähler des
## [Spielstand], [param generation] die beanspruchte Generation. [param schreiber] ist der
## Platzschreiber (darf null sein): das Journal setzt dessen `eintrag_offen` und hört auf
## [signal PlatzSchreiber.platz_bestaetigt]. [param ende_a] und [param ende_b] sind die
## Log-Enden der geladenen Plätze. [param eintraege_max] ist `journal_eintraege_max`.
func _init(adapter: SpeicherAdapter, zaehler: AuftragsZaehler, generation: int,
		schreiber: PlatzSchreiber = null, ende_a: int = SicherungRegeln.UNGUELTIG,
		ende_b: int = SicherungRegeln.UNGUELTIG,
		eintraege_max: int = EINTRAEGE_MAX_VORSCHLAG) -> void:
	_adapter = adapter
	_zaehler = zaehler
	_generation = generation
	_schreiber = schreiber
	_ende = [ende_a, ende_b]
	_eintraege_max = eintraege_max
	_adapter.fertig.connect(_on_fertig)
	if _schreiber != null:
		_schreiber.platz_bestaetigt.connect(_on_platz_bestaetigt)


## `log_beginn` (GDD, Formel `log_beginn`): 0 mit [param log_voll], sonst das kleinste von
## [param log_ende], allen [param zwischenstand_starts] und allen [param auftrag_starts].
## Leere Mengen ergeben [param log_ende], also ein leeres `log`.
static func log_beginn(log_voll: bool, log_ende: int, zwischenstand_starts: Array[int],
		auftrag_starts: Array[int]) -> int:
	if log_voll:
		return 0
	var beginn: int = log_ende
	for start: int in zwischenstand_starts:
		beginn = mini(beginn, start)
	for start: int in auftrag_starts:
		beginn = mini(beginn, start)
	return beginn


## Das Log ab [param beginn]: die Einträge mit Log-Index von [param beginn] bis zum Ende. Der
## Log-Index eines Eintrags ist seine Stelle in [param log] (das Log beginnt bei 0).
static func log_ab(log: Array, beginn: int) -> Array:
	return log.slice(clampi(beginn, 0, log.size()))


## Baut den Eintragswert. Leer, wenn der Wertbaum nicht kodierbar ist (zum Beispiel ein
## Fließkommawert in den Nutzdaten).
static func eintrag_bauen(log_index: int, generation: int, kommando: Kommando) -> PackedByteArray:
	var baum: Dictionary = {
		"art": String(kommando.art),
		"besitzer": kommando.besitzer,
		"zeitstempel": kommando.zeitstempel,
		"eingriff_id": kommando.eingriff_id,
		"nutzdaten": kommando.nutzdaten,
	}
	var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(baum)
	if not kodiert.ok:
		return PackedByteArray()
	var aus: PackedByteArray = PackedByteArray()
	aus.resize(KOPF_BYTES)
	aus.encode_s64(0, log_index)
	aus.encode_s64(8, generation)
	aus.encode_s64(16, kodiert.bytes.size())
	aus.encode_s64(24, DatenPruefsumme.ueber_bytes(kodiert.bytes))
	aus.append_array(kodiert.bytes)
	return aus


## Liest einen Eintragswert und prüft Länge und Prüfsumme.
static func eintrag_lesen(bytes: PackedByteArray) -> Eintrag:
	var eintrag: Eintrag = Eintrag.new()
	if bytes.size() < KOPF_BYTES:
		return eintrag
	eintrag.log_index = bytes.decode_s64(0)
	eintrag.generation = bytes.decode_s64(8)
	var laenge: int = bytes.decode_s64(16)
	if laenge != bytes.size() - KOPF_BYTES:
		return eintrag
	var baum: PackedByteArray = bytes.slice(KOPF_BYTES)
	if DatenPruefsumme.ueber_bytes(baum) != bytes.decode_s64(24):
		return eintrag
	var gelesen: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(baum)
	if not gelesen.ok:
		return eintrag
	eintrag.kommando = gelesen.wert
	eintrag.ok = true
	return eintrag


## Hängt den Eintrag für [param kommando] an und liefert die Auftrags-ID. Das Ergebnis kommt
## über [signal angehaengt]. Ist der Wertbaum nicht kodierbar, beginnt keine Transaktion und
## [signal angehaengt] meldet &"gescheitert". Nie abgelehnt, auch über `journal_eintraege_max`
## (ADR-0002 §11: nur Zähler und Protokoll); -1, wenn keine ID mehr frei ist oder [member gesperrt] wahr ist.
func anhaengen(log_index: int, kommando: Kommando) -> int:
	if gesperrt:
		return -1
	var id: int = _zaehler.naechste()
	if id < 0:
		return -1
	var wert: PackedByteArray = eintrag_bauen(log_index, _generation, kommando)
	if wert.is_empty():
		angehaengt.emit(id, log_index, &"gescheitert")
		return id
	# Zustand vor dem Aufruf setzen: der Fake meldet noch innerhalb des Aufrufs.
	_offene[id] = log_index
	_eintrag_offen_setzen()
	_adapter.schreiben(id, AdapterFormat.STORE_JOURNAL,
			AdapterFormat.journal_schluessel(log_index, _generation), wert, _generation)
	return id


## Ist ein Eintrag offen (angehängt, noch nicht bestätigt)?
func eintrag_offen() -> bool:
	return not _offene.is_empty()


## Anzahl der bestätigten Einträge, die noch im Store liegen.
func eintraege_zahl() -> int:
	return _indizes.size()


## Liegt die Zahl der Einträge über `journal_eintraege_max`? Nur Auskunft, nichts wird abgelehnt.
func ueber_grenze() -> bool:
	return _ueberschritten


## Protokollzeilen, je eine, wenn die Zahl der Einträge die Grenze überschreitet.
func protokoll() -> PackedStringArray:
	return _protokoll


## Bis hierhin (ausschließlich) sind die Einträge aus dem Store entfernt.
func gekuerzt_bis() -> int:
	return _gekuerzt_bis


## Das bestätigte Log-Ende des Platzes ([param platz] 0 = A, 1 = B); UNGUELTIG, wenn keines.
func platz_ende(platz: int) -> int:
	return _ende[platz]


func _on_platz_bestaetigt(platz: int, log_ende: int) -> void:
	_ende[platz] = log_ende
	_kuerzen_versuchen()


# Kürzt bis zum kleineren der beiden bestätigten Log-Enden (Regel 9). Ein ungültiger Platz
# (UNGUELTIG = -1) hält alles zurück. Läuft schon ein Kürzen, folgt der nächste Versuch an
# dessen erfolgreichem Ende.
func _kuerzen_versuchen() -> void:
	if gesperrt:
		return
	if _kuerzen_id >= 0:
		return
	var ziel: int = mini(_ende[0], _ende[1])
	if ziel <= _gekuerzt_bis:
		return
	var id: int = _zaehler.naechste()
	if id < 0:
		return
	_kuerzen_id = id
	_kuerzen_ziel = ziel
	_adapter.loeschen_bis(id, AdapterFormat.STORE_JOURNAL,
			AdapterFormat.journal_schluessel(ziel - 1, GENERATION_MAX), _generation)


func _eintrag_offen_setzen() -> void:
	if _schreiber != null:
		_schreiber.eintrag_offen = not _offene.is_empty()


func _on_fertig(auftrag_id: int, ergebnis: StringName, _daten: PackedByteArray) -> void:
	if _offene.has(auftrag_id):
		var log_index: int = _offene[auftrag_id] as int
		_offene.erase(auftrag_id)
		_eintrag_offen_setzen()
		if ergebnis == OK:
			_indizes.append(log_index)
			_grenze_pruefen()
		angehaengt.emit(auftrag_id, log_index, ergebnis)
	elif auftrag_id == _kuerzen_id:
		var ziel: int = _kuerzen_ziel
		_kuerzen_id = -1
		if ergebnis == OK:
			_gekuerzt_bis = ziel
			var rest: Array[int] = []
			for i: int in _indizes:
				if i >= ziel:
					rest.append(i)
			_indizes = rest
			if _indizes.size() <= _eintraege_max:
				_ueberschritten = false
		gekuerzt.emit(auftrag_id, ziel, ergebnis)
		# Nach einem Fehler folgt der nächste Versuch erst mit dem nächsten bestätigten Platz;
		# sonst drehte sich ein dauerhaft scheiternder Store im Kreis.
		if ergebnis == OK:
			_kuerzen_versuchen()


func _grenze_pruefen() -> void:
	if _indizes.size() > _eintraege_max and not _ueberschritten:
		_ueberschritten = true
		_protokoll.append("journal_eintraege_max %d überschritten: %d Einträge" % [
				_eintraege_max, _indizes.size()])
