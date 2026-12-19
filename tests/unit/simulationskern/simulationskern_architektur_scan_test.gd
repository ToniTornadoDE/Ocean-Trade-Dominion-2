## Architektur-Scan des Quelltexts (Story 021; Kern AC-02, AC-58 Quelltext-Teil).
## Liest `src/` als Text und beweist: keine Wanduhr, kein freier Zufall, kein Fließkomma,
## keine transzendenten Funktionen, keine UI-Bezüge, keine Tag-Listen. Der Scan prüft nur Code:
## Kommentare und Zeichenketten werden vorher entfernt. Die Gegenprobe läuft auf
## `scan_verletzung.gd.txt` und muss jede Regel auslösen. Der Zustandsteil von AC-58 (nach `SZ`)
## gehört zu Story 023.
extends GdUnitTestSuite

const WURZEL: String = "res://src"
const VERLETZUNG: String = "res://tests/fixtures/simulationskern/scan_verletzung.gd.txt"
## Ausgenommen: Host (liest die Wanduhr), die Adapter des Spielstands (Browser-Brücke) und die
## Darstellung `src/anzeige/` (Presentation-Schicht mit `Control` und Fließkomma, architecture.md
## Schichtentabelle; sie liest nur Lesesichten und schreibt keinen Simulationszustand).
const AUSGENOMMEN: Array[String] = ["host", "spielstand/adapter", "anzeige"]
const REGELN: Dictionary = {
	"wanduhr": "(?<![\\w.])(Time|OS|Engine|JavaScriptBridge)\\b",
	"zufall": "(?<!\\w)(randi|randf|randi_range|randf_range|randomize|rand_from_seed|shuffle|pick_random)\\s*\\(|\\bRandomNumberGenerator\\b",
	"fliesskomma": "\\bfloat\\b|\\b(INF|NAN|PI|TAU)\\b|(?<![\\w.])\\d+\\.\\d+|(?<![\\w.])\\.\\d+|(?<![\\w.])\\d+\\.(?![\\w.])|(?<![\\w.])\\d+[eE][+-]?\\d+\\b|\\bPacked(Float32|Float64)Array\\b|\\b(Vector[234]|Color|Transform[23]D|Basis|Quaternion|Rect2|Plane|AABB|Projection)\\b",
	"transzendent": "(?<![\\w.])(sin|cos|tan|asin|acos|atan|atan2|sqrt|pow|log|exp|sinh|cosh|tanh|floor|ceil|round|floorf|ceilf|roundf|snappedf|lerp|lerpf|lerp_angle|inverse_lerp|remap|ease|smoothstep|move_toward|deg_to_rad|rad_to_deg|fmod|fposmod|absf|signf|clampf|minf|maxf)\\s*\\(",
	"ui": "\\b(Node|Node2D|Node3D|Control|CanvasItem|CanvasLayer|Viewport|SceneTree|Window|Label|Button|Sprite2D|Sprite3D|Timer|Camera2D|Camera3D|AnimationPlayer|Input|DisplayServer|RenderingServer|PackedScene)\\b|(?<![\\w.])get_tree\\s*\\(",
	"tags": "(?<![A-Za-z0-9_])tags?(?![A-Za-z0-9])|(?<![A-Za-z0-9])_tags?(?![A-Za-z0-9])|_tags(?![A-Za-z0-9])",
}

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


## Scannt Text; liefert Treffer als "<name>:<zeile>:<regel>".
func _scan(name: String, text: String) -> Array[String]:
	var treffer: Array[String] = []
	var zeilen: PackedStringArray = text.split("\n")
	for i: int in zeilen.size():
		var code: String = _code(zeilen[i])
		for regel: String in _regex_regeln:
			if (_regex_regeln[regel] as RegEx).search(code) != null:
				treffer.append("%s:%d:%s" % [name, i + 1, regel])
	return treffer


## Sammelt alle .gd-Dateien unter `pfad` (res://-Pfad), ohne ausgenommene Ordner.
func _dateien(pfad: String, relativ: String, ergebnis: Array[String]) -> void:
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		var rel: String = ordner if relativ == "" else relativ + "/" + ordner
		if not AUSGENOMMEN.has(rel):
			_dateien(pfad.path_join(ordner), rel, ergebnis)


func _quelltext_treffer() -> Array[String]:
	var dateien: Array[String] = []
	_dateien(WURZEL, "", dateien)
	var treffer: Array[String] = []
	for datei: String in dateien:
		treffer.append_array(_scan(datei, FileAccess.get_file_as_string(datei)))
	return treffer


func test_quelltext_hat_keine_verletzung() -> void:
	# AC-02, AC-58 (Quelltext-Teil)
	assert_array(_quelltext_treffer()).is_empty()


func test_scan_deckt_kern_und_wertbaum_ab() -> void:
	# Schutz gegen einen leeren Scan: Pfade werden aus src/ abgeleitet.
	var dateien: Array[String] = []
	_dateien(WURZEL, "", dateien)
	assert_bool(dateien.any(func(p: String) -> bool: return p.begins_with("res://src/kern/"))).is_true()
	assert_bool(dateien.any(func(p: String) -> bool: return p.begins_with("res://src/gemeinsam/wertbaum/"))).is_true()
	assert_bool(dateien.any(func(p: String) -> bool: return p.begins_with("res://src/host/"))).is_false()
	assert_bool(dateien.any(func(p: String) -> bool: return p.begins_with("res://src/spielstand/adapter/"))).is_false()


func test_gegenprobe_loest_jede_regel_aus() -> void:
	# Der Scan scheitert an einer absichtlichen Verletzung (Story-Anforderung).
	var text: String = FileAccess.get_file_as_string(VERLETZUNG)
	assert_str(text).is_not_empty()
	var treffer: Array[String] = _scan("fixture", text)
	for regel: String in REGELN:
		assert_bool(treffer.any(func(t: String) -> bool: return t.ends_with(":" + regel))).override_failure_message("Regel %s nicht ausgelöst" % regel).is_true()


func test_gegenprobe_trifft_nur_markierte_zeilen() -> void:
	# Kommentar- und Zeichenkettenzeilen (Zeilen ohne VERLETZUNG) bleiben ohne Treffer.
	var zeilen: PackedStringArray = FileAccess.get_file_as_string(VERLETZUNG).split("\n")
	var treffer: Array[String] = _scan("fixture", "\n".join(zeilen))
	for t: String in treffer:
		var nr: int = int(t.split(":")[1])
		assert_str(zeilen[nr - 1]).contains("VERLETZUNG")
	for i: int in zeilen.size():
		if zeilen[i].contains("  # VERLETZUNG "):
			var regel: String = zeilen[i].split("VERLETZUNG ")[1].strip_edges()
			assert_bool(treffer.has("fixture:%d:%s" % [i + 1, regel])).override_failure_message("Zeile %d: %s fehlt" % [i + 1, regel]).is_true()
