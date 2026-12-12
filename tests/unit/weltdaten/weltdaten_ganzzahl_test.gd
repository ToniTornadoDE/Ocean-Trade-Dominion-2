## Prüft den Ganzzahl-Parser (Weltdaten Story 001, ADR-0004 Abschnitt 2, Weltdaten AC-14).
extends GdUnitTestSuite

const INT64_MAX: int = 9223372036854775807
const INT64_MIN: int = -9223372036854775808
const NICHT: StringName = &"nicht_ganzzahlig"


func _ok(text: String, erwartet: int) -> void:
	var e: GanzzahlErgebnis = Ganzzahl.lesen(text)
	assert_bool(e.ok).override_failure_message("'%s' sollte lesbar sein" % text).is_true()
	assert_int(e.wert).is_equal(erwartet)
	assert_str(String(e.art)).is_equal("")


func _fehler(roh: Variant, art: StringName) -> void:
	var e: GanzzahlErgebnis = Ganzzahl.lesen(roh)
	assert_bool(e.ok).override_failure_message("'%s' sollte scheitern" % str(roh)).is_false()
	assert_str(String(e.art)).is_equal(String(art))


# AC 1
func test_gueltige_schreibweisen() -> void:
	_ok("65", 65)
	_ok("65.0", 65)
	_ok("65.000", 65)
	_ok("-0", 0)
	_ok("0", 0)
	_ok("-3", -3)
	_ok("0.0", 0)


func test_ungueltige_schreibweisen_sind_nicht_ganzzahlig() -> void:
	for t: String in ["65.5", "6.5e1", "+65", "065", " 65", "65 ", "65.", "", "-", "-.0", ".0", "00", "-065", "65.05", "65.0.0", "0x10", "6 5", "٦٥"]:
		_fehler(t, NICHT)


func test_rohe_nicht_string_werte_sind_nicht_ganzzahlig() -> void:
	_fehler(65, NICHT)
	_fehler(65.0, NICHT)
	_fehler(true, NICHT)
	_fehler(null, NICHT)
	_fehler(&"65", NICHT)


func test_nie_gerundet() -> void:
	_fehler("65.9999", NICHT)
	_fehler("0.5", NICHT)


# AC 2
func test_int64_grenzen() -> void:
	_ok("9223372036854775807", INT64_MAX)
	_ok("-9223372036854775808", INT64_MIN)
	_ok("-9223372036854775807", -INT64_MAX)
	_ok("9223372036854775807.000", INT64_MAX)


func test_ueberlauf_ist_bereich() -> void:
	_fehler("9223372036854775808", &"bereich")
	_fehler("-9223372036854775809", &"bereich")
	_fehler("99999999999999999999", &"bereich")
	_fehler("92233720368547758070", &"bereich")
	_fehler("-99999999999999999999.0", &"bereich")


func test_grammatikverstoss_hat_vorrang_vor_ueberlauf() -> void:
	_fehler("9223372036854775808.5", NICHT)
	_fehler("99999999999999999999.", NICHT)


# AC 3
func test_milli_wert_liest_als_ganzzahl() -> void:
	var feld: Dictionary = {"rumpf_fps_milli": "1000"}
	var e: GanzzahlErgebnis = Ganzzahl.lesen(feld["rumpf_fps_milli"])
	assert_bool(e.ok).is_true()
	assert_int(e.wert).is_equal(1000)
	_fehler("1.5", NICHT)


# AC 4
func test_architektur_scan_ohne_float_und_int_aufrufe() -> void:
	var datei: FileAccess = FileAccess.open("res://src/welt/ganzzahl.gd", FileAccess.READ)
	assert_object(datei).is_not_null()
	var quelle: String = datei.get_as_text()
	var rx: RegEx = RegEx.new()
	rx.compile("to_float|to_int|float\\(|(?<![A-Za-z0-9_])int\\(")
	var treffer: Array[RegExMatch] = rx.search_all(quelle)
	assert_int(treffer.size()).is_equal(0)
