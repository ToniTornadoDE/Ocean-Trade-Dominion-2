## Story entscheidung/002: Formeln Leiste und Daumenbereich (GDD `entscheidungs-oberflaeche.md`, Formulas
## `leiste_gesamt`, `pille_b`, `daumen_oben`; AC-1, AC-2, AC-3, AC-29). Toleranz ±0,5 dp.
extends GdUnitTestSuite

const Fx: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const TOLERANZ: float = 0.5


# --- Werte laden ----------------------------------------------------------------------------------------------------

func test_aus_text_startwerte_liefert_masse() -> void:
	# Arrange / Act
	var m: OberflaecheMasse = Fx.masse()

	# Assert
	assert_object(m).is_not_null()
	assert_float(m.leiste_h).is_equal(72.0)
	assert_int(m.rueckfahrt_ms).is_equal(150)


func test_aus_text_fehlendes_feld_liefert_null() -> void:
	# Arrange
	var d: Dictionary = Fx.STARTWERTE.duplicate()
	d.erase("leiste_h")

	# Act / Assert
	assert_object(OberflaecheMasse.aus_text(JSON.stringify(d))).is_null()


func test_aus_text_ungueltige_werte_liefern_null() -> void:
	# Arrange / Act / Assert
	assert_object(OberflaecheMasse.aus_text("")).is_null()
	assert_object(OberflaecheMasse.aus_text(Fx.text({"rand_ui": "16"}))).is_null()
	assert_object(OberflaecheMasse.aus_text(Fx.text({"luecke": 0}))).is_null()
	assert_object(OberflaecheMasse.aus_text(Fx.text({"daumen_anteil": 1.0}))).is_null()
	assert_object(OberflaecheMasse.aus_text(Fx.text({"rueckfahrt_ms": 150.5}))).is_null()
	assert_object(OberflaecheMasse.aus_text(Fx.text({"pille_h": 80}))).is_null()


# --- AC-1 leiste_gesamt ---------------------------------------------------------------------------------------------

func test_leiste_gesamt_ref_und_se_ergibt_106_und_72() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act / Assert
	assert_float(m.leiste_gesamt(Fx.REF["safe_u"])).is_equal_approx(106.0, TOLERANZ)
	assert_float(m.leiste_gesamt(Fx.SE["safe_u"])).is_equal_approx(72.0, TOLERANZ)


func test_leiste_gesamt_untergrenze_56_ref_ergibt_90_pille_44() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse({"leiste_h": 56})

	# Act / Assert
	assert_float(m.leiste_gesamt(Fx.REF["safe_u"])).is_equal_approx(90.0, TOLERANZ)
	assert_float(m.pille_h).is_equal_approx(44.0, TOLERANZ)
	assert_bool(m.pille_h <= m.leiste_h).is_true()


# --- AC-2 pille_b ---------------------------------------------------------------------------------------------------

func test_pille_b_ref_und_klein_ergibt_114_und_90_7() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act / Assert
	assert_float(m.pille_b(Fx.REF["b"])).is_equal_approx(114.0, TOLERANZ)
	assert_float(m.pille_b(Fx.KLEIN["b"])).is_equal_approx(90.7, TOLERANZ)


# --- AC-3 daumen_oben -----------------------------------------------------------------------------------------------

func test_daumen_oben_ohne_felder_ergibt_drittel_auf_drei_bildern() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act / Assert
	for fall: Array in [[Fx.REF, 555.7], [Fx.SE, 451.3], [Fx.KLEIN, 385.3]]:
		var bild: Dictionary = fall[0]
		assert_float(m.daumen_oben(bild["h"], bild["safe_o"], bild["safe_u"], 0.0, 0.0)) \
				.is_equal_approx(fall[1], TOLERANZ)


func test_daumen_oben_anteil_0_30_ref_ergibt_581_1() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse({"daumen_anteil": 0.30})

	# Act
	var oben: float = m.daumen_oben(Fx.REF["h"], Fx.REF["safe_o"], Fx.REF["safe_u"], 0.0, 0.0)

	# Assert
	assert_float(oben).is_equal_approx(581.1, TOLERANZ)


func test_daumen_oben_brennpunkt_sheet_bm_r_ergibt_506_303_204() -> void:
	# Arrange: bedien_h 244 (zeile_h 60) auf EO_REF, 304 (zeile_h 80) auf EO_SE und EO_KLEIN; liste_min 60 („Hafen
	# ansehen“, UR17).
	var m: OberflaecheMasse = Fx.masse()
	var liste_min: float = 60.0

	# Act / Assert
	for fall: Array in [[Fx.REF, 244.0, 506.0], [Fx.SE, 304.0, 303.0], [Fx.KLEIN, 304.0, 204.0]]:
		var bild: Dictionary = fall[0]
		assert_float(m.daumen_oben(bild["h"], bild["safe_o"], bild["safe_u"], fall[1], liste_min)) \
				.is_equal_approx(fall[2], TOLERANZ)


func test_daumen_h_brennpunkt_sheet_bm_r_se_und_klein_ergibt_364() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act / Assert
	for bild: Dictionary in [Fx.SE, Fx.KLEIN]:
		assert_float(m.daumen_h(bild["h"], bild["safe_o"], bild["safe_u"], 304.0, 60.0)) \
				.is_equal_approx(364.0, TOLERANZ)


# --- AC-29 Brennpunkte-Pille auf EO_KLEIN ---------------------------------------------------------------------------

func test_pillen_breiten_klein_3_brennpunkte_ungekuerzt_rest_mindestens_44() -> void:
	# Arrange: „3 Brennpunkte“ braucht im Mockup 109 dp samt 2 · 12 dp Innenrand (GDD `pille_b`, UX
	# `hauptbildschirm.md`), also 85 dp Text in der Schriftgröße von EO_REF.
	var m: OberflaecheMasse = Fx.masse()
	var text_b: float = 85.0

	# Act
	var breiten: PackedFloat64Array = m.pillen_breiten(Fx.KLEIN["b"], text_b)

	# Assert
	assert_int(breiten.size()).is_equal(3)
	assert_float(breiten[0]).is_equal_approx(text_b + 2.0 * m.pille_innenrand, TOLERANZ)
	assert_float(breiten[0]).is_equal_approx(109.0, TOLERANZ)
	assert_float(breiten[1]).is_equal_approx(81.5, TOLERANZ)
	assert_float(breiten[2]).is_equal_approx(81.5, TOLERANZ)
	assert_bool(breiten[1] >= 44.0 and breiten[2] >= 44.0).is_true()


func test_pillen_breiten_ref_3_brennpunkte_passt_drei_gleiche_pillen() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act
	var breiten: PackedFloat64Array = m.pillen_breiten(Fx.REF["b"], 85.0)

	# Assert
	for breite: float in breiten:
		assert_float(breite).is_equal_approx(114.0, TOLERANZ)


func test_pillen_breiten_sehr_langer_text_kuerzt_statt_ueberzulaufen() -> void:
	# Arrange: 320 dp, verfügbar 320 − 2·16 − 2·8 = 272; Brennpunkte höchstens 272 − 2·44 = 184
	var m: OberflaecheMasse = Fx.masse()

	# Act
	var breiten: PackedFloat64Array = m.pillen_breiten(Fx.KLEIN["b"], 250.0)

	# Assert
	assert_float(breiten[0]).is_equal_approx(184.0, TOLERANZ)
	assert_float(breiten[1]).is_equal_approx(44.0, TOLERANZ)
	assert_float(breiten[2]).is_equal_approx(44.0, TOLERANZ)
	assert_bool(m.brennpunkte_text_gekuerzt(Fx.KLEIN["b"], 250.0)).is_true()
	assert_bool(m.brennpunkte_text_gekuerzt(Fx.KLEIN["b"], 85.0)).is_false()
