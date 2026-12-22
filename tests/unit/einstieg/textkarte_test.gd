## Textkarte der Führung (einstieg/013; GDD Einstieg Regel 5, AC-6; EI-UX-AC-5, -8, -14).
extends GdUnitTestSuite

const LANG: String = "Braucht dich das Netz, zeigt es hier Brennpunkte. Im Kontor: Kasse 100 000 und Spielstand."
## Bildgröße, Oberkante der Leiste und `daumen_oben` (UX-Spec, Layout Zones).
const BILDER: Array = [[Vector2(390, 844), 738.0, 555.7], [Vector2(375, 667), 595.0, 444.0], [Vector2(375, 568), 496.0, 385.3],
	[Vector2(320, 568), 496.0, 385.3]]

var _karte: Textkarte
var _werte: TextkarteWerte


func _aufbauen(bild: Vector2, leiste_oben: float, text: String, rechts: String = "Weiter ›") -> void:
	_werte = TextkarteWerte.aus_text(FileAccess.get_file_as_string(TextkarteWerte.DATEI))
	var halter: Control = auto_free(Control.new())
	halter.size = bild
	add_child(halter)
	_karte = Textkarte.new()
	_karte.einrichten(_werte)
	halter.add_child(_karte)
	_karte.size = bild
	_karte.unterkante_setzen(leiste_oben - _werte.abstand_leiste)
	var s: EinstiegTeil1.Schritt = EinstiegTeil1.Schritt.new()
	s.titel = "Leiste"
	s.zaehler = "5 / 5"
	s.text = text
	s.links = "Überspringen"
	s.rechts = rechts
	_karte.zeigen(s)
	await get_tree().process_frame


func test_ac1_lage_ueber_der_leiste_auf_allen_bildern() -> void:
	for b: Array in BILDER:
		await _aufbauen(b[0], b[1], LANG)
		var r: Rect2 = _karte.flaeche().get_global_rect()

		assert_float(r.end.y).is_equal_approx(b[1] - 8.0, 0.01)
		assert_float(r.position.x).is_equal(16.0)
		assert_float(r.size.x).is_equal(b[0].x - 32.0)
		for k: Button in [_karte.knopf_links(), _karte.knopf_rechts()]:
			assert_float(k.get_global_rect().position.y).is_equal_approx(b[1] - 72.0, 0.01)
			assert_float(k.get_global_rect().size.y).is_equal_approx(48.0, 0.01)
			assert_float(k.get_global_rect().position.y).is_greater(b[2])
		assert_float(_karte.knopf_links().get_global_rect().end.x).is_less_equal(
				_karte.knopf_rechts().get_global_rect().position.x + 0.01)


func test_ac2_inhalt_und_farben() -> void:
	await _aufbauen(Vector2(390, 844), 738.0, LANG, "Los geht’s")

	assert_str((_karte.find_child("Titel", true, false) as Label).text).is_equal("Leiste")
	assert_str((_karte.find_child("Zaehler", true, false) as Label).text).is_equal("5 / 5")
	assert_str((_karte.find_child("Text", true, false) as Label).text).is_equal(LANG)
	assert_str(_karte.knopf_links().text).is_equal("Überspringen")
	assert_str(_karte.knopf_rechts().text).is_equal("Los geht’s")
	assert_str((_karte.flaeche().get_theme_stylebox(&"panel") as StyleBoxFlat).bg_color.to_html(false)).is_equal("ece4d4")
	assert_str((_karte.find_child("Text", true, false) as Label).get_theme_color(&"font_color").to_html(false)).is_equal("0c3440")


func test_ac3_hoehe_folgt_den_zeilen_und_bei_langem_text_scrollt_er() -> void:
	await _aufbauen(Vector2(390, 844), 738.0, "Kurz.")
	assert_float(_karte.flaeche().size.y).is_equal_approx(116.0 + 19.5, 0.01)
	var knopf_y: float = _karte.knopf_rechts().global_position.y

	await _aufbauen(Vector2(390, 844), 738.0, "a\nb\nc")
	assert_float(_karte.flaeche().get_global_rect().position.y).is_equal_approx(555.5, 0.01)

	await _aufbauen(Vector2(390, 844), 738.0, "a\nb\nc\nd\ne\nf\ng\nh")
	assert_float(_karte.flaeche().size.y).is_equal_approx(116.0 + 6 * 19.5, 0.01)
	assert_float(_karte.knopf_rechts().global_position.y).is_equal(knopf_y)
	var rolle: ScrollContainer = _karte.find_child("Rolle", true, false)
	assert_bool(rolle.get_v_scroll_bar().max_value > rolle.size.y).is_true()


func test_ac3_die_laengsten_texte_passen_auf_dem_kleinsten_bild_ohne_scrollen() -> void:
	for art: StringName in TextkarteWerte.SCHRITTE:
		await _aufbauen(Vector2(320, 568), 496.0, "")
		await _aufbauen(Vector2(320, 568), 496.0, _werte.text(art, {"hafen": "Buenos Aires", "name": "W".repeat(24),
				"hafen_a": "Buenos Aires", "hafen_b": "Buenos Aires", "teu_je_punkt": 120, "kasse": "100 000 000"}))
		assert_int((_karte.find_child("Text", true, false) as Label).get_line_count()).is_less_equal(6)


func test_ac4_knoepfe_melden_und_ohne_tipp_geschieht_nichts() -> void:
	await _aufbauen(Vector2(390, 844), 738.0, LANG)
	var n: Array[String] = []
	_karte.weiter_getippt.connect(func() -> void: n.append("weiter"))
	_karte.ueberspringen_getippt.connect(func() -> void: n.append("ueberspringen"))
	assert_bool(_karte.is_processing()).is_false()
	assert_array(_karte.find_children("*", "Timer", true, false)).is_empty()
	assert_array(n).is_empty()

	_karte.knopf_rechts().pressed.emit()
	_karte.knopf_links().pressed.emit()
	assert_array(n).is_equal(["weiter", "ueberspringen"])


func test_verbergen_nimmt_die_karte_weg() -> void:
	await _aufbauen(Vector2(390, 844), 738.0, LANG)
	_karte.verbergen()
	assert_bool(_karte.flaeche().is_visible_in_tree()).is_false()
