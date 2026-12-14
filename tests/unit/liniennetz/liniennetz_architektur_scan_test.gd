## Architektur-Scan des Systems Liniennetz (Liniennetz Story 027; GDD AC-59, ADR-0005 §8).
## Liest `src/systeme/liniennetz/` (auch `api/`) als Text und beweist: kein `float`, kein Zahlenliteral
## mit Punkt oder Exponent, kein `Time.`, kein `OS.get_`, kein `randi`/`randf`, kein
## `RandomNumberGenerator`, keine eigene Ereignisart, keine Variable auf Skript-Ebene außerhalb der
## Zustandsklassen und keine konkrete Klasse eines anderen Fachsystems (nur `*Api` der Matrix und
## `*Lesesicht`). Der Scan prüft nur Code: Kommentare und Zeichenketten werden vorher entfernt.
## Die Gegenprobe läuft auf `scan_verbotene_muster.gd.txt` und muss jedes Muster einzeln auslösen.
extends GdUnitTestSuite

const WURZEL: String = "res://src/systeme/liniennetz"
const SYSTEME: String = "res://src/systeme"
const VERBOTENE_MUSTER: String = "res://tests/fixtures/liniennetz-und-takt/scan_verbotene_muster.gd.txt"
## Api-Klassen der Matrix für Liniennetz: die eigene, Liniennetz → Fracht, Liniennetz → Schiffe.
const ERLAUBTE_APIS: Array[String] = ["LiniennetzApi", "FrachtApi", "SchiffeApi"]
## Dateien, in denen Skript-Ebene-Variablen zum Zustand gehören: die Zustandsklassen des Systems
## sowie zwei nach dem Bau nur gelesene Halter: `liniennetz_regeldaten.gd` (geladene Regeldaten) und
## `liniennetz_lesesicht.gd` (der Sichtbestand der Lesesicht je Linie und Hafen).
const ZUSTANDSDATEIEN: Array[String] = [
	"liniennetz_zustand.gd", "richtung_zustand.gd", "linie.gd", "abfahrt_kennung.gd", "liniennetz_regeldaten.gd",
	"liniennetz_lesesicht.gd",
]
## Je Muster eine Zeilenregel, geprüft auf Code ohne Kommentar und Zeichenketten.
## `zahl_punkt` erfasst nur Zahlen: Ziffernfolge, Punkt, Ziffer (`3.5`, `.5`, `1_000.5`) oder
## Ziffernfolge mit Endpunkt (`3.`); Ziffern hinter Buchstaben, `_` oder Punkt (Methodenpunkt,
## `a1.b`, `x[0].y`) zählen nicht. `zahl_exponent` erfasst `1e3`, `2E-4`.
const REGELN: Dictionary = {
	"float": "\\bfloat\\b",
	"zahl_punkt": "(?<![\\w.])\\d[\\d_]*\\.\\d|(?<![\\w.])\\.\\d|(?<![\\w.])\\d[\\d_]*\\.(?![\\w.])",
	"zahl_exponent": "(?<![\\w.])\\d[\\d_]*(\\.\\d+)?[eE][+-]?\\d+\\b",
	"time": "(?<![\\w.])Time\\.",
	"os_get": "(?<![\\w.])OS\\.get_",
	"randi": "(?<!\\w)randi(_range)?\\b",
	"randf": "(?<!\\w)randf(_range)?\\b",
	"rng": "\\bRandomNumberGenerator\\b",
	"skript_ebene": "^(@\\w+(\\([^)]*\\))?\\s+)*(static\\s+var\\s|var\\s+\\w+\\s*(=|:=|$)|var\\s+\\w+\\s*:\\s*(int|bool|String|StringName|Variant|Array|Dictionary|Packed\\w+)\\b)",
}
## Ganzer Text (zeilenübergreifend): `ereignisarten()` darf nur `[]` liefern.
const EREIGNISART: String = "func\\s+ereignisarten\\s*\\(\\)[^\\n]*:\\s*return\\s*\\[\\s*[^\\]\\s]"
const LADEN: String = "(?<![\\w.])(preload|load)\\s*\\("
const LADEPFAD: String = "(?<![\\w.])(?:preload|load)\\s*\\(\\s*\"([^\"]*)\""
const KLASSE: String = "(?<![\\w.])class_name\\s+(\\w+)"
const BEZEICHNER: String = "\\b[A-Z][A-Za-z0-9]*\\b"

var _regex_zeichenkette: RegEx
var _regex_regeln: Dictionary


func before_test() -> void:
	_regex_zeichenkette = RegEx.new()
	assert_int(_regex_zeichenkette.compile("&?\"(?:[^\"\\\\]|\\\\.)*\"|&?'(?:[^'\\\\]|\\\\.)*'")).is_equal(OK)
	_regex_regeln = {}
	for regel: String in REGELN:
		var regex: RegEx = RegEx.new()
		assert_int(regex.compile(REGELN[regel])).is_equal(OK)
		_regex_regeln[regel] = regex


## Liefert die Code-Teile einer Zeile: ohne Zeichenketten, ohne Kommentar.
func _code(zeile: String) -> String:
	var ohne: String = _regex_zeichenkette.sub(zeile, "\"\"", true)
	var stelle: int = ohne.find("#")
	return ohne if stelle < 0 else ohne.substr(0, stelle)


func _regex(muster: String) -> RegEx:
	var regex: RegEx = RegEx.new()
	assert_int(regex.compile(muster)).is_equal(OK)
	return regex


## Scannt eine Datei; liefert Treffer als "<name>:<zeile>:<regel>".
## [param zustand] schaltet die Regel `skript_ebene` ab (Zustandsklasse).
## [param fremd] bildet Namen konkreter Klassen anderer Systeme auf ihr System ab.
func _scan(name: String, text: String, zustand: bool, fremd: Dictionary) -> Array[String]:
	var treffer: Array[String] = []
	var zeilen: PackedStringArray = text.split("\n")
	var code: PackedStringArray = PackedStringArray()
	var bezeichner: RegEx = _regex(BEZEICHNER)
	var laden: RegEx = _regex(LADEN)
	var pfad: RegEx = _regex(LADEPFAD)
	for i: int in zeilen.size():
		var zeile: String = _code(zeilen[i])
		code.append(zeile)
		for regel: String in _regex_regeln:
			if regel == "skript_ebene" and zustand:
				continue
			if (_regex_regeln[regel] as RegEx).search(zeile) != null:
				treffer.append("%s:%d:%s" % [name, i + 1, regel])
		var fremd_gefunden: bool = false
		for m: RegExMatch in bezeichner.search_all(zeile):
			var klasse: String = m.get_string()
			if fremd.has(klasse) or (klasse.ends_with("Api") and not ERLAUBTE_APIS.has(klasse)):
				fremd_gefunden = true
		if fremd_gefunden:
			treffer.append("%s:%d:fremde_klasse" % [name, i + 1])
		if laden.search(zeile) != null:
			var p: RegExMatch = pfad.search(zeilen[i])
			var erlaubt: bool = p != null and p.get_string(1).begins_with(WURZEL + "/")
			if not erlaubt:
				treffer.append("%s:%d:ladepfad" % [name, i + 1])
	var ganz: String = "\n".join(code)
	for m: RegExMatch in _regex(EREIGNISART).search_all(ganz):
		treffer.append("%s:%d:ereignisart" % [name, ganz.substr(0, m.get_start()).count("\n") + 1])
	return treffer


## Sammelt alle .gd-Dateien unter `pfad` rekursiv.
func _dateien(pfad: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_dateien(pfad.path_join(ordner)))
	return ergebnis


## Klassen anderer Systeme (auch deren `api/`), ohne `*Lesesicht` und ohne die erlaubten Api-Klassen.
func _fremde_klassen() -> Dictionary:
	var namen: Dictionary = {}
	var regex: RegEx = _regex(KLASSE)
	for system: String in DirAccess.get_directories_at(SYSTEME):
		if system == "liniennetz":
			continue
		for datei: String in _dateien(SYSTEME.path_join(system)):
			for zeile: String in FileAccess.get_file_as_string(datei).split("\n"):
				var m: RegExMatch = regex.search(_code(zeile))
				if m != null:
					var klasse: String = m.get_string(1)
					if not klasse.ends_with("Lesesicht") and not ERLAUBTE_APIS.has(klasse):
						namen[klasse] = system
	return namen


func _scan_system() -> Array[String]:
	var fremd: Dictionary = _fremde_klassen()
	var treffer: Array[String] = []
	for datei: String in _dateien(WURZEL):
		var zustand: bool = ZUSTANDSDATEIEN.has(datei.get_file())
		treffer.append_array(_scan(datei, FileAccess.get_file_as_string(datei), zustand, fremd))
	return treffer


func test_ac59_quelltext_ohne_verbotene_muster() -> void:
	# AC-59: 0 Treffer für float, Zahl mit Punkt/Exponent, Time., OS.get_, randi, randf, RNG,
	# Ereignisart, Skript-Ebene-Variable; keine konkrete Klasse, kein Ladepfad in ein anderes System.
	assert_array(_scan_system()).is_empty()


func test_scan_deckt_system_und_api_ab() -> void:
	# Schutz gegen einen leeren Scan; `api/` gehört dazu.
	var dateien: Array[String] = _dateien(WURZEL)
	assert_bool(dateien.has(WURZEL + "/liniennetz.gd")).is_true()
	assert_bool(dateien.has(WURZEL + "/liniennetz_zustand.gd")).is_true()
	assert_bool(dateien.has(WURZEL + "/api/liniennetz_api.gd")).is_true()
	assert_bool(dateien.has(WURZEL + "/lesesicht/liniennetz_lesesicht.gd")).is_true()
	assert_int(dateien.size()).is_greater_equal(25)
	assert_bool(_fremde_klassen().is_empty()).is_false()


func test_ac59_keine_eigene_ereignisart_zur_laufzeit() -> void:
	# AC-59: 0 eigene Ereignisarten, auch am gebauten Modul.
	var modul: Liniennetz = Liniennetz.new(KernEinstellungen.new(), null, null)
	assert_array(modul.ereignisarten()).is_empty()


func test_klassennamen_kollidieren_nicht_mit_anderen_systemen() -> void:
	# `class_name`: kein Name des Systems kommt in einem anderen Fachsystem vor.
	var fremd: Dictionary = _fremde_klassen()
	var regex: RegEx = _regex(KLASSE)
	var treffer: Array[String] = []
	for datei: String in _dateien(WURZEL):
		for zeile: String in FileAccess.get_file_as_string(datei).split("\n"):
			var m: RegExMatch = regex.search(_code(zeile))
			if m != null and fremd.has(m.get_string(1)):
				treffer.append("%s: %s auch in %s" % [datei, m.get_string(1), fremd[m.get_string(1)]])
	assert_array(treffer).is_empty()


## Marker der Probe: "VERLETZUNG <regel>" am Zeilenende.
func _erwartet(zeilen: PackedStringArray) -> Array[String]:
	var erwartet: Array[String] = []
	for i: int in zeilen.size():
		if zeilen[i].contains("# VERLETZUNG "):
			erwartet.append("probe:%d:%s" % [i + 1, zeilen[i].split("VERLETZUNG ")[1].strip_edges()])
	return erwartet


func _probe_treffer() -> Array[String]:
	var text: String = FileAccess.get_file_as_string(VERBOTENE_MUSTER)
	assert_str(text).is_not_empty()
	# Die Probe kennt zwei fremde Klassen; echte Namen sind im Probetext nicht nötig.
	return _scan("probe", text, false, {"FrachtZustand": "fracht"})


func test_gegenprobe_loest_jedes_muster_einzeln_aus() -> void:
	# Story-Gegenprobe: jede Regel trifft mindestens ihre markierte Zeile.
	var treffer: Array[String] = _probe_treffer()
	var zeilen: PackedStringArray = FileAccess.get_file_as_string(VERBOTENE_MUSTER).split("\n")
	var erwartet: Array[String] = _erwartet(zeilen)
	var regeln: Array = REGELN.keys() + ["fremde_klasse", "ladepfad", "ereignisart"]
	for regel: String in regeln:
		assert_bool(erwartet.any(func(e: String) -> bool: return e.ends_with(":" + regel))).override_failure_message("Probe ohne Zeile für %s" % regel).is_true()
	for e: String in erwartet:
		assert_bool(treffer.has(e)).override_failure_message("Nicht ausgelöst: %s" % e).is_true()


func test_gegenprobe_trifft_genau_die_markierten_zeilen() -> void:
	# Kommentar-, Zeichenketten- und Methodenpunkt-Zeilen bleiben ohne Treffer; jede Zeile löst nur ihre Regel aus.
	var zeilen: PackedStringArray = FileAccess.get_file_as_string(VERBOTENE_MUSTER).split("\n")
	var treffer: Array[String] = _probe_treffer()
	var erwartet: Array[String] = _erwartet(zeilen)
	treffer.sort()
	erwartet.sort()
	assert_array(treffer).is_equal(erwartet)


func test_gegenprobe_zustandsklasse_darf_skript_ebene_haben() -> void:
	# Die Ausnahme der Zustandsklasse wirkt nur auf `skript_ebene`.
	var text: String = FileAccess.get_file_as_string(VERBOTENE_MUSTER)
	var ohne: Array[String] = _scan("probe", text, true, {"FrachtZustand": "fracht"})
	assert_bool(ohne.any(func(t: String) -> bool: return t.ends_with(":skript_ebene"))).is_false()
	assert_bool(ohne.any(func(t: String) -> bool: return t.ends_with(":float"))).is_true()
