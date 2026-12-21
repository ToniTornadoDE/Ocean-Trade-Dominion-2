## Prüft die Safe Area in [WebPlattform] mit dem Fake der Brücke (web-plattform/005, AC-2; ADR-0009 §4, §2). Das Messen im
## Skript prüft `plattform_shell_presets_test.gd`, den Browser der Chromium-Lauf (Evidence web-plattform-005).
extends GdUnitTestSuite

var _breite: float = 390.0
var _bruecke: FakePlattformBruecke
var _p: WebPlattform
var _lagen: Array[PlattformLage] = []


func before_test() -> void:
	_breite = 390.0
	_lagen = []
	_bruecke = FakePlattformBruecke.new()
	_bruecke.fensterbreite = 390.0
	_p = WebPlattform.new(_bruecke, func() -> float: return _breite)
	_p.lage_geaendert.connect(func(l: PlattformLage) -> void: _lagen.append(l))


func _safe(o: float, r: float, u: float, l: float) -> void:
	_bruecke.einspeisen(WebPlattform.MELDUNG_SAFE, {"o": o, "r": r, "u": u, "l": l}, -1)


func test_meldung_setzt_die_vier_werte_und_sendet_einmal() -> void:
	# Act
	_safe(47.0, 0.0, 34.0, 0.0)
	# Assert
	assert_int(_lagen.size()).is_equal(1)
	var l: PlattformLage = _p.lage()
	assert_float(l.safe_o).is_equal(47.0)
	assert_float(l.safe_r).is_equal(0.0)
	assert_float(l.safe_u).is_equal(34.0)
	assert_float(l.safe_l).is_equal(0.0)
	assert_bool(_lagen[0] == l).is_true()


func test_werte_werden_in_godot_einheiten_umgerechnet() -> void:
	# Arrange: doppelte Godot-Breite, Faktor 2.
	_breite = 780.0
	# Act
	_safe(47.0, 10.0, 34.0, 5.0)
	# Assert
	var l: PlattformLage = _p.lage()
	assert_float(l.safe_o).is_equal(94.0)
	assert_float(l.safe_r).is_equal(20.0)
	assert_float(l.safe_u).is_equal(68.0)
	assert_float(l.safe_l).is_equal(10.0)


func test_gleiche_meldung_sendet_nichts() -> void:
	_safe(47.0, 0.0, 34.0, 0.0)
	_safe(47.0, 0.0, 34.0, 0.0)
	assert_int(_lagen.size()).is_equal(1)


func test_aenderung_eines_werts_sendet_wieder() -> void:
	_safe(47.0, 0.0, 34.0, 0.0)
	_safe(0.0, 47.0, 21.0, 47.0)
	assert_int(_lagen.size()).is_equal(2)
	assert_float(_p.lage().safe_r).is_equal(47.0)


func test_negative_und_ungueltige_werte_ergeben_null() -> void:
	_safe(47.0, 3.0, 34.0, 3.0)
	_bruecke.einspeisen(WebPlattform.MELDUNG_SAFE, {"o": -5.0, "r": "x", "u": NAN, "l": null}, -1)
	var l: PlattformLage = _p.lage()
	assert_float(l.safe_o + l.safe_r + l.safe_u + l.safe_l).is_equal(0.0)


func test_meldung_ohne_dictionary_wird_verworfen() -> void:
	_bruecke.einspeisen(WebPlattform.MELDUNG_SAFE, [47, 0, 34, 0], -1)
	assert_array(_lagen).is_empty()


func test_uebrige_felder_bleiben_unveraendert() -> void:
	# Arrange: Tastaturhöhe vorher gesetzt.
	_bruecke.einspeisen(WebPlattform.MELDUNG_TASTATUR, 300.0, -1)
	# Act
	_safe(47.0, 0.0, 34.0, 0.0)
	# Assert
	var l: PlattformLage = _p.lage()
	assert_float(l.tastatur_hoehe).is_equal(300.0)
	assert_int(l.schrift_faktor_pm).is_equal(1000)
	assert_bool(l.querformat).is_false()
