## Bewegung und Textgröße der Textkarte und des Umrisses (einstieg/017; GDD Einstieg AC-25; EI-UX-AC-13, -15, -16;
## UX-Spec `einstieg.md`, Transitions & Animations). Die Zeit wird von Hand fortgeschrieben.
extends GdUnitTestSuite

const LANG: String = "Im Browser bleibt dein Stand womöglich nur einige Tage. Über dieses Band ziehst du in die App um."
const KLEIN: Vector2 = Vector2(320, 568)
const LEISTE_OBEN: float = 496.0
const DAUMEN_OBEN: float = 385.3

var _werte: TextkarteWerte
var _karte: Textkarte


func before_test() -> void:
	_werte = TextkarteWerte.aus_text(FileAccess.get_file_as_string(TextkarteWerte.DATEI))
	_karte = auto_free(Textkarte.new())
	_karte.einrichten(_werte)
	add_child(_karte)
	_karte.set_process(false)
	_karte.size = KLEIN
	_karte.unterkante_setzen(LEISTE_OBEN - _werte.abstand_leiste)


func _schritt(zaehler: String = "1 / 5") -> EinstiegTeil1.Schritt:
	var s: EinstiegTeil1.Schritt = EinstiegTeil1.Schritt.new()
	s.titel = "Probe im Browser"
	s.zaehler = zaehler
	s.text = LANG
	s.links = "Überspringen"
	s.rechts = "Los geht’s"
	return s


func test_die_karte_kommt_nach_der_abdeckung_von_unten() -> void:
	_karte.zeigen(_schritt(), false)
	var ziel: float = LEISTE_OBEN - _werte.abstand_leiste
	assert_float(_karte.flaeche().position.y).is_equal_approx(KLEIN.y, 0.01)

	_karte.fortschreiben(200.0)
	assert_float(_karte.flaeche().position.y).is_equal_approx(KLEIN.y, 0.01)
	_karte.fortschreiben(75.0)
	assert_float(_karte.flaeche().get_rect().end.y).is_greater(ziel)
	assert_float(_karte.flaeche().position.y).is_less(KLEIN.y)
	_karte.fortschreiben(75.0)
	assert_float(_karte.flaeche().get_rect().end.y).is_equal_approx(ziel, 0.01)


func test_der_schrittwechsel_bewegt_die_karte_nicht() -> void:
	_karte.zeigen(_schritt(), false)
	_karte.fortschreiben(350.0)
	_karte.zeigen(_schritt("2 / 5"), false)
	assert_float(_karte.flaeche().get_rect().end.y).is_equal_approx(LEISTE_OBEN - _werte.abstand_leiste, 0.01)
	assert_str((_karte.find_child("Zaehler", true, false) as Label).text).is_equal("2 / 5")


func test_das_ende_blendet_in_200_ms_aus_und_nimmt_keinen_tipp_mehr() -> void:
	var getippt: Array[int] = []
	_karte.weiter_getippt.connect(func() -> void: getippt.append(1))
	_karte.zeigen(_schritt(), false)
	_karte.fortschreiben(350.0)

	_karte.verbergen(false)

	assert_bool(_karte.knopf_rechts().disabled).is_true()
	_karte.fortschreiben(100.0)
	assert_float(_karte.flaeche().modulate.a).is_between(0.05, 0.95)
	_karte.fortschreiben(100.0)
	assert_bool(_karte.flaeche().visible).is_false()
	_karte.zeigen(_schritt(), true)
	assert_float(_karte.flaeche().modulate.a).is_equal(1.0)
	assert_bool(_karte.knopf_rechts().disabled).is_false()


func test_bewegung_reduziert_zeigt_sofort_den_endzustand() -> void:
	_karte.zeigen(_schritt(), true)
	assert_float(_karte.flaeche().get_rect().end.y).is_equal_approx(LEISTE_OBEN - _werte.abstand_leiste, 0.01)
	_karte.verbergen(true)
	assert_bool(_karte.flaeche().visible).is_false()


func test_der_umriss_blendet_ein_und_folgt_dem_ziel_ohne_neue_bewegung() -> void:
	var u: FuehrungUmriss = auto_free(FuehrungUmriss.new())
	u.einrichten(_werte)
	add_child(u)
	u.set_process(false)
	u.einblenden(150.0)
	u.ziel_setzen(Rect2(10, 10, 50, 20))
	assert_float(u.modulate.a).is_equal(0.0)
	u.fortschreiben(75.0)
	assert_float(u.modulate.a).is_between(0.1, 0.9)
	u.fortschreiben(75.0)
	assert_float(u.modulate.a).is_equal(1.0)
	u.ziel_setzen(Rect2(10, 12, 50, 20))
	assert_float(u.modulate.a).is_equal(1.0)
	u.einblenden(0.0)
	assert_float(u.modulate.a).is_equal(1.0)


func test_textgroesse_bis_200_laesst_die_knoepfe_stehen_und_schneidet_nichts_ab() -> void:
	for faktor: int in [1000, 1300, 1600, 2000]:
		_karte.schrift_setzen(faktor)
		_karte.zeigen(_schritt(), true)
		await get_tree().process_frame
		var text: Label = _karte.find_child("Text", true, false)
		var rolle: ScrollContainer = _karte.find_child("Rolle", true, false)
		assert_int(text.get_theme_font_size(&"font_size")).is_equal(roundi(15.0 * faktor / 1000.0))
		assert_float(text.size.x).is_less_equal(rolle.size.x + 0.01)
		# Zeilenhöhen sind ganze Pixel, die Maße nicht: höchstens ein halbes Pixel je Zeile.
		assert_bool(rolle.size.y + 0.5 * text.get_line_count() >= text.size.y
				or rolle.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO).is_true()
		assert_float(_karte.flaeche().position.y).is_greater_equal(0.0)
		for k: Button in [_karte.knopf_links(), _karte.knopf_rechts()]:
			assert_float(k.get_global_rect().position.y).is_equal_approx(424.0, 0.01)
			assert_float(k.get_global_rect().position.y).is_greater(DAUMEN_OBEN)
			assert_float(k.get_global_rect().size.y).is_equal_approx(48.0, 0.01)
			var breite: float = k.get_theme_font(&"font").get_string_size(k.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
					k.get_theme_font_size(&"font_size")).x
			assert_float(breite).is_less_equal(k.size.x)
			assert_int(k.get_theme_font_size(&"font_size")).is_greater_equal(15)
		var titel: Label = _karte.find_child("Titel", true, false)
		var zaehler: Label = _karte.find_child("Zaehler", true, false)
		assert_float(titel.size.y + 0.5).is_greater_equal(titel.get_minimum_size().y)
		assert_float(titel.get_rect().end.x).is_less_equal(zaehler.get_rect().end.x - zaehler.get_minimum_size().x)
		assert_float(titel.get_rect().end.y).is_less_equal(rolle.position.y + 0.01)
