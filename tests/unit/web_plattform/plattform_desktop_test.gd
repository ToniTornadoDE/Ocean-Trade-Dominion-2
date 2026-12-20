## Prüft [DesktopPlattform] (web-plattform/001, AC-2): neutrale Werte, wirkungslose Methoden, keine Signale.
extends GdUnitTestSuite

var _signale: Array[String] = []


func before_test() -> void:
	_signale = []


func _lauschen(p: PlattformPort) -> void:
	p.lage_geaendert.connect(func(_l: PlattformLage) -> void: _signale.append("lage"))
	p.zurueck_geste.connect(func() -> void: _signale.append("zurueck"))
	p.texteingabe_geaendert.connect(func(_t: String) -> void: _signale.append("text"))
	p.texteingabe_beendet.connect(func(_g: StringName) -> void: _signale.append("beendet"))


func test_ist_ein_plattform_port() -> void:
	var p: PlattformPort = DesktopPlattform.new()
	assert_object(p).is_not_null()


func test_lage_hat_die_werte_aus_adr_0009_2() -> void:
	var l: PlattformLage = DesktopPlattform.new().lage()
	assert_float(l.safe_o + l.safe_u + l.safe_l + l.safe_r).is_equal(0.0)
	assert_float(l.tastatur_hoehe).is_equal(0.0)
	assert_bool(l.ist_ios).is_false()
	assert_bool(l.ist_app).is_false()
	assert_bool(l.reduzierte_bewegung_system).is_false()
	assert_int(l.schrift_faktor_pm).is_equal(1000)
	assert_bool(l.schrift_system_lesbar).is_false()
	assert_bool(l.ansage_ueber_host).is_false()
	assert_bool(l.querformat).is_false()


func test_lage_ist_immer_dieselbe_instanz() -> void:
	var p: DesktopPlattform = DesktopPlattform.new()
	assert_bool(p.lage() == p.lage()).is_true()


func test_geraet_lesen_liefert_leer_und_schreiben_false() -> void:
	var p: DesktopPlattform = DesktopPlattform.new()
	assert_bool(p.geraet_schreiben("schluessel", "wert")).is_false()
	assert_str(p.geraet_lesen("schluessel")).is_equal("")


func test_texteingabe_und_ansage_wirken_nicht_und_senden_nichts() -> void:
	var p: DesktopPlattform = DesktopPlattform.new()
	_lauschen(p)
	p.texteingabe_oeffnen(&"name", "Vorgabe", Rect2(1, 2, 3, 4))
	p.texteingabe_setzen("neu")
	p.texteingabe_schliessen()
	p.live_ansage("Hallo")
	assert_array(_signale).is_empty()
	assert_bool(p.lage().gleich(PlattformLage.new())).is_true()
