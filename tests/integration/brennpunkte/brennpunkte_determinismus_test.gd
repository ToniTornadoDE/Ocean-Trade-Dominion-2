## Brennpunkte Story 018: Determinismus über alle Befundarten, headless (GDD Regel 13, AC-23; AC-4 letzte Zeile;
## TR-brennpunkte-003, TR-brennpunkte-008). Zwei Läufe über 10 Spieltage mit echten Systemen, einer mit umgekehrter
## Einfügefolge gleichzeitiger Ereignisse, mit 1000 Lesungen nach jedem Ereignis. Der Web-Teil (Chromium, Safari)
## läuft über die Szene `?szene=brennpunkte` und liegt nicht hier. Dazu der statische Scan über `src/systeme/brennpunkte/`.
extends GdUnitTestSuite

const LESUNGEN: int = 1000
## Die 1000 Lesungen folgen auf jedes so vielte Ereignis, auf die übrigen eine (Laufzeit: 705 Ereignisse in 10 Tagen).
const VOLL_JEDE: int = 50
const WURZEL: String = "res://src/systeme/brennpunkte"
const SYSTEME: String = "res://src/systeme"
const REGELN: Dictionary = {
	"zufall": "(?<!\\w)(randi|randf|randi_range|randf_range|randomize|rand_from_seed|shuffle|pick_random)\\s*\\(|\\bRandomNumberGenerator\\b|\\bZufallZustand\\b|\\bZufall\\b",
	"zeit": "(?<![\\w.])(Time|OS|Engine|JavaScriptBridge)\\b",
	"fliesskomma": "\\bfloat\\b|\\b(INF|NAN|PI|TAU)\\b|(?<![\\w.])\\d+\\.\\d+|(?<![\\w.])\\.\\d+|(?<![\\w.])\\d+[eE][+-]?\\d+\\b|\\bPacked(Float32|Float64)Array\\b|\\b(Vector[234]|Color|Transform[23]D)\\b|(?<![\\w.])(sin|cos|tan|sqrt|pow|log|exp|floor|ceil|round|lerp|fmod|absf|clampf|minf|maxf|snappedf)\\s*\\(",
	"ereignis_planen": "(?<![\\w.])(ereignis_planen|plane_ereignis|ereignis_einreihen|geplante_ereignisse|ereignisarten)\\s*\\(",
}
const VERLETZUNG: String = """
var a: float = 1  # VERLETZUNG fliesskomma
var b: int = randi()  # VERLETZUNG zufall
var c: int = Time.get_ticks_msec()  # VERLETZUNG zeit
var d: int = ereignis_planen(1)  # VERLETZUNG ereignis_planen
# float randi() Time.now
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


func _code(zeile: String) -> String:
	var ohne: String = _regex_zeichenkette.sub(zeile, "\"\"", true)
	var stelle: int = ohne.find("#")
	return ohne if stelle < 0 else ohne.substr(0, stelle)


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


# AC-23 (headless), Teil 1 (Engpass erst im Schlussblock nach dem letzten Ereignis): Listen, Kataloge, Log und P sind bei umgekehrter Einfügefolge bitgleich;
# alle vier Befundarten kommen im Lauf vor; jede der 1000 Lesungen nach einem Ereignis gleicht der ersten.
func test_ac23_umgekehrte_einfuegefolge_gibt_gleiche_listen_kataloge_log_und_p() -> void:
	var a: BmDeterminismusLauf.Ergebnis = BmDeterminismusLauf.laufen(false, LESUNGEN, VOLL_JEDE)
	var b: BmDeterminismusLauf.Ergebnis = BmDeterminismusLauf.laufen(true, LESUNGEN, VOLL_JEDE)
	print("BRENNPUNKTE_DET_JSON ", JSON.stringify(a.als_wert("headless")))
	assert_int(a.ereignisse).is_greater(20)
	assert_int(a.lesungen).is_equal((a.ereignisse + VOLL_JEDE - 1) / VOLL_JEDE * (LESUNGEN - 1) + a.ereignisse + LESUNGEN)
	assert_int(a.lesungen_mit_wirkung).is_equal(0)
	assert_int(a.fehler).is_equal(0)
	assert_int(a.abweichende_lesungen).is_equal(0)
	assert_int(b.abweichende_lesungen).is_equal(0)
	assert_array(a.arten).is_equal([Brennpunkt.Art.ENGPASS, Brennpunkt.Art.FRACHTBERG, Brennpunkt.Art.TAKT,
			Brennpunkt.Art.LEER])
	assert_array(a.p).is_not_empty()
	assert_array(b.listen).is_equal(a.listen)
	assert_array(b.kataloge).is_equal(a.kataloge)
	assert_array(b.log).is_equal(a.log)
	assert_array(b.p).is_equal(a.p)
	assert_str(b.zustand_nachher).is_equal(a.zustand_nachher)


# AC-23 (headless), Teil 2: 0 Zufallswerte, 0 geplante Ereignisse durch die Lesungen, kein geschriebener
# Zustand (Prüfsumme der Abschnitte unverändert durch die Lesungen), E ist 0.
func test_ac23_brennpunkte_zieht_keinen_zufall_plant_nichts_schreibt_nichts_und_e_ist_0() -> void:
	var r: BmDeterminismusLauf.Ergebnis = BmDeterminismusLauf.laufen(false, 20, 100)
	assert_int(r.zufallswerte).is_equal(0)
	assert_int(r.fehler).is_equal(0)
	assert_int(r.lesungen_mit_wirkung).is_equal(0)
	# Der Lauf mit mehr Lesungen endet im selben Zustand: die Lesungen schreiben nichts.
	var wenig: BmDeterminismusLauf.Ergebnis = BmDeterminismusLauf.laufen(false, 1, 1)
	assert_str(r.zustand_nachher).is_equal(wenig.zustand_nachher)
	assert_array(r.log).is_equal(wenig.log)
	assert_array(r.p).is_equal(wenig.p)
	assert_array(r.listen).is_equal(wenig.listen)


# AC-4 letzte Zeile (headless): `teil_still` bei `t_jetzt` 2^33 - 1 ohne Überlauf.
func test_ac4_teil_still_grenze_2_hoch_33_ohne_ueberlauf() -> void:
	var r: BmDeterminismusLauf.Ergebnis = BmDeterminismusLauf.laufen(false, 1)
	var erwartet: int = (8589934591 * 1000 + 21600) / 43200
	assert_int(r.teil_still_grenze).is_equal(erwartet)


# Scan: kein Fließkomma, kein Zufall, keine Zeitabfrage, keine Ereignisplanung in `src/systeme/brennpunkte/`.
func test_scan_quelltext_ohne_verbotene_token() -> void:
	var dateien: Array[String] = _dateien(WURZEL)
	assert_bool(dateien.has(WURZEL + "/brennpunkte_lesesicht.gd")).is_true()
	var treffer: Array[String] = []
	for datei: String in dateien:
		treffer.append_array(_scan(datei, FileAccess.get_file_as_string(datei)))
	assert_array(treffer).is_empty()


# Scan: keine Nennung konkreter Klassen anderer Systeme (außer Lesesichten und Api/Port-Klassen).
func test_scan_keine_konkreten_klassen_anderer_systeme() -> void:
	var klasse: RegEx = RegEx.new()
	assert_int(klasse.compile("(?<![\\w.])class_name\\s+(\\w+)")).is_equal(OK)
	var fremd: Dictionary = {}
	for system: String in DirAccess.get_directories_at(SYSTEME):
		if system == "brennpunkte":
			continue
		for datei: String in _dateien(SYSTEME.path_join(system)):
			if datei.contains("/api/"):
				continue
			for zeile: String in FileAccess.get_file_as_string(datei).split("\n"):
				var m: RegExMatch = klasse.search(_code(zeile))
				if m != null and not m.get_string(1).ends_with("Lesesicht"):
					fremd[m.get_string(1)] = system
	assert_bool(fremd.is_empty()).is_false()
	var bezeichner: RegEx = RegEx.new()
	assert_int(bezeichner.compile("\\b[A-Z][A-Za-z0-9]*\\b")).is_equal(OK)
	var treffer: Array[String] = []
	for datei: String in _dateien(WURZEL):
		for zeile: String in FileAccess.get_file_as_string(datei).split("\n"):
			for m: RegExMatch in bezeichner.search_all(_code(zeile)):
				if fremd.has(m.get_string()):
					treffer.append("%s: %s aus %s" % [datei, m.get_string(), fremd[m.get_string()]])
	assert_array(treffer).is_empty()


func test_scan_gegenprobe_loest_jede_regel_aus() -> void:
	var treffer: Array[String] = _scan("probe", VERLETZUNG)
	for regel: String in REGELN:
		assert_bool(treffer.any(func(t: String) -> bool: return t.ends_with(":" + regel))).override_failure_message(
				"Regel %s nicht ausgelöst" % regel).is_true()
	assert_int(treffer.size()).is_equal(4)
