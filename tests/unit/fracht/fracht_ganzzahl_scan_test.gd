## Statische Prüfung des Fracht-Quelltexts (Fracht Story 024: AC-44; TR-fracht-004; ADR-0008 §4).
## Liest `src/systeme/fracht/` als Text (Kommentare und Zeichenketten vorher entfernt) und beweist:
## kein `float`, kein Fließkomma-Literal, kein `/` (Ganzzahldivision läuft über `rund_div` und
## `ab_div`), `ab_div` nur an den benannten Stellen, jede Iteration über ein Dictionary mit
## Sortierung in derselben Funktion. Die Gegenprobe läuft auf Probe-Text und muss jede Regel auslösen.
extends GdUnitTestSuite

const WURZEL: String = "res://src/systeme/fracht"
## Erlaubte `ab_div`-Aufrufe je Datei. Die dritte Stelle (Frachtpunkte der Karte) liegt in der
## Presentation, nicht in diesem Epic.
const AB_DIV_STELLEN: Dictionary = {
	"formeln/anziehung_rechnung.gd": 1,  # Spieltag aus Sekunden
	"formeln/menge_rechnung.gd": 1,  # Zahl der Stufen
}
const REGELN: Dictionary = {
	"float": "\\bfloat\\b|\\bPacked(Float32|Float64)Array\\b|\\b(INF|NAN|PI|TAU)\\b",
	"literal": "(?<![\\w.])\\d+\\.\\d+|(?<![\\w.])\\.\\d+|(?<![\\w.])\\d+\\.(?![\\w.])|(?<![\\w.])\\d+[eE][+-]?\\d+\\b",
	"schraegstrich": "(?<!/)/(?!/)",
}
const FUNC_KOPF: String = "^\\s*(static\\s+)?func\\s"
const SORTIERUNG: String = "\\.sort(_custom)?\\s*\\("
const DICT_ITERATION: String = "\\.(keys|values)\\s*\\(\\s*\\)"
const PROBE: String = """
var a: float = 1
var b: int = 2.5
var c: int = x / 2
func f(d: Dictionary) -> void:
	for k: int in d.keys():
		pass
func g() -> int:
	return Festkomma.ab_div(1, 2, e)
"""

var _regex_zeichenkette: RegEx
var _regex_regeln: Dictionary
var _regex_kopf: RegEx
var _regex_sort: RegEx
var _regex_dict: RegEx
var _regex_ab_div: RegEx


func _kompilieren(muster: String) -> RegEx:
	var regex: RegEx = RegEx.new()
	assert_int(regex.compile(muster)).is_equal(OK)
	return regex


func before_test() -> void:
	_regex_zeichenkette = _kompilieren("&?\"(?:[^\"\\\\]|\\\\.)*\"|&?'(?:[^'\\\\]|\\\\.)*'")
	_regex_regeln = {}
	for regel: String in REGELN:
		_regex_regeln[regel] = _kompilieren(REGELN[regel])
	_regex_kopf = _kompilieren(FUNC_KOPF)
	_regex_sort = _kompilieren(SORTIERUNG)
	_regex_dict = _kompilieren(DICT_ITERATION)
	_regex_ab_div = _kompilieren("\\bab_div\\s*\\(")


## Liefert den Code-Teil einer Zeile: ohne Zeichenketten, ohne Kommentar.
func _code(zeile: String) -> String:
	var ohne: String = _regex_zeichenkette.sub(zeile, "\"\"", true)
	var stelle: int = ohne.find("#")
	return ohne if stelle < 0 else ohne.substr(0, stelle)


## Scannt Text; liefert Treffer als "<name>:<zeile>:<regel>". Regeln: Zeilenregeln, Dictionary-
## Iteration ohne Sortierung in derselben Funktion ("ordnung"), `ab_div` außerhalb der Stellen.
func _scan(name: String, text: String, ab_div_erlaubt: int) -> Array[String]:
	var treffer: Array[String] = []
	var zeilen: PackedStringArray = text.split("\n")
	var ab_div_zahl: int = 0
	var abschnitt_dict: int = -1
	var abschnitt_sort: bool = false
	for i: int in zeilen.size() + 1:
		var code: String = _code(zeilen[i]) if i < zeilen.size() else ""
		var neuer_kopf: bool = i == zeilen.size() or _regex_kopf.search(code) != null
		if neuer_kopf:
			if abschnitt_dict >= 0 and not abschnitt_sort:
				treffer.append("%s:%d:ordnung" % [name, abschnitt_dict + 1])
			abschnitt_dict = -1
			abschnitt_sort = false
		if i == zeilen.size():
			break
		for regel: String in _regex_regeln:
			if (_regex_regeln[regel] as RegEx).search(code) != null:
				treffer.append("%s:%d:%s" % [name, i + 1, regel])
		if _regex_dict.search(code) != null and abschnitt_dict < 0:
			abschnitt_dict = i
		if _regex_sort.search(code) != null:
			abschnitt_sort = true
		ab_div_zahl += _regex_ab_div.search_all(code).size()
	if ab_div_zahl != ab_div_erlaubt:
		treffer.append("%s:0:ab_div" % name)
	return treffer


## Sammelt alle .gd-Dateien unter `pfad`; Schlüssel ist der Pfad relativ zur Wurzel.
func _dateien(pfad: String, relativ: String, ergebnis: Dictionary) -> void:
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis[datei if relativ == "" else relativ + "/" + datei] = pfad.path_join(datei)
	for ordner: String in DirAccess.get_directories_at(pfad):
		_dateien(pfad.path_join(ordner), ordner if relativ == "" else relativ + "/" + ordner, ergebnis)


func _quelltext_treffer() -> Array[String]:
	var dateien: Dictionary = {}
	_dateien(WURZEL, "", dateien)
	var treffer: Array[String] = []
	for relativ: String in dateien:
		var erlaubt: int = AB_DIV_STELLEN.get(relativ, 0)
		treffer.append_array(_scan(relativ, FileAccess.get_file_as_string(dateien[relativ]), erlaubt))
	return treffer


func test_quelltext_hat_keine_verletzung() -> void:
	# AC-44
	assert_array(_quelltext_treffer()).is_empty()


func test_scan_prueft_mindestens_eine_datei_und_die_ab_div_stellen() -> void:
	# Schutz gegen einen leeren Scan; die benannten ab_div-Dateien müssen existieren.
	var dateien: Dictionary = {}
	_dateien(WURZEL, "", dateien)
	assert_bool(dateien.is_empty()).is_false()
	for relativ: String in AB_DIV_STELLEN:
		assert_bool(dateien.has(relativ)).override_failure_message("Datei fehlt: " + relativ).is_true()
		assert_bool(FileAccess.get_file_as_string(dateien[relativ]).contains("ab_div(")).is_true()


func test_gegenprobe_loest_jede_regel_aus() -> void:
	# Ein absichtlich eingefügtes `float` (und die übrigen Verstöße) lässt den Scan fehlschlagen.
	var treffer: Array[String] = _scan("probe", PROBE, 0)
	for regel: String in ["float", "literal", "schraegstrich", "ordnung", "ab_div"]:
		assert_bool(treffer.any(func(t: String) -> bool: return t.ends_with(":" + regel))).override_failure_message("Regel %s nicht ausgelöst" % regel).is_true()


func test_gegenprobe_ordnung_endet_mit_sortierung_und_ignoriert_kommentare() -> void:
	var sauber: String = "func f(d: Dictionary) -> Array[int]:\n\tvar r: Array[int] = []\n\tfor k: int in d.keys():\n\t\tr.append(k)\n\tr.sort()\n\treturn r\n# 1.5 float x / 2\nvar s: String = \"a / 1.5\"\n"
	assert_array(_scan("probe", sauber, 0)).is_empty()
