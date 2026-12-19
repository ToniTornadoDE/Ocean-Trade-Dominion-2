## Architektur-Scan des Einstiegs (Einstieg Story 007, AC-1; GDD Einstieg Regel 6, ADR-0007 §2, ADR-0005 §7).
## Liest `src/anzeige/einstieg/` als Text und beweist: Der Einstieg nennt weder `KommandoPort` noch `kommando_senden`,
## weder `LesesichtRegister` noch `JavaScriptBridge`, greift auf keinen Spielstand-Adapter zu und lädt nichts aus
## `src/kern/`, `src/spielstand/` oder `src/host/`. Der Scan prüft nur Code: Kommentare und Zeichenketten werden
## vorher entfernt. Die Gegenprobe läuft auf Textkopien mit je einem eingefügten Verstoß und muss jedes Muster auslösen.
extends GdUnitTestSuite

const WURZEL: String = "res://src/anzeige/einstieg"
## Verbotene Bezeichner im Code (Wortgrenzen). Kern-Interna: Kern selbst, Kommando-Dienst und Fachsystem.
const VERBOTENE_BEZEICHNER: Array[String] = [
	"KommandoPort", "kommando_senden", "kommando_dienst", "KommandoDienst", "LesesichtRegister", "JavaScriptBridge",
	"SpeicherAdapter", "IdbAdapter", "FakeAdapter", "Spielstand", "SpeicherBruecke", "Kern", "Fachsystem",
]
## Ladepfade, die der Einstieg nie nutzt (Kern-Interna, Spielstand, Host).
const VERBOTENE_PFADE: Array[String] = ["res://src/kern", "res://src/spielstand", "res://src/host", "res://src/systeme"]
## `preload`/`load` mit Pfad.
const LADEPFAD: String = "(?<![\\w.])(?:preload|load)\\s*\\(\\s*\"([^\"]*)\""

var _regex_zeichenkette: RegEx
var _regex_ladepfad: RegEx
var _regex_bezeichner: Dictionary


func before_test() -> void:
	_regex_zeichenkette = _regex("&?\"(?:[^\"\\\\]|\\\\.)*\"|&?'(?:[^'\\\\]|\\\\.)*'")
	_regex_ladepfad = _regex(LADEPFAD)
	_regex_bezeichner = {}
	for name: String in VERBOTENE_BEZEICHNER:
		_regex_bezeichner[name] = _regex("(?<![\\w.])" + name + "\\b")


func test_der_einstieg_hat_dateien_zum_scannen() -> void:
	assert_int(_dateien(WURZEL).size()).is_greater(0)


# AC-1: keine Verstöße im echten Code
func test_einstieg_sendet_keine_kommandos_und_greift_nicht_auf_kern_oder_adapter() -> void:
	var treffer: Array[String] = []
	for pfad: String in _dateien(WURZEL):
		treffer.append_array(_scan(pfad.get_file(), FileAccess.get_file_as_string(pfad)))

	assert_array(treffer).is_empty()


# AC-1: ein eingefügter Verstoß lässt den Scan scheitern (je Muster einzeln)
func test_jeder_bezeichner_loest_den_scan_aus() -> void:
	for name: String in VERBOTENE_BEZEICHNER:
		var text: String = "extends RefCounted\nvar x: %s = null\n" % name
		assert_array(_scan("kopie.gd", text)).is_not_empty()


func test_jeder_ladepfad_loest_den_scan_aus() -> void:
	for pfad: String in VERBOTENE_PFADE:
		var text: String = "const X = preload(\"%s/y.gd\")\n" % pfad
		assert_array(_scan("kopie.gd", text)).is_not_empty()


func test_kommentare_und_zeichenketten_loesen_den_scan_nicht_aus() -> void:
	var text: String = "## Er hält nie KommandoPort.\nvar s: String = \"kommando_senden JavaScriptBridge\"  # Kern\n"

	assert_array(_scan("kopie.gd", text)).is_empty()


func test_ein_verstoss_in_einer_kopie_einer_echten_datei_wird_gefunden() -> void:
	var original: String = FileAccess.get_file_as_string(WORKSPACE_DATEI)
	var kopie: String = original + "\nfunc _verstoss(p: KommandoPort) -> void:\n\tp.kommando_senden(null)\n"

	assert_array(_scan("einstieg.gd", original)).is_empty()
	assert_array(_scan("einstieg.gd", kopie)).is_not_empty()


const WORKSPACE_DATEI: String = "res://src/anzeige/einstieg/einstieg.gd"


## Code einer Zeile: ohne Zeichenketten, ohne Kommentar.
func _code(zeile: String) -> String:
	var ohne: String = _regex_zeichenkette.sub(zeile, "\"\"", true)
	var stelle: int = ohne.find("#")
	return ohne if stelle < 0 else ohne.substr(0, stelle)


## Scannt eine Datei; Treffer als "<name>:<zeile>:<muster>".
func _scan(name: String, text: String) -> Array[String]:
	var treffer: Array[String] = []
	var zeilen: PackedStringArray = text.split("\n")
	for i: int in zeilen.size():
		var code: String = _code(zeilen[i])
		for muster: String in _regex_bezeichner:
			if (_regex_bezeichner[muster] as RegEx).search(code) != null:
				treffer.append("%s:%d:%s" % [name, i + 1, muster])
		# Ladepfade stehen in Zeichenketten: auf der Rohzeile ohne Kommentar suchen.
		var roh: String = zeilen[i]
		if roh.strip_edges().begins_with("#"):
			continue
		var p: RegExMatch = _regex_ladepfad.search(roh)
		if p != null:
			for verboten: String in VERBOTENE_PFADE:
				if p.get_string(1).begins_with(verboten):
					treffer.append("%s:%d:ladepfad %s" % [name, i + 1, verboten])
	return treffer


func _regex(muster: String) -> RegEx:
	var regex: RegEx = RegEx.new()
	assert_int(regex.compile(muster)).is_equal(OK)
	return regex


## Alle .gd-Dateien unter `pfad`, rekursiv.
func _dateien(pfad: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_dateien(pfad.path_join(ordner)))
	return ergebnis
