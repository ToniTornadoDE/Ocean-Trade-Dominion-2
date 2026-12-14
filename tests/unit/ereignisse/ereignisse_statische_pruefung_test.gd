## Statische Prüfung von Ereignisse (Story 012; GDD Regel 11, Open Question 6). Liest `src/systeme/ereignisse/` als
## Text und beweist: kein Zufall außer über `zufall_wert`, keine Wanduhr, kein Fließkomma, kein `Node`, kein Signal,
## kein `call_deferred`. Der Scan prüft nur Code: Kommentare und Zeichenketten werden vorher entfernt. Die Gegenproben
## laufen auf eingebauten Verletzungen und müssen jede Regel auslösen. Ergänzt den Kern-Scan über `src/kern/`.
extends GdUnitTestSuite

const WURZEL: String = "res://src/systeme/ereignisse"
const REGELN: Dictionary = {
	"zufall": "(?<!\\w)(randi|randf|randi_range|randf_range|randomize|rand_from_seed|shuffle|pick_random)\\s*\\(|\\bRandomNumberGenerator\\b|\\bZufallZustand\\b",
	"wanduhr": "(?<![\\w.])(Time|OS|Engine|JavaScriptBridge)\\b",
	"fliesskomma": "\\bfloat\\b|\\b(INF|NAN|PI|TAU)\\b|(?<![\\w.])\\d+\\.\\d+|(?<![\\w.])\\.\\d+|(?<![\\w.])\\d+\\.(?![\\w.])|(?<![\\w.])\\d+[eE][+-]?\\d+\\b|\\bPacked(Float32|Float64)Array\\b|\\b(Vector[234]|Color|Transform[23]D|Basis|Quaternion|Rect2|Plane|AABB|Projection)\\b|(?<![\\w.])(sin|cos|tan|sqrt|pow|log|exp|floor|ceil|round|lerp|fmod|absf|clampf|minf|maxf|snappedf)\\s*\\(",
	"node": "\\b(Node|Node2D|Node3D|Control|CanvasItem|SceneTree|Timer|Input)\\b|(?<![\\w.])get_tree\\s*\\(",
	"signal": "(?<![\\w.])signal\\s+\\w|(?<![\\w.])(emit_signal|call_deferred|set_deferred)\\s*\\(|\\.emit\\s*\\(|\\bCallable\\.call_deferred\\b",
}
## Probe: je eine Verletzung je Regel, eine pro Zeile, mit dem Regelnamen dahinter.
const VERLETZUNG: String = """
var a: float = 1  # VERLETZUNG fliesskomma
var b: int = 2.5  # VERLETZUNG fliesskomma
var c: int = randi()  # VERLETZUNG zufall
var d: int = Time.get_ticks_msec()  # VERLETZUNG wanduhr
extends Node  # VERLETZUNG node
signal x_geaendert  # VERLETZUNG signal
func f() -> void: call_deferred(&"f")  # VERLETZUNG signal
# float randi() Time.now signal x
var s: String = "float randi() Time.now"
"""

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


# Die Code-Teile einer Zeile: ohne Zeichenketten, ohne Kommentar.
func _code(zeile: String) -> String:
	var ohne: String = _regex_zeichenkette.sub(zeile, "\"\"", true)
	var stelle: int = ohne.find("#")
	return ohne if stelle < 0 else ohne.substr(0, stelle)


# Scannt Text; Treffer als "<name>:<zeile>:<regel>".
func _scan(name: String, text: String) -> Array[String]:
	var treffer: Array[String] = []
	var zeilen: PackedStringArray = text.split("\n")
	for i: int in zeilen.size():
		var code: String = _code(zeilen[i])
		for regel: String in _regex_regeln:
			if (_regex_regeln[regel] as RegEx).search(code) != null:
				treffer.append("%s:%d:%s" % [name, i + 1, regel])
	return treffer


func _dateien(pfad: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_dateien(pfad.path_join(ordner)))
	return ergebnis


# Regel 11: kein verbotenes Token im Quelltext von Ereignisse.
func test_regel11_quelltext_ohne_verbotene_token() -> void:
	var treffer: Array[String] = []
	for datei: String in _dateien(WURZEL):
		treffer.append_array(_scan(datei, FileAccess.get_file_as_string(datei)))
	assert_array(treffer).is_empty()


# Schutz gegen einen leeren Scan: die Kerndateien aller Unterordner sind dabei.
func test_scan_deckt_den_ereignisse_quelltext_ab() -> void:
	var dateien: Array[String] = _dateien(WURZEL)
	for pfad: String in ["/ereignisse.gd", "/ablauf/ereignis_planung.gd", "/ablauf/ereignis_beginn_ende.gd",
			"/formeln/ereignis_formeln.gd", "/regeln/ereignis_regeln.gd", "/zustand/ereignisse_zustand.gd"]:
		assert_bool(dateien.has(WURZEL + pfad)).override_failure_message("fehlt im Scan: " + pfad).is_true()


# Der Scan scheitert an absichtlichen Verletzungen: jede Regel löst aus.
func test_gegenprobe_loest_jede_regel_aus() -> void:
	var treffer: Array[String] = _scan("probe", VERLETZUNG)
	for regel: String in REGELN:
		assert_bool(treffer.any(func(t: String) -> bool: return t.ends_with(":" + regel))) \
				.override_failure_message("Regel %s nicht ausgelöst" % regel).is_true()


# Kommentar- und Zeichenkettenzeilen bleiben ohne Treffer; jede markierte Zeile trifft ihre Regel.
func test_gegenprobe_trifft_nur_markierte_zeilen() -> void:
	var zeilen: PackedStringArray = VERLETZUNG.split("\n")
	var treffer: Array[String] = _scan("probe", VERLETZUNG)
	for t: String in treffer:
		assert_str(zeilen[int(t.split(":")[1]) - 1]).contains("VERLETZUNG")
	for i: int in zeilen.size():
		if zeilen[i].contains("# VERLETZUNG "):
			var regel: String = zeilen[i].split("VERLETZUNG ")[1].strip_edges()
			assert_bool(treffer.has("probe:%d:%s" % [i + 1, regel])) \
					.override_failure_message("Zeile %d: %s fehlt" % [i + 1, regel]).is_true()
