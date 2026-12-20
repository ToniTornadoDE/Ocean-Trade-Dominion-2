## Prüft die reinen Umrechnungen von [WebPlattform] (web-plattform/003, AC-3).
extends GdUnitTestSuite


func test_gleiche_breite_ergibt_denselben_wert() -> void:
	assert_float(WebPlattform.godot_aus_css(300.0, 390.0, 390.0)).is_equal(300.0)


func test_umrechnung_bei_verschiedenen_godot_breiten() -> void:
	assert_float(WebPlattform.godot_aus_css(300.0, 780.0, 390.0)).is_equal(600.0)
	assert_float(WebPlattform.godot_aus_css(300.0, 195.0, 390.0)).is_equal(150.0)
	assert_float(WebPlattform.godot_aus_css(291.0, 360.0, 390.0)).is_equal_approx(268.6153846, 0.0001)


func test_null_bleibt_null() -> void:
	assert_float(WebPlattform.godot_aus_css(0.0, 390.0, 390.0)).is_equal(0.0)


func test_negative_rohwerte_werden_null() -> void:
	assert_float(WebPlattform.godot_aus_css(-12.5, 390.0, 390.0)).is_equal(0.0)


func test_ungueltige_breiten_ergeben_null() -> void:
	assert_float(WebPlattform.godot_aus_css(100.0, 0.0, 390.0)).is_equal(0.0)
	assert_float(WebPlattform.godot_aus_css(100.0, 390.0, 0.0)).is_equal(0.0)
	assert_float(WebPlattform.godot_aus_css(100.0, -1.0, 390.0)).is_equal(0.0)
	assert_float(WebPlattform.godot_aus_css(100.0, 390.0, NAN)).is_equal(0.0)
	assert_float(WebPlattform.godot_aus_css(NAN, 390.0, 390.0)).is_equal(0.0)
	assert_float(WebPlattform.godot_aus_css(INF, 390.0, 390.0)).is_equal(0.0)


func test_rechteck_in_css_ist_die_umkehrung() -> void:
	var r: Rect2 = Rect2(10.0, 20.0, 100.0, 40.0)
	var css: Rect2 = WebPlattform.rechteck_in_css(r, 780.0, 390.0)
	assert_that(css).is_equal(Rect2(5.0, 10.0, 50.0, 20.0))
	assert_float(WebPlattform.godot_aus_css(css.size.x, 780.0, 390.0)).is_equal(r.size.x)


func test_rechteck_bleibt_bei_ungueltiger_breite() -> void:
	var r: Rect2 = Rect2(1.0, 2.0, 3.0, 4.0)
	assert_that(WebPlattform.rechteck_in_css(r, 0.0, 390.0)).is_equal(r)
	assert_that(WebPlattform.rechteck_in_css(r, 390.0, 0.0)).is_equal(r)
