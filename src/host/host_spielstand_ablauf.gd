## Ablauf von Export, Import und „Neue Welt“ zwischen Oberfläche und Spielstand (GDD Spielstand Regeln 1 und 15 bis 17;
## Reederei-Identität Regel 7; UX-Spec `spielstand.md` SL1 A, SL3 A, SP3; ADR-0002 §13, §16, §18, §19).
##
## Die Oberfläche meldet Tipps, dieser Ablauf entscheidet und sagt über Signale, was sie zeigen soll. Import und „Neue Welt“
## ersetzen den Spielstand nur nach der Bestätigung: Der geprüfte Block und die Angaben der neuen Reederei liegen bis dahin
## nur hier, „Abbrechen“ vergisst sie. Ohne Rückfrage lädt ein Import nur, wenn der Speicher leer ist; beschädigte Plätze
## zählen nicht als leer.
class_name HostSpielstandAblauf
extends RefCounted

## „Exportieren“ zeigen: Dateiname, Rohexport, Länge des Texts, Sicherungszeit (0 heißt „unbekannt“) und Spielzeit in s.
signal export_zeigen(dateiname: String, roh: bool, zeichen: int, sicherungszeit: int, spielzeit_s: int)
## „Importieren“ zeigen, mit dem Grund aus [method SpielstandLesesicht.import_meldung] oder leer.
signal import_zeigen(grund: StringName)
## Ein Import ohne Rückfrage schreibt: „Importieren“ nimmt keine Eingabe an, bis neu geladen wird oder [signal import_zeigen] folgt.
signal import_schreibt
## Den Vergleich beider Stände mit „Ersetzen“ zeigen.
signal vergleich_zeigen(pruefung: ImportPruefung)
## Den Streifen „Neue Welt“ mit den Angaben des Gründungsblatts zeigen.
signal streifen_zeigen(name: String, hausfarbe: StringName, heimathafen: int)
## Der Streifen ist abgebrochen: Das Gründungsblatt gilt wieder, mit seinen Eingaben.
signal blatt_zurueck
## „Messung teilen“ zeigen: Dateiname und ganzer Text (Test-Messung Story 011).
signal messung_zeigen(dateiname: String, text: String)
## Die offenen Sheets schließen.
signal schliessen

## Zeichen eines gültigen Base64-Texts (ohne Leerraum).
const BASE64_MUSTER: String = "^[A-Za-z0-9+/]+={0,2}$"

## Block des zuletzt gezeigten Exports: Er bleibt, wie „Exportieren“ ihn anbietet, auch wenn der Spielstand danach neu
## sichert. Die Tippflächen brauchen ihn vor dem Tipp (ADR-0009 §13).
var angebotener_block: PackedByteArray = PackedByteArray()

## Text des zuletzt gezeigten „Messung teilen“; er bleibt, wie die Vorschau ihn zeigt, auch wenn die Messung weiterschreibt.
var angebotene_messung: String = ""

var _import: HostImport
var _merker: HostMerkAdapter
var _uhr: UhrPort
var _versatz_s: Callable
# Nur für den Grund einer abgelehnten Prüfung; er hängt an keinem Zustand.
var _lesesicht: SpielstandLesesicht = SpielstandLesesicht.new(null, null, null)
var _blatt_oeffnen: Callable = Callable()
var _streifen_melden: Callable = Callable()
var _gruenden: Callable = Callable()
var _messung: HostMessung = null
# Geprüfter Block, der auf „Ersetzen“ wartet; null ohne Vergleich.
var _pruefung: ImportPruefung = null
# Angaben der neuen Reederei [Name, Hausfarbe, Heimathafen], die auf „Neue Welt“ warten; leer ohne Streifen.
var _neue_welt: Array = []


## [param import_weg] prüft und ersetzt (`null`: nur Export, für die Meldung nach „Laden gescheitert“), [param merker] hält den Stand für den Export, [param uhr] und [param versatz_s]
## (`func() -> int`, Sekunden Ortszeit gegen UTC) ergeben das Datum im Dateinamen.
func _init(import_weg: HostImport, merker: HostMerkAdapter, uhr: UhrPort, versatz_s: Callable) -> void:
	_import = import_weg
	_merker = merker
	_uhr = uhr
	_versatz_s = versatz_s
	if _import != null:
		_import.ersetzt.connect(_on_ersetzt)


## Bindet den Weg „Neue Welt“: [param blatt_oeffnen] (`func() -> bool`) öffnet das Gründungsblatt, [param streifen_melden]
## (`func() -> bool`) meldet dem Einstieg die Bestätigung im Streifen, [param gruenden] (`func(name, hausfarbe,
## heimathafen) -> bool`) merkt die Gründung vor.
func neue_welt_binden(blatt_oeffnen: Callable, streifen_melden: Callable, gruenden: Callable) -> void:
	_blatt_oeffnen = blatt_oeffnen
	_streifen_melden = streifen_melden
	_gruenden = gruenden


## Bindet die Test-Messung für „Messung teilen“ (GDD `test-messung.md` Regel 12).
func messung_binden(messung: HostMessung) -> void:
	_messung = messung


## Ein Eintrag im Menü Spielstand ohne Rückfrage: „Exportieren“, „Importieren“ oder „Messung teilen“.
func eintrag_gewaehlt(eintrag: StringName) -> void:
	match eintrag:
		SpielstandLesesicht.EINTRAG_EXPORTIEREN:
			export_anbieten()
		SpielstandLesesicht.EINTRAG_IMPORTIEREN, SpielstandLesesicht.EINTRAG_IMPORT_LINK:
			import_zeigen.emit(&"")
		SpielstandLesesicht.EINTRAG_MESSUNG_TEILEN:
			messung_anbieten()


## Ein Eintrag mit Rückfrage: „Neue Welt“ öffnet zuerst das Gründungsblatt; der Streifen folgt nach „Reederei gründen“ (SP3).
func bestaetigung_gewuenscht(eintrag: StringName) -> void:
	if eintrag == SpielstandLesesicht.EINTRAG_NEUE_WELT and _blatt_oeffnen.is_valid():
		schliessen.emit()
		_blatt_oeffnen.call()


## Zeigt „Exportieren“ für den gemerkten Stand; ohne gültigen Platz den Rohexport (Regel 15).
func export_anbieten() -> void:
	var stand: SpielstandExport = _merker.lokaler_stand()
	var platz: LadePipeline.GelesenerPlatz = stand.gewaehlter_platz()
	angebotener_block = stand.exportieren()
	export_zeigen.emit(_dateiname(platz == null), platz == null,
			SpielstandExport.text_aus_block(angebotener_block).length(),
			platz.sicherungszeit if platz != null else 0,
			PlatzFormat.weltalter_s(platz.spielzeit, platz.gruendungszeit) if platz != null else -1)


## Zeigt „Messung teilen“ mit dem Text von jetzt; ohne gebundene Messung ohne Wirkung.
func messung_anbieten() -> void:
	var t: HostMessung.TeilenText = _messung.teilen() if _messung != null else null
	if t == null:
		return
	angebotene_messung = t.text
	messung_zeigen.emit(t.dateiname, t.text)


## Dateiname des Exports von jetzt.
func export_dateiname() -> String:
	return _dateiname(not _merker.lokaler_stand().hat_gueltigen_platz())


## Der Exportblock des gemerkten Stands (`LWEX` oder Rohexport).
func export_block() -> PackedByteArray:
	return _merker.lokaler_stand().exportieren()


## Derselbe Block als Base64-Text.
func export_text() -> String:
	return SpielstandExport.text_aus_block(export_block())


## Inhalt der Tippfläche [param kennung] zum zuletzt gezeigten Export oder „Messung teilen“; leer für „Datei wählen“.
func tippflaeche_inhalt(kennung: int) -> PackedByteArray:
	match kennung:
		PlattformPort.TIPPFLAECHE_EXPORT_DATEI:
			return angebotener_block
		PlattformPort.TIPPFLAECHE_EXPORT_TEXT:
			return SpielstandExport.text_aus_block(angebotener_block).to_utf8_buffer()
		PlattformPort.TIPPFLAECHE_MESSUNG_TEXT, PlattformPort.TIPPFLAECHE_MESSUNG_DATEI:
			return angebotene_messung.to_utf8_buffer()
	return PackedByteArray()


## Prüft einen eingefügten Text; Leerraum und Umbrüche zählen nicht. Ein Text, der kein Base64 ist, gilt als beschädigt.
func text_pruefen(text: String) -> void:
	var dicht: String = _ohne_leerraum(text)
	var muster: RegEx = RegEx.create_from_string(BASE64_MUSTER)
	if dicht.length() % 4 != 0 or muster.search(dicht) == null:
		block_pruefen(PackedByteArray())
		return
	block_pruefen(SpielstandExport.block_aus_text(dicht))


## Prüft einen Importblock (Regel 16). Schreibt nur bei leerem Speicher sofort; sonst wartet er auf
## [method ersetzen_bestaetigen].
func block_pruefen(block: PackedByteArray) -> void:
	_pruefung = null
	var pruefung: ImportPruefung = _import.pruefen(block)
	var grund: StringName = _lesesicht.import_meldung(pruefung)
	if grund != &"":
		import_zeigen.emit(grund)
		return
	_pruefung = pruefung
	if pruefung.ohne_rueckfrage() and _merker.leer():
		import_schreibt.emit()
		ersetzen_bestaetigen()
		return
	vergleich_zeigen.emit(pruefung)


## „Ersetzen“ im Vergleich. Falsch, wenn kein geprüfter Block wartet oder das Ersetzen nicht beginnt.
func ersetzen_bestaetigen() -> bool:
	if _pruefung == null:
		return false
	var pruefung: ImportPruefung = _pruefung
	_pruefung = null
	if _import.ersetzen(pruefung) < 0:
		import_zeigen.emit(&"")
		return false
	return true


## „Abbrechen“ im Vergleich: vergisst den Block, nichts ist geändert.
func ersetzen_abbrechen() -> void:
	_pruefung = null


## „Reederei gründen“ über einer bestehenden Welt oder nach „Laden gescheitert“: zeigt den Streifen, gründet noch nicht.
func gruenden_gewuenscht(name: String, hausfarbe: StringName, heimathafen: int) -> void:
	_neue_welt = [name, hausfarbe, heimathafen]
	streifen_zeigen.emit(name, hausfarbe, heimathafen)


## „Neue Welt“ im Streifen. Er bleibt mit „Wird angelegt …“ stehen, bis der Einstieg den Bildschirm wechselt
## ([HostSpielstandAnschluss]). Falsch, wenn keine Gründung wartet; ein zweiter Tipp gründet nicht noch einmal.
func neue_welt_bestaetigen() -> bool:
	if _neue_welt.is_empty():
		return false
	var angaben: Array = _neue_welt
	_neue_welt = []
	if not _streifen_melden.call() or not _gruenden.call(angaben[0], angaben[1], angaben[2]):
		schliessen.emit()
		blatt_zurueck.emit()
		return false
	return true


## „Abbrechen“ im Streifen: Das Gründungsblatt kommt mit seinen Eingaben zurück, nichts ist geändert.
func neue_welt_abbrechen() -> void:
	if _neue_welt.is_empty():
		return
	_neue_welt = []
	blatt_zurueck.emit()


# Nach einem Scheitern ohne Neuladen gilt der alte Stand; das Import-Sheet nimmt wieder Eingaben an. Nach dem ersten Platz
# lädt [HostImport] neu, dann folgt ohnehin ein frischer Start.
func _on_ersetzt(ergebnis: StringName) -> void:
	if ergebnis != &"ok":
		import_zeigen.emit(&"")


func _dateiname(roh: bool) -> String:
	return SpielstandExport.dateiname(_uhr, _versatz_s.call() as int, roh)


func _ohne_leerraum(text: String) -> String:
	return RegEx.create_from_string("\\s+").sub(text, "", true)
