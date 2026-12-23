## Ladepipeline, Schritte 1 bis 3 (ADR-0002 §9, Spielstand Regel 11): Regeldaten prüfen,
## Generation beanspruchen, beide Plätze und den Store `klein` lesen, Platz wählen.
##
## Die Reihenfolge ist fest. Vor dem Beanspruchen liest die Pipeline keinen Platz; sie
## ruft in diesen Schritten kein Fachsystem und keine Eigenabschnitt-Quelle auf und
## schreibt nichts außer dem Beanspruchen selbst. Aufträge laufen über die Signale des
## [SpeicherAdapter], ohne Warteschleife; der Fake meldet noch innerhalb des Aufrufs,
## der Web-Adapter später. [signal fertig] kommt genau einmal, [method ergebnis] liefert
## danach dasselbe Objekt.
class_name LadePipeline
extends RefCounted

## Das Laden ist abgeschlossen (mit Erfolg oder einem Grund zum Scheitern).
signal fertig(ergebnis: Ergebnis)

## Wie die Schritte 1 bis 3 endeten.
enum Status {
	## Ein Platz ist gewählt.
	GEWAEHLT,
	## Klasse A der Regeldaten ist ungültig; es wurde nichts geschrieben, auch keine Generation.
	REGELDATEN_UNGUELTIG,
	## Beanspruchen scheiterte (Story 022 wertet es aus, §17).
	BEANSPRUCHEN_GESCHEITERT,
	## Eines der Lesen scheiterte oder die Antwort war unbrauchbar.
	LESEN_GESCHEITERT,
	## Beide Plätze fehlen: neue Welt.
	LEER,
	## Mindestens ein Platz ist da, aber keiner ist gültig.
	BESCHAEDIGT,
	## Schritt 5: ein Abschnitt ist neuer als der Build oder ein Schlüssel ist unbekannt.
	BITTE_AKTUALISIEREN,
	## Schritt 5: eine Migration scheiterte oder ein Abschnitt fehlt ohne vorgesehenen Startzustand.
	MIGRATION_GESCHEITERT,
}

## Platzname im Store `plaetze` (ADR-0002 §2).
const PLATZ_A: String = "A"
## Platzname im Store `plaetze` (ADR-0002 §2).
const PLATZ_B: String = "B"
## Text-Schlüssel von `zuletzt_aktiv` im Store `klein`.
const SCHLUESSEL_ZULETZT_AKTIV: String = "zuletzt_aktiv"
## Text-Schlüssel der Zielzeit im Store `klein`.
const SCHLUESSEL_ZIELZEIT: String = "zielzeit"

# Kopffelder nach Index (PlatzFormat: Kennung, dann zwölf int64 Little Endian).
const _F_FORMAT: int = 0
const _F_SCHEMA: int = 1
const _F_REGELDATEN: int = 2
const _F_GENERATION: int = 3
const _F_JOURNAL_BASIS: int = 4
const _F_NUMMER: int = 5
const _F_SPIELZEIT: int = 6
const _F_SICHERUNGSZEIT: int = 7
const _F_GRUENDUNGSZEIT: int = 8
const _F_LAENGE: int = 9
const _F_PRUEFSUMME: int = 10

## Höchste Zahl gelesener Zwischenstand-Datensätze (ADR-0015, Regeldaten `zwischenstand_max`); gilt, bis der Aufrufer
## [method zwischenstand_max_setzen] ruft. Behalten werden die jüngsten (größtes `t_z`).
const ZWISCHENSTAND_MAX_VORSCHLAG: int = 2

## Ursache von L10 fürs Protokoll (ADR-0002 §17): die Datenbank ließ sich nicht öffnen.
const URSACHE_KEINE_DATENBANK: StringName = &"keine_datenbank"
## Ursache von L10 fürs Protokoll: das Beanspruchen scheiterte auch im zweiten Versuch.
const URSACHE_BEANSPRUCHEN_GESCHEITERT: StringName = &"beanspruchen_gescheitert"

enum _Schritt { RUHT, BEANSPRUCHEN, WIEDEROEFFNEN, PLAETZE_LESEN, KLEIN_LESEN, JOURNAL_LESEN, ENDE }


## Ein gelesener und geprüfter Platz.
class GelesenerPlatz:
	extends RefCounted
	## &"A" oder &"B".
	var name: StringName = &""
	## Der Block im Format dieses Builds; bei älterer Formatversion der migrierte (Schritt 4),
	## sonst der Block unverändert.
	var bytes: PackedByteArray = PackedByteArray()
	## Der Block genau so, wie er gelesen wurde (bei älterer Formatversion nicht migriert).
	var roh_bytes: PackedByteArray = PackedByteArray()
	## Formatversion von [member bytes], nach der Migration immer PlatzFormat.FORMAT_VERSION.
	var formatversion: int = 0
	## Schema-Version des Zustands.
	var schema_version: int = 0
	## Version der Regeldaten beim Sichern.
	var regeldaten_version: int = 0
	## Generation, mit der der Platz geschrieben wurde.
	var generation: int = 0
	## Log-Index, ab dem das Journal nach diesem Platz gilt.
	var journal_basis: int = 0
	## Sicherungsnummer aus dem Kopf.
	var sicherungsnummer: int = 0
	## Spielzeit in Sekunden aus dem Kopf.
	var spielzeit: int = 0
	## Sicherungszeit in Unix-Sekunden; 0 heißt „unbekannt“ (auch nach der Formatmigration).
	var sicherungszeit: int = 0
	## Spielzeit der Gründung in Unix-Sekunden; 0 heißt „unbekannt“, auch bei einem älteren Platz ohne das Feld.
	var gruendungszeit: int = 0


## Ergebnis der Schritte 1 bis 3.
class Ergebnis:
	extends RefCounted
	## Wie die Schritte 1 bis 3 endeten.
	var status: LadePipeline.Status = LadePipeline.Status.LEER
	## Beanspruchte Generation; 0, solange nicht beansprucht.
	var generation: int = 0
	## Wert der gelesenen Marke `ersetzen_offen` (Generation); -1, wenn keine da war (§18).
	var marke_generation: int = -1
	## Wert der gelesenen Marke `import_geladen` (Generation); -1, wenn keine da war (§19).
	var import_generation: int = -1
	## Der gewählte Platz; nur bei GEWAEHLT gesetzt.
	var platz: LadePipeline.GelesenerPlatz = null
	## Ergebniswert des Adapters bei Scheitern, sonst &"".
	var adapter_ergebnis: StringName = &""
	## Bei [constant Status.BEANSPRUCHEN_GESCHEITERT] ohne Wächterkonflikt: [constant URSACHE_KEINE_DATENBANK]
	## oder [constant URSACHE_BEANSPRUCHEN_GESCHEITERT] (nur fürs Protokoll, L10 bleibt gleich); sonst &"".
	var ursache: StringName = &""
	## Aus `klein`; -1, wenn der Eintrag fehlt (§9 Schritt 3).
	var zuletzt_aktiv: int = -1
	## Aus `klein`; -1, wenn der Eintrag fehlt.
	var zielzeit: int = -1
	## Ergebnis von Schritt 5; null, solange Schritt 5 nicht lief ([method abschnitte_setzen]).
	var migration: AbschnittMigration.Ergebnis = null
	## Build-Version je Fachabschnitt (Schlüssel als StringName); die migrierten Werte tragen diese Version.
	## Gesetzt mit [member migration].
	var versionen: Dictionary = {}
	## Zwischenstand-Datensätze aus `plaetze` (ADR-0015): t_z auf den Block ([PackedByteArray]). Gelesen in derselben
	## Lesetransaktion wie die Plätze; ein Datensatz mit falscher Datenprüfsumme fehlt.
	var zwischenstaende: Dictionary = {}
	## Alle Einträge des Stores `journal` in Schlüsselreihenfolge (Schritt 6), noch ohne Auswahl; nur bei GEWAEHLT. Die
	## Auswahl nach Log-Ende und `journal_basis` trifft [method JournalLeser.auswaehlen] beim Bauen des [LadeStand].
	var journal: Array[JournalWiedergabe.Eintrag] = []
	## Versuchsmarken aus `klein`, je Auftrag `[t_z, eingriff_id, versuche]`; leer ohne gültige Marke.
	var kontroll_versuche: Array[PackedInt64Array] = []


	## Fehlen Einträge (ADR-0002 §18)? Wahr nur, wenn ein Platz gewählt wurde, die Marke
	## `ersetzen_offen` bestand und der gewählte Platz ihre Generation trägt. Trägt er eine
	## andere, scheiterte schon der erste Platz: die alte Welt gilt, es fehlt nichts.
	## Der Kern setzt damit [member LadeErgebnis.eintraege_fehlen] (nur bei L1).
	func eintraege_fehlen() -> bool:
		return status == LadePipeline.Status.GEWAEHLT and platz != null \
				and marke_generation >= 0 and platz.generation == marke_generation


	## Ist ein Import geladen (ADR-0002 §19)? Wahr nur, wenn ein Platz gewählt wurde, die Marke `import_geladen`
	## bestand und der gewählte Platz ihre Generation trägt. Der Spielstand setzt damit
	## [member LadeErgebnis.import_geladen] (nur bei L1).
	func import_geladen() -> bool:
		return status == LadePipeline.Status.GEWAEHLT and platz != null \
				and import_generation >= 0 and platz.generation == import_generation


var _adapter: SpeicherAdapter
var _pruefer: RegeldatenPruefer
var _naechste_id: int
var _offene_id: int = -1
var _schritt: _Schritt = _Schritt.RUHT
var _ergebnis: Ergebnis = Ergebnis.new()
var _plaetze_antwort: AdapterFormat.LesenAntwort = null
var _gewaehlt: GelesenerPlatz = null
var _fachabschnitte: Array[AbschnittMigration.Fachabschnitt] = []
var _quellen: Dictionary = {}
var _schritt5: bool = false
var _wiederholt: bool = false
var _zwischenstand_max: int = ZWISCHENSTAND_MAX_VORSCHLAG
# Höchstzahl der Kontrollverläufe eines Fensters: je Eingriff und Investition einer, dazu der Verlauf ohne alle.
var _verlaeufe_je_fenster: int = KontrollPlaner.VORGABE_EINGRIFFE + KontrollPlaner.VORGABE_INVESTITIONEN + 1


## [param adapter] ist der rohe Speicher, [param pruefer] der Port zu Schritt 1,
## [param erste_auftrag_id] die erste Auftrags-ID, die die Pipeline vergibt.
func _init(adapter: SpeicherAdapter, pruefer: RegeldatenPruefer, erste_auftrag_id: int = 1) -> void:
	_adapter = adapter
	_pruefer = pruefer
	_naechste_id = erste_auftrag_id


## Schaltet Schritt 5 ein (Story 014): Nach der Platzwahl prüft und migriert die Pipeline die
## Abschnitte auf einer Kopie. [param quellen] bildet `einstieg`, `logbuch`, `messung` und
## `prognose` auf ihre [EigenabschnittQuelle] ab. Vor [method starten] aufrufen; ohne diesen
## Aufruf endet die Pipeline nach Schritt 3.
func abschnitte_setzen(fachabschnitte: Array[AbschnittMigration.Fachabschnitt], quellen: Dictionary) -> void:
	_fachabschnitte = fachabschnitte
	_quellen = quellen
	_schritt5 = true


## Setzt die Obergrenze der gelesenen Zwischenstand-Datensätze (Regeldaten `zwischenstand_max`, mindestens 1). Vor [method starten].
func zwischenstand_max_setzen(wert: int) -> void:
	_zwischenstand_max = maxi(1, wert)


## Setzt die Höchstzahl der Kontrollverläufe eines Fensters (Regeldaten, mindestens 1). Mal der Obergrenze der Zwischenstände
## begrenzt sie die Liste der Versuchsmarken (ADR-0015 Regel 3). Vor [method starten].
func verlaeufe_je_fenster_setzen(wert: int) -> void:
	_verlaeufe_je_fenster = maxi(1, wert)


## Startet das Laden; ein zweiter Aufruf tut nichts. Das Ergebnis kommt über [signal fertig].
func starten() -> void:
	if _schritt != _Schritt.RUHT:
		return
	if not _pruefer.klasse_a_gueltig():
		_ende(Status.REGELDATEN_UNGUELTIG)
		return
	_adapter.fertig.connect(_on_fertig)
	_beanspruchen_senden()


## Das Ergebnis; erst nach [signal fertig] sinnvoll.
func ergebnis() -> Ergebnis:
	return _ergebnis


## Prüft einen Platz: Kennung, Formatversion ([constant PlatzFormat.FORMAT_VERSION]),
## Länge und Datenprüfsumme. Liefert null, wenn er nicht gilt. Ein Block älterer Formatversion
## wird zuerst migriert ([FormatMigration], Schritt 4). Ein Block mit neuerer Formatversion
## liefert null; [method _platz_auswerten] erkennt ihn vorher. Ein halb geschriebener Platz
## fällt an Länge oder Prüfsumme durch.
static func platz_pruefen(name: StringName, gelesen: PackedByteArray) -> GelesenerPlatz:
	var bytes: PackedByteArray = gelesen
	if FormatMigration.ist_aelter(gelesen):
		bytes = FormatMigration.migrieren(gelesen)
	if bytes.size() < PlatzFormat.KOPF_BYTES:
		return null
	if bytes.slice(0, PlatzFormat.KENNUNG.size()) != PlatzFormat.KENNUNG:
		return null
	var formatversion: int = _feld(bytes, _F_FORMAT)
	if formatversion != PlatzFormat.FORMAT_VERSION:
		return null
	if _feld(bytes, _F_LAENGE) != bytes.size():
		return null
	if _feld(bytes, _F_PRUEFSUMME) != DatenPruefsumme.fuer_platz(bytes):
		return null
	var platz: GelesenerPlatz = GelesenerPlatz.new()
	platz.name = name
	platz.bytes = bytes
	platz.roh_bytes = gelesen
	platz.formatversion = formatversion
	platz.schema_version = _feld(bytes, _F_SCHEMA)
	platz.regeldaten_version = _feld(bytes, _F_REGELDATEN)
	platz.generation = _feld(bytes, _F_GENERATION)
	platz.journal_basis = _feld(bytes, _F_JOURNAL_BASIS)
	platz.sicherungsnummer = _feld(bytes, _F_NUMMER)
	platz.spielzeit = _feld(bytes, _F_SPIELZEIT)
	platz.sicherungszeit = _feld(bytes, _F_SICHERUNGSZEIT)
	platz.gruendungszeit = _feld(bytes, _F_GRUENDUNGSZEIT)
	return platz


## Wählt unter zwei Plätzen (null = ungültig): höchste Sicherungsnummer, dann höhere
## Generation, dann Platz A (Regel 11). Beide null ergibt null.
static func platz_waehlen(a: GelesenerPlatz, b: GelesenerPlatz) -> GelesenerPlatz:
	if a == null:
		return b
	if b == null:
		return a
	if b.sicherungsnummer != a.sicherungsnummer:
		return b if b.sicherungsnummer > a.sicherungsnummer else a
	if b.generation != a.generation:
		return b if b.generation > a.generation else a
	return a


static func _feld(bytes: PackedByteArray, index: int) -> int:
	return bytes.decode_s64(4 + 8 * index)


func _auftrag_vergeben() -> void:
	_offene_id = _naechste_id
	_naechste_id += 1


func _on_fertig(auftrag_id: int, ergebnis_wert: StringName, daten: PackedByteArray) -> void:
	if auftrag_id != _offene_id or _schritt == _Schritt.RUHT or _schritt == _Schritt.ENDE:
		return
	if ergebnis_wert != &"ok":
		_ergebnis.adapter_ergebnis = ergebnis_wert
		if _schritt == _Schritt.WIEDEROEFFNEN:
			_ergebnis.ursache = URSACHE_KEINE_DATENBANK
			_ende(Status.BEANSPRUCHEN_GESCHEITERT)
			return
		if _schritt == _Schritt.BEANSPRUCHEN and ergebnis_wert != &"woanders_geoeffnet":
			if not _wiederholt:
				_wiederholen()
				return
			_ergebnis.ursache = URSACHE_BEANSPRUCHEN_GESCHEITERT
		_ende(Status.BEANSPRUCHEN_GESCHEITERT if _schritt == _Schritt.BEANSPRUCHEN
				else Status.LESEN_GESCHEITERT)
		return
	match _schritt:
		_Schritt.WIEDEROEFFNEN:
			_beanspruchen_senden()
		_Schritt.BEANSPRUCHEN:
			_ergebnis.generation = AdapterFormat.bytes_zu_int(daten, 0)
			if daten.size() >= 16:
				_ergebnis.marke_generation = AdapterFormat.bytes_zu_int(daten, 8)
			if daten.size() >= 24:
				_ergebnis.import_generation = AdapterFormat.bytes_zu_int(daten, 16)
			_schritt = _Schritt.PLAETZE_LESEN
			_auftrag_vergeben()
			_adapter.lesen_alle(_offene_id, AdapterFormat.STORE_PLAETZE)
		_Schritt.PLAETZE_LESEN:
			_plaetze_antwort = AdapterFormat.antwort_lesen(daten)
			if _plaetze_antwort == null:
				_ende(Status.LESEN_GESCHEITERT)
				return
			_schritt = _Schritt.KLEIN_LESEN
			_auftrag_vergeben()
			_adapter.lesen_alle(_offene_id, AdapterFormat.STORE_KLEIN)
		_Schritt.KLEIN_LESEN:
			var klein: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(daten)
			if klein == null:
				_ende(Status.LESEN_GESCHEITERT)
				return
			_ergebnis.zuletzt_aktiv = _klein_wert(klein, SCHLUESSEL_ZULETZT_AKTIV)
			_ergebnis.zielzeit = _klein_wert(klein, SCHLUESSEL_ZIELZEIT)
			if klein.texte.has(ZwischenstandSchreiber.SCHLUESSEL_MARKE):
				_ergebnis.kontroll_versuche = ZwischenstandSchreiber.marken_lesen(
						klein.texte[ZwischenstandSchreiber.SCHLUESSEL_MARKE], _zwischenstand_max * _verlaeufe_je_fenster)
			_platz_auswerten()
		_Schritt.JOURNAL_LESEN:
			# Ein unlesbares Journal ist kein leeres: Sonst fehlten bestätigte Kommandos ohne Meldung.
			var journal: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(daten)
			if journal == null:
				_ende(Status.LESEN_GESCHEITERT)
				return
			_ergebnis.journal = JournalLeser.aus_antwort(journal)
			_ergebnis.platz = _gewaehlt
			_ende(Status.GEWAEHLT)


func _beanspruchen_senden() -> void:
	_schritt = _Schritt.BEANSPRUCHEN
	_auftrag_vergeben()
	_adapter.beanspruchen(_offene_id, false)


# Wiederholungsweg nach ADR-0002 §17: Verbindung schließen, genau einmal neu öffnen, genau einmal
# erneut beanspruchen. Der Zustand steht vor dem Aufruf, weil der Fake noch innerhalb des Aufrufs meldet.
func _wiederholen() -> void:
	_wiederholt = true
	_adapter.schliessen()
	_schritt = _Schritt.WIEDEROEFFNEN
	_auftrag_vergeben()
	_adapter.oeffnen(_offene_id)


func _klein_wert(klein: AdapterFormat.LesenAntwort, schluessel: String) -> int:
	if not klein.texte.has(schluessel):
		return -1
	var wert: PackedByteArray = klein.texte[schluessel]
	if wert.size() != 8:
		return -1
	return AdapterFormat.bytes_zu_int(wert)


func _platz_auswerten() -> void:
	var texte: Dictionary = _plaetze_antwort.texte
	_zwischenstaende_lesen(texte)
	var a_da: bool = texte.has(PLATZ_A)
	var b_da: bool = texte.has(PLATZ_B)
	# Ein Platz neuerer Formatversion: nichts wählen, nichts ändern (Edge Case Formatversion).
	if (a_da and FormatMigration.ist_neuer(texte[PLATZ_A])) or (b_da and FormatMigration.ist_neuer(texte[PLATZ_B])):
		_ende(Status.BITTE_AKTUALISIEREN)
		return
	var a: GelesenerPlatz = platz_pruefen(&"A", texte[PLATZ_A]) if a_da else null
	var b: GelesenerPlatz = platz_pruefen(&"B", texte[PLATZ_B]) if b_da else null
	var gewaehlt: GelesenerPlatz = platz_waehlen(a, b)
	if gewaehlt != null:
		if _schritt5:
			var migration: AbschnittMigration.Ergebnis = AbschnittMigration.ausfuehren(
					gewaehlt, _fachabschnitte, _quellen)
			_ergebnis.migration = migration
			for fach: AbschnittMigration.Fachabschnitt in _fachabschnitte:
				_ergebnis.versionen[fach.schluessel()] = fach.version()
			if migration.status != AbschnittMigration.Status.OK:
				_ende(Status.BITTE_AKTUALISIEREN
						if migration.status == AbschnittMigration.Status.BITTE_AKTUALISIEREN
						else Status.MIGRATION_GESCHEITERT)
				return
		# Schritt 6: das Journal erst nach gelungener Migration; der Platz gilt mit der Antwort.
		_gewaehlt = gewaehlt
		_schritt = _Schritt.JOURNAL_LESEN
		_auftrag_vergeben()
		_adapter.lesen_alle(_offene_id, AdapterFormat.STORE_JOURNAL)
	elif a_da or b_da:
		_ende(Status.BESCHAEDIGT)
	else:
		_ende(Status.LEER)


# Sammelt die Datensätze `zwischenstand/<t_z>` (höchstens [member _zwischenstand_max], die jüngsten) mit gültiger Datenprüfsumme; sie ändern die Platzwahl nicht.
func _zwischenstaende_lesen(texte: Dictionary) -> void:
	for name: Variant in texte.keys():
		var t_z: int = ZwischenstandSchreiber.t_z_aus_schluessel(String(name))
		if t_z < 0:
			continue
		var gelesen: GelesenerPlatz = platz_pruefen(StringName(name), texte[name])
		if gelesen != null:
			_ergebnis.zwischenstaende[t_z] = gelesen.bytes
	# Über der Grenze bleiben die jüngsten; ältere Datensätze wären im Kern ohnehin verdrängt (ADR-0015 Regel 7).
	if _ergebnis.zwischenstaende.size() > _zwischenstand_max:
		var zeiten: Array = _ergebnis.zwischenstaende.keys()
		zeiten.sort()
		for i: int in zeiten.size() - _zwischenstand_max:
			_ergebnis.zwischenstaende.erase(zeiten[i])


func _ende(status: Status) -> void:
	_schritt = _Schritt.ENDE
	_ergebnis.status = status
	if _adapter.fertig.is_connected(_on_fertig):
		_adapter.fertig.disconnect(_on_fertig)
	fertig.emit(_ergebnis)
