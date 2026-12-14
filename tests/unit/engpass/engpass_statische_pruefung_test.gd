## Statische Prüfung von Engpass und Grundsätze (Engpass Story 024; GDD AC-29 Teil statisch, Regel 16).
## Liest `src/systeme/engpass/` als Text und beweist: kein Zufall, keine Wanduhr, kein Fließkomma,
## kein `Node`, kein Signal, kein `call_deferred`, `ab_div` nur in `kais_noetig`, keine konkrete
## Klasse eines anderen Fachsystems und nur Api-Klassen der Matrix (ADR-0005 §8). Der Scan prüft
## nur Code: Kommentare und Zeichenketten werden vorher entfernt. Die Gegenproben laufen auf
## eingebauten Verletzungen und müssen jede Regel auslösen. Ergänzt den Scan aus
## `simulationskern_architektur_scan_test.gd`, ersetzt ihn nicht.
extends GdUnitTestSuite

const WURZEL: String = "res://src/systeme/engpass"
const SYSTEME: String = "res://src/systeme"
const FORMELN: String = "res://src/systeme/engpass/engpass_formeln.gd"
## Die einzige Funktion, in der `ab_div` stehen darf.
const AB_DIV_FUNKTION: String = "kais_noetig"
## Api-Klassen, die Engpass nach der Matrix aufrufen darf: Engpass → Schiffe, Engpass → Wirtschaft.
## `EngpassApi` ist die eigene. Liniennetz und Fracht liest Engpass nur über Lesesichten.
const ERLAUBTE_APIS: Array[String] = ["EngpassApi", "SchiffeApi", "WirtschaftApi"]
## Port-Klassen, die die Matrix fremden Systemen zugesteht.
const ERLAUBTE_PORTS: Array[String] = ["UmlaufQuelle"]
const REGELN: Dictionary = {
	"zufall": "(?<!\\w)(randi|randf|randi_range|randf_range|randomize|rand_from_seed|shuffle|pick_random)\\s*\\(|\\bRandomNumberGenerator\\b|\\bZufallZustand\\b",
	"wanduhr": "(?<![\\w.])(Time|OS|Engine|JavaScriptBridge)\\b",
	"fliesskomma": "\\bfloat\\b|\\b(INF|NAN|PI|TAU)\\b|(?<![\\w.])\\d+\\.\\d+|(?<![\\w.])\\.\\d+|(?<![\\w.])\\d+\\.(?![\\w.])|(?<![\\w.])\\d+[eE][+-]?\\d+\\b|\\bPacked(Float32|Float64)Array\\b|\\b(Vector[234]|Color|Transform[23]D|Basis|Quaternion|Rect2|Plane|AABB|Projection)\\b|(?<![\\w.])(sin|cos|tan|sqrt|pow|log|exp|floor|ceil|round|lerp|fmod|absf|clampf|minf|maxf|snappedf)\\s*\\(",
	"node": "\\b(Node|Node2D|Node3D|Control|CanvasItem|SceneTree|Timer|Input)\\b|(?<![\\w.])get_tree\\s*\\(",
	"signal": "(?<![\\w.])signal\\s+\\w|(?<![\\w.])(emit_signal|call_deferred|set_deferred)\\s*\\(|\\.emit\\s*\\(|\\bCallable\\.call_deferred\\b",
	"ereignis_planen": "(?<![\\w.])(ereignis_planen|plane_ereignis|ereignis_einreihen)\\s*\\(",
}
const AB_DIV: String = "(?<![\\w])ab_div\\b"
const KLASSE: String = "(?<![\\w.])class_name\\s+(\\w+)"
const BEZEICHNER: String = "\\b[A-Z][A-Za-z0-9]*\\b"
## Probe: je eine Verletzung je Regel, eine pro Zeile, mit dem Regelnamen dahinter.
const VERLETZUNG: String = """
var a: float = 1  # VERLETZUNG fliesskomma
var b: int = randi()  # VERLETZUNG zufall
var c: int = Time.get_ticks_msec()  # VERLETZUNG wanduhr
extends Node  # VERLETZUNG node
signal x_geaendert  # VERLETZUNG signal
func f() -> void: call_deferred(&"f")  # VERLETZUNG signal
var d: int = ereignis_planen(1)  # VERLETZUNG ereignis_planen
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


## Sammelt alle .gd-Dateien unter `pfad` rekursiv.
func _dateien(pfad: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_dateien(pfad.path_join(ordner)))
	return ergebnis


## Die Zeilen einer Datei, auf Code reduziert (Kommentar und Zeichenketten entfernt).
func _code_zeilen(datei: String) -> PackedStringArray:
	var zeilen: PackedStringArray = FileAccess.get_file_as_string(datei).split("\n")
	for i: int in zeilen.size():
		zeilen[i] = _code(zeilen[i])
	return zeilen


## Namen der Klassen unter `src/systeme/<system>/` für alle Systeme außer Engpass, ohne Api-Ordner,
## Lesesichten und erlaubte Ports. Das sind die konkreten Klassen, die Engpass nicht nennen darf.
func _fremde_klassen() -> Dictionary:
	var namen: Dictionary = {}
	var regex: RegEx = RegEx.new()
	assert_int(regex.compile(KLASSE)).is_equal(OK)
	for system: String in DirAccess.get_directories_at(SYSTEME):
		if system == "engpass":
			continue
		for datei: String in _dateien(SYSTEME.path_join(system)):
			if datei.contains("/api/"):
				continue
			for zeile: String in _code_zeilen(datei):
				var m: RegExMatch = regex.search(zeile)
				if m != null and not m.get_string(1).ends_with("Lesesicht") and not ERLAUBTE_PORTS.has(m.get_string(1)):
					namen[m.get_string(1)] = system
	return namen


func test_ac29_quelltext_ohne_verbotene_token() -> void:
	# AC-29 (Teil statisch): Zufall, Wanduhr, Fließkomma, Node, Signal, call_deferred, Ereignisplanung.
	var treffer: Array[String] = []
	for datei: String in _dateien(WURZEL):
		treffer.append_array(_scan(datei, FileAccess.get_file_as_string(datei)))
	assert_array(treffer).is_empty()


func test_scan_deckt_den_engpass_quelltext_ab() -> void:
	# Schutz gegen einen leeren Scan.
	var dateien: Array[String] = _dateien(WURZEL)
	assert_bool(dateien.has(FORMELN)).is_true()
	assert_bool(dateien.has(WURZEL + "/engpass.gd")).is_true()
	assert_bool(dateien.has(WURZEL + "/engpass_zustand.gd")).is_true()
	assert_bool(dateien.has(WURZEL + "/api/engpass_api.gd")).is_true()


func test_ac29_ab_div_nur_in_kais_noetig() -> void:
	# AC-29 (Teil statisch): jedes Vorkommen von `ab_div` liegt in `kais_noetig`; es gibt eines.
	var regex: RegEx = RegEx.new()
	assert_int(regex.compile(AB_DIV)).is_equal(OK)
	var funktion: RegEx = RegEx.new()
	assert_int(funktion.compile("^\\s*(static\\s+)?func\\s+(\\w+)")).is_equal(OK)
	var treffer: Array[String] = []
	var in_kais_noetig: int = 0
	for datei: String in _dateien(WURZEL):
		var aktuelle: String = ""
		for zeile: String in _code_zeilen(datei):
			var f: RegExMatch = funktion.search(zeile)
			if f != null:
				aktuelle = f.get_string(2)
			if regex.search(zeile) != null:
				if datei == FORMELN and aktuelle == AB_DIV_FUNKTION:
					in_kais_noetig += 1
				else:
					treffer.append("%s:%s" % [datei, aktuelle])
	assert_array(treffer).is_empty()
	assert_int(in_kais_noetig).is_equal(1)


func test_ac29_nur_matrix_klassen() -> void:
	# AC-29 / Matrix (statisch): keine konkrete Klasse eines anderen Systems, nur erlaubte Api-Klassen,
	# kein `preload`/`load` auf Pfade außerhalb von Engpass.
	var fremd: Dictionary = _fremde_klassen()
	assert_bool(fremd.is_empty()).is_false()
	var bezeichner: RegEx = RegEx.new()
	assert_int(bezeichner.compile(BEZEICHNER)).is_equal(OK)
	var laden: RegEx = RegEx.new()
	assert_int(laden.compile("(preload|load)\\s*\\(\\s*\"res://(?!src/systeme/engpass/)")).is_equal(OK)
	var treffer: Array[String] = []
	for datei: String in _dateien(WURZEL):
		for zeile: String in FileAccess.get_file_as_string(datei).split("\n"):
			if laden.search(zeile.strip_edges().split("#")[0]) != null and not zeile.strip_edges().begins_with("#"):
				treffer.append("%s: Ladepfad %s" % [datei, zeile.strip_edges()])
		for zeile: String in _code_zeilen(datei):
			for m: RegExMatch in bezeichner.search_all(zeile):
				var name: String = m.get_string()
				if fremd.has(name):
					treffer.append("%s: konkrete Klasse %s aus %s" % [datei, name, fremd[name]])
				elif name.ends_with("Api") and not ERLAUBTE_APIS.has(name):
					treffer.append("%s: Api %s nicht in der Matrix" % [datei, name])
	assert_array(treffer).is_empty()


func test_ac29_ereignisarten_leer_und_kein_zufall_im_vertrag() -> void:
	# AC-29 (Teil statisch): 0 eigene Ereignisarten; die Hooks von Engpass nehmen keinen Zufall an.
	var hulle: Engpass = Engpass.new(KernEinstellungen.new(), null, null)
	assert_array(hulle.ereignisarten()).is_empty()
	for datei: String in _dateien(WURZEL):
		for zeile: String in _code_zeilen(datei):
			assert_bool(zeile.contains("Zufall")).override_failure_message("Zufall in %s" % datei).is_false()


func test_gegenprobe_loest_jede_regel_aus() -> void:
	# Story-Anforderung: der Scan scheitert an absichtlichen Verletzungen.
	var treffer: Array[String] = _scan("probe", VERLETZUNG)
	for regel: String in REGELN:
		assert_bool(treffer.any(func(t: String) -> bool: return t.ends_with(":" + regel))).override_failure_message("Regel %s nicht ausgelöst" % regel).is_true()


func test_gegenprobe_trifft_nur_markierte_zeilen() -> void:
	# Kommentar- und Zeichenkettenzeilen bleiben ohne Treffer; jede markierte Zeile trifft ihre Regel.
	var zeilen: PackedStringArray = VERLETZUNG.split("\n")
	var treffer: Array[String] = _scan("probe", VERLETZUNG)
	for t: String in treffer:
		var nr: int = int(t.split(":")[1])
		assert_str(zeilen[nr - 1]).contains("VERLETZUNG")
	for i: int in zeilen.size():
		if zeilen[i].contains("# VERLETZUNG "):
			var regel: String = zeilen[i].split("VERLETZUNG ")[1].strip_edges()
			assert_bool(treffer.has("probe:%d:%s" % [i + 1, regel])).override_failure_message("Zeile %d: %s fehlt" % [i + 1, regel]).is_true()


func test_gegenprobe_ab_div_ausserhalb_wird_erkannt() -> void:
	var regex: RegEx = RegEx.new()
	assert_int(regex.compile(AB_DIV)).is_equal(OK)
	assert_bool(regex.search(_code("return Festkomma.ab_div(a, b, f)")) != null).is_true()
	assert_bool(regex.search(_code("# ab_div im Kommentar")) == null).is_true()
