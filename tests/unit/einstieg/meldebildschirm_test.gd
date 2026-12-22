## Texte und Maße des Meldebildschirms (einstieg/011; UX-Spec `einstieg.md`, Tabelle „Meldung und Uhr-Rückfrage je Grund“,
## Layout Zones, EI-UX-AC-23).
extends GdUnitTestSuite

const LADEN: String = "res://assets/data/darstellung/ladebildschirm.json"
const L4_KNOEPFE: Array[StringName] = [&"export", &"neu_laden", &"neue_welt"]
const L7_KNOEPFE: Array[StringName] = [&"export", &"neu_laden"]
const EO_REF: Vector2 = Vector2(390, 844)
const EO_KLEIN: Vector2 = Vector2(320, 568)
const SE_BROWSER: Vector2 = Vector2(375, 568)
const SAFE_O: float = 47.0
const SAFE_U: float = 34.0

var _schirm: Meldebildschirm


func _roh() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(MeldebildschirmWerte.DATEI))


func _aufbauen(bild: Vector2, safe_o: float, safe_u: float, code: StringName, knoepfe: Array[StringName],
		werte: MeldebildschirmWerte = null) -> void:
	var halter: Control = auto_free(Control.new())
	halter.size = bild
	add_child(halter)
	_schirm = Meldebildschirm.new()
	_schirm.einrichten(werte if werte != null else MeldebildschirmWerte.aus_text(JSON.stringify(_roh())),
			LadebildschirmWerte.aus_text(FileAccess.get_file_as_string(LADEN)))
	halter.add_child(_schirm)
	_schirm.size = bild
	_schirm.safe_area_setzen(safe_o, safe_u)
	_schirm.zeigen(code, knoepfe, false)
	await get_tree().process_frame


func _bereich(k: StringName) -> Vector2:
	var r: Rect2 = _schirm.knopf(k).get_global_rect()
	return Vector2(r.position.y, r.end.y)


func test_datei_ist_gueltig_und_fehlende_felder_ergeben_null() -> void:
	assert_object(MeldebildschirmWerte.aus_text(JSON.stringify(_roh()))).is_not_null()
	for feld: String in _roh():
		var d: Dictionary = _roh()
		d.erase(feld)
		assert_object(MeldebildschirmWerte.aus_text(JSON.stringify(d))).is_null()
	var ohne_satz: Dictionary = _roh()
	ohne_satz["meldungen"]["L5"]["satz"] = " "
	assert_object(MeldebildschirmWerte.aus_text(JSON.stringify(ohne_satz))).is_null()


func test_lage_auf_ref_nach_ux_tabelle() -> void:
	# L5: zwei Satzzeilen, also Mindesthöhe. L4 darf drei Zeilen haben, dann steigt die Oberkante.
	await _aufbauen(EO_REF, SAFE_O, SAFE_U, &"L5", L4_KNOEPFE)

	assert_float(_schirm.sheet().global_position.y).is_equal(570.0)
	assert_vector(_bereich(&"export")).is_equal(Vector2(698, 746))
	assert_vector(_bereich(&"neu_laden")).is_equal(Vector2(746, 794))
	assert_float(_schirm.knopf(&"neue_welt").size.x).is_equal(175.0)
	assert_float(_schirm.knopf(&"neue_welt").global_position.x).is_less(_schirm.knopf(&"neu_laden").global_position.x)


func test_dritte_satzzeile_schiebt_nur_die_oberkante() -> void:
	await _aufbauen(EO_REF, SAFE_O, SAFE_U, &"L4", L4_KNOEPFE)

	assert_float(_schirm.sheet().global_position.y).is_equal(563.0)
	assert_vector(_bereich(&"export")).is_equal(Vector2(698, 746))
	assert_vector(_bereich(&"neu_laden")).is_equal(Vector2(746, 794))


func test_lage_auf_klein_nach_ux_tabelle() -> void:
	await _aufbauen(EO_KLEIN, 0.0, 0.0, &"L4", L4_KNOEPFE)

	assert_float(_schirm.sheet().global_position.y).is_between(320.0, 328.0)
	assert_vector(_bereich(&"export")).is_equal(Vector2(456, 504))
	assert_vector(_bereich(&"neu_laden")).is_equal(Vector2(504, 552))


func test_l7_neu_laden_hat_die_volle_breite_und_neue_welt_fehlt() -> void:
	await _aufbauen(EO_REF, SAFE_O, SAFE_U, &"L7", L7_KNOEPFE)

	assert_object(_schirm.knopf(&"neue_welt")).is_null()
	assert_float(_schirm.knopf(&"neu_laden").size.x).is_equal(358.0)


func test_langer_satz_scrollt_und_die_knoepfe_bleiben_stehen() -> void:
	var d: Dictionary = _roh()
	d["meldungen"]["L4"]["satz"] = "Ein sehr langer Satz für eine andere Sprache. ".repeat(20)
	await _aufbauen(SE_BROWSER, SAFE_O, SAFE_U, &"L4", L4_KNOEPFE, MeldebildschirmWerte.aus_text(JSON.stringify(d)))

	var rolle: ScrollContainer = _schirm.find_child("Rolle", true, false)
	assert_float((rolle.get_child(0) as Control).custom_minimum_size.y).is_greater(rolle.size.y)
	assert_float(rolle.get_global_rect().end.y).is_less_equal(_bereich(&"export").x)
	assert_float(_bereich(&"neu_laden").y).is_equal(SE_BROWSER.y - SAFE_U - 16.0)
	assert_float(_schirm.sheet().global_position.y).is_greater_equal(SAFE_O)


func test_jeder_knopf_meldet_seinen_namen() -> void:
	await _aufbauen(EO_REF, 0.0, 0.0, &"L4", L4_KNOEPFE)
	var gemeldet: Array[StringName] = []
	_schirm.knopf_getippt.connect(func(k: StringName) -> void: gemeldet.append(k))

	for k: StringName in L4_KNOEPFE:
		_schirm.knopf(k).pressed.emit()

	assert_array(gemeldet).is_equal(L4_KNOEPFE)


func test_grund_mit_schriftzug_steht_hinter_dem_sheet_und_faengt_tipps() -> void:
	await _aufbauen(EO_REF, 0.0, 0.0, &"L4", L4_KNOEPFE)

	assert_int(_schirm.mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)
	assert_object(_schirm.find_child("Schriftzug", true, false)).is_not_null()


func test_l8_datumszeile_und_umrissknoepfe_nach_ux_tabelle() -> void:
	await _aufbauen(EO_REF, SAFE_O, SAFE_U, &"L8", [&"nein", &"ja"])
	_schirm.datum_setzen("10. Dezember 2026, 14:32")

	assert_float((_schirm.find_child("Datum", true, false) as Control).get_global_rect().position.y
			- _schirm.sheet().global_position.y).is_equal(68.0)
	assert_vector(_bereich(&"ja")).is_equal(Vector2(746, 794))
	assert_float(_schirm.knopf(&"nein").global_position.x).is_less(_schirm.knopf(&"ja").global_position.x)
	assert_float((_schirm.knopf(&"ja").get_theme_stylebox(&"normal") as StyleBoxFlat).bg_color.a).is_equal(0.0)


func test_datum_text_schreibt_monat_aus_und_minuten_zweistellig() -> void:
	var w: MeldebildschirmWerte = MeldebildschirmWerte.aus_text(JSON.stringify(_roh()))

	assert_str(w.datum_text(int(Time.get_unix_time_from_datetime_string("2026-03-01T04:05:59")))).is_equal(
			"1. März 2026, 04:05")


func test_l12_zeigt_neu_laden_in_voller_breite() -> void:
	for bild: Vector2 in [EO_REF, SE_BROWSER, EO_KLEIN]:
		await _aufbauen(bild, SAFE_O, SAFE_U, &"L12", [&"neu_laden"])
		assert_float(_schirm.knopf(&"neu_laden").size.x).is_equal(bild.x - 32.0)
		assert_vector(_bereich(&"neu_laden")).is_equal(Vector2(bild.y - SAFE_U - 64.0, bild.y - SAFE_U - 16.0))
