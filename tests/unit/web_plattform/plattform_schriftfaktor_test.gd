## Prüft Schriftfaktor und Lesbarkeit der [WebPlattform] (web-plattform/004, ADR-0009 §11; AC-1, AC-2).
extends GdUnitTestSuite

var _ios: bool = true
var _gemeldet: int = 0


func before_test() -> void:
	_ios = true
	_gemeldet = 0


func _ist_ios() -> bool:
	return _ios


func _breite() -> float:
	return 390.0


func _bauen(p8: bool, bruecke: FakePlattformBruecke) -> WebPlattform:
	var p: WebPlattform = WebPlattform.new(bruecke, _breite, _ist_ios, p8)
	p.lage_geaendert.connect(func(_l: PlattformLage) -> void: _gemeldet += 1)
	return p


func _messung(px: float, unterstuetzt: bool = true) -> Dictionary:
	return {"px": px, "unterstuetzt": unterstuetzt}


func test_formel_an_den_grenzen() -> void:
	assert_int(WebPlattform.schrift_faktor_aus_px(17.0)).is_equal(1000)
	assert_int(WebPlattform.schrift_faktor_aus_px(34.0)).is_equal(2000)
	assert_int(WebPlattform.schrift_faktor_aus_px(8.0)).is_equal(1000)
	assert_int(WebPlattform.schrift_faktor_aus_px(40.0)).is_equal(2000)
	assert_int(WebPlattform.schrift_faktor_aus_px(20.4)).is_equal(1200)


func test_formel_rundet_kaufmaennisch() -> void:
	assert_int(WebPlattform.schrift_faktor_aus_px(17.0 * 1.0007)).is_equal(1001)
	assert_int(WebPlattform.schrift_faktor_aus_px(17.0 * 1.0003)).is_equal(1000)


func test_formel_nicht_endlich_oder_nicht_positiv_ergibt_1000() -> void:
	for roh: float in [NAN, INF, -INF, 0.0, -5.0]:
		assert_int(WebPlattform.schrift_faktor_aus_px(roh)).is_equal(1000)


func test_schalter_p8_ist_standardmaessig_aus() -> void:
	assert_bool(WebPlattform.SCHRIFT_P8_BESTAETIGT).is_false()


func test_ohne_p8_bleibt_alles_neutral_auch_auf_ios() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	var p: WebPlattform = _bauen(false, b)
	b.einspeisen(&"schrift", _messung(25.5), -1)
	assert_int(p.lage().schrift_faktor_pm).is_equal(1000)
	assert_bool(p.lage().schrift_system_lesbar).is_false()
	assert_int(_gemeldet).is_equal(0)


func test_standardbau_ohne_p8_bleibt_neutral() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	var p: WebPlattform = WebPlattform.new(b, _breite, _ist_ios)
	b.einspeisen(&"schrift", _messung(25.5), -1)
	assert_int(p.lage().schrift_faktor_pm).is_equal(1000)
	assert_bool(p.lage().schrift_system_lesbar).is_false()


func test_mit_p8_auf_ios_gilt_der_wert_der_formel() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	var p: WebPlattform = _bauen(true, b)
	b.einspeisen(&"schrift", _messung(25.5), -1)
	assert_int(p.lage().schrift_faktor_pm).is_equal(1500)
	assert_bool(p.lage().schrift_system_lesbar).is_true()
	assert_int(_gemeldet).is_equal(1)


func test_gleiche_messung_meldet_keine_neue_lage() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	var p: WebPlattform = _bauen(true, b)
	b.einspeisen(&"schrift", _messung(25.5), -1)
	b.einspeisen(&"schrift", _messung(25.5), -1)
	assert_int(_gemeldet).is_equal(1)
	assert_int(p.lage().schrift_faktor_pm).is_equal(1500)


func test_mit_p8_aber_nicht_ios_bleibt_neutral() -> void:
	_ios = false
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	var p: WebPlattform = _bauen(true, b)
	b.einspeisen(&"schrift", _messung(25.5), -1)
	assert_int(p.lage().schrift_faktor_pm).is_equal(1000)
	assert_bool(p.lage().schrift_system_lesbar).is_false()


func test_mit_p8_auf_ios_ohne_css_supports_bleibt_neutral() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	var p: WebPlattform = _bauen(true, b)
	b.einspeisen(&"schrift", _messung(25.5, false), -1)
	assert_int(p.lage().schrift_faktor_pm).is_equal(1000)
	assert_bool(p.lage().schrift_system_lesbar).is_false()


func test_unbrauchbare_meldung_setzt_zurueck_auf_neutral() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	var p: WebPlattform = _bauen(true, b)
	b.einspeisen(&"schrift", _messung(25.5), -1)
	b.einspeisen(&"schrift", "kaputt", -1)
	assert_int(p.lage().schrift_faktor_pm).is_equal(1000)
	assert_bool(p.lage().schrift_system_lesbar).is_false()


func test_messung_unter_basis_ergibt_1000_aber_lesbar() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	var p: WebPlattform = _bauen(true, b)
	b.einspeisen(&"schrift", _messung(15.0), -1)
	assert_int(p.lage().schrift_faktor_pm).is_equal(1000)
	assert_bool(p.lage().schrift_system_lesbar).is_true()


func test_meldung_vom_skript_als_json_text_wird_gelesen() -> void:
	var g: Array = WebBruecke.meldung_lesen('["schrift",{"px":20.4,"unterstuetzt":true},-1]')
	assert_that(g[0]).is_equal(&"schrift")
	assert_int(WebPlattform.schrift_faktor_aus_px(float(g[1]["px"]))).is_equal(1200)
	assert_bool(g[1]["unterstuetzt"]).is_true()


func test_desktop_und_feste_plattform_bleiben_neutral() -> void:
	var d: DesktopPlattform = DesktopPlattform.new()
	assert_int(d.lage().schrift_faktor_pm).is_equal(1000)
	assert_bool(d.lage().schrift_system_lesbar).is_false()
	var f: FestePlattform = FestePlattform.new()
	assert_int(f.lage().schrift_faktor_pm).is_equal(1000)
	assert_bool(f.lage().schrift_system_lesbar).is_false()
	var g: FestePlattform = FestePlattform.new(PlattformLage.new({&"schrift_faktor_pm": 1500, &"schrift_system_lesbar": true}))
	assert_int(g.lage().schrift_faktor_pm).is_equal(1500)
