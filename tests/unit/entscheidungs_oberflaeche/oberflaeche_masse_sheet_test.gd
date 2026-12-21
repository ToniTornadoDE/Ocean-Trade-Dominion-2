## Story entscheidung/003: Formeln Sheet-Lage, Abrechnungsbogen und Zuziehen (GDD `entscheidungs-oberflaeche.md`,
## Formulas `bedien_h`, `sheet_oben`, `bogen_oben`, `zieh_zu`; Edge Case Kopf; AC-4, AC-5, AC-6, AC-7). Toleranz ±0,5 dp.
## Die Meldung an `FAKE_KARTE` gehört Story 004; hier wird der gemeldete Wert gerechnet.
extends GdUnitTestSuite

const Fx: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const TOLERANZ: float = 0.5
## Lesezeilen des Brennpunkt-Sheets von `BM_R`: 26 dp Lesezeilen und Beleg 24 (GDD `sheet_oben`, Example; Kopf 94).
const BM_R_LESEZEILEN: Array[float] = [26.0, 24.0]
## „Hafen ansehen“ (UR17).
const HAFEN_ANSEHEN_H: float = 60.0


## Kennzahlen des Brennpunkt-Sheets von `BM_R` auf [param bild] mit [param zeile_h] (3 Felder, Knopfzeile, ein
## Listeneintrag „Hafen ansehen“).
func _bm_r(m: OberflaecheMasse, bild: Dictionary, zeile_h: float) -> Dictionary:
	var bedien: float = m.bedien_h(3, zeile_h, true)
	var d_h: float = m.daumen_h(bild["h"], bild["safe_o"], bild["safe_u"], bedien, HAFEN_ANSEHEN_H)
	var d_oben: float = m.daumen_oben(bild["h"], bild["safe_o"], bild["safe_u"], bedien, HAFEN_ANSEHEN_H)
	var kopf: float = m.kopf_h(PackedFloat64Array(BM_R_LESEZEILEN))
	var unten: float = m.unten_h(3.0 * zeile_h, HAFEN_ANSEHEN_H, true, d_h)
	var oben: float = m.sheet_oben(bild["h"], bild["safe_u"], m.inhalt_h(kopf, unten), Fx.kf_oben(bild), d_oben)
	return {"bedien_h": bedien, "daumen_oben": d_oben, "kopf_h": kopf, "sheet_oben": oben}


## `daumen_oben` einer Oberfläche ohne Felder auf [param bild] (Drittel, KO13).
func _drittel_oben(m: OberflaecheMasse, bild: Dictionary) -> float:
	return m.daumen_oben(bild["h"], bild["safe_o"], bild["safe_u"], 0.0, 0.0)


# --- AC-4 bedien_h --------------------------------------------------------------------------------------------------

func test_bedien_h_bm_r_ref_ergibt_244_erstes_feld_bei_566() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act
	var bedien: float = m.bedien_h(3, 60.0, true)

	# Assert
	assert_float(bedien).is_equal_approx(244.0, TOLERANZ)
	assert_float(m.bedien_oben(Fx.REF["h"], Fx.REF["safe_u"], bedien)).is_equal_approx(566.0, TOLERANZ)


func test_knopf_halb_b_ref_ergibt_175_je_knopf() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act / Assert
	assert_float(m.knopf_halb_b(Fx.REF["b"])).is_equal_approx(175.0, TOLERANZ)


func test_bedien_h_ohne_knopfzeile_traegt_0_unten_h_traegt_rand_unten() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act / Assert: `knopf_b` ist 0 ohne Knopfzeile, `knopf_zone` in `unten_h` ist dann `rand_unten`.
	assert_float(m.bedien_h(0, 48.0, false)).is_equal(0.0)
	assert_float(m.bedien_h(1, 48.0, false)).is_equal_approx(48.0, TOLERANZ)
	assert_float(m.unten_h(0.0, 48.0, false, 300.0)).is_equal_approx(64.0, TOLERANZ)
	assert_float(m.unten_h(0.0, 48.0, true, 300.0)).is_equal_approx(112.0, TOLERANZ)


# --- AC-5 sheet_oben ------------------------------------------------------------------------------------------------

func test_sheet_oben_ref_inhalt_314_und_100_ergibt_496_und_570() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()
	var d_oben: float = _drittel_oben(m, Fx.REF)
	var kf: float = Fx.kf_oben(Fx.REF)

	# Act / Assert
	assert_float(m.sheet_oben(Fx.REF["h"], Fx.REF["safe_u"], 314.0, kf, d_oben)).is_equal_approx(496.0, TOLERANZ)
	assert_float(m.sheet_oben(Fx.REF["h"], Fx.REF["safe_u"], 100.0, kf, d_oben)).is_equal_approx(570.0, TOLERANZ)


func test_sheet_oben_bm_r_ref_kopf_94_ergibt_400_kopf_endet_bei_506() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act
	var r: Dictionary = _bm_r(m, Fx.REF, 60.0)

	# Assert
	assert_float(r["kopf_h"]).is_equal_approx(94.0, TOLERANZ)
	assert_float(r["sheet_oben"]).is_equal_approx(400.0, TOLERANZ)
	assert_float(r["sheet_oben"] + m.griff_h + r["kopf_h"]).is_equal_approx(r["daumen_oben"], TOLERANZ)
	assert_float(r["daumen_oben"]).is_equal_approx(506.0, TOLERANZ)


func test_sheet_oben_kontor_9_eintraege_ergibt_463_7_unten_h_254_3() -> void:
	# Arrange: Kontor, keine Felder, keine Knopfzeile, 9 Einträge zu 48 dp, Kopf 80.
	var m: OberflaecheMasse = Fx.masse()
	var bedien: float = m.bedien_h(0, 48.0, false)
	var d_h: float = m.daumen_h(Fx.REF["h"], Fx.REF["safe_o"], Fx.REF["safe_u"], bedien, 0.0)
	var d_oben: float = m.daumen_oben(Fx.REF["h"], Fx.REF["safe_o"], Fx.REF["safe_u"], bedien, 0.0)
	var kopf: float = m.kopf_h(PackedFloat64Array([36.0]))

	# Act
	var unten: float = m.unten_h(0.0, 9.0 * 48.0, false, d_h)
	var oben: float = m.sheet_oben(Fx.REF["h"], Fx.REF["safe_u"], m.inhalt_h(kopf, unten), Fx.kf_oben(Fx.REF), d_oben)

	# Assert
	assert_float(0.0 + 9.0 * 48.0 + m.knopf_zone(false)).is_equal_approx(448.0, TOLERANZ)
	assert_float(unten).is_equal_approx(254.3, TOLERANZ)
	assert_float(oben).is_equal_approx(463.7, TOLERANZ)
	assert_float(oben + m.griff_h + kopf).is_equal_approx(555.7, TOLERANZ)


func test_sheet_oben_ref_inhalt_600_ergibt_271_mit_band_291() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()
	var d_oben: float = _drittel_oben(m, Fx.REF)

	# Act
	var ohne_band: float = m.sheet_oben(Fx.REF["h"], Fx.REF["safe_u"], 600.0, Fx.kf_oben(Fx.REF), d_oben)
	var mit_band: float = m.sheet_oben(Fx.REF["h"], Fx.REF["safe_u"], 600.0, Fx.kf_oben(Fx.REF, true), d_oben)

	# Assert
	assert_float(ohne_band).is_equal_approx(271.0, TOLERANZ)
	assert_float(mit_band).is_equal_approx(291.0, TOLERANZ)


func test_sheet_oben_bm_r_klein_ergibt_124_lesezeilen_scrollen_in_24() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act
	var r: Dictionary = _bm_r(m, Fx.KLEIN, 80.0)
	var sicht: float = m.lesezeilen_sicht(r["sheet_oben"], r["daumen_oben"])

	# Assert
	assert_float(r["sheet_oben"]).is_equal_approx(124.0, TOLERANZ)
	assert_float(r["daumen_oben"]).is_equal_approx(204.0, TOLERANZ)
	assert_float(sicht).is_equal_approx(24.0, TOLERANZ)
	assert_bool(r["kopf_h"] - m.titel_h > sicht).is_true()


func test_sheet_oben_bm_r_klein_felder_und_hafen_ansehen_haengen_nicht_vom_kopf_ab() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()
	var r: Dictionary = _bm_r(m, Fx.KLEIN, 80.0)
	var feld_oben: float = m.bedien_oben(Fx.KLEIN["h"], Fx.KLEIN["safe_u"], r["bedien_h"])

	# Act: ein doppelt so hoher Kopf ändert nur, was in den 24 dp scrollt.
	var kopf_hoch: float = m.kopf_h(PackedFloat64Array([26.0, 24.0, 26.0, 24.0]))
	var unten: float = m.unten_h(240.0, HAFEN_ANSEHEN_H, true, 364.0)
	var oben_hoch: float = m.sheet_oben(Fx.KLEIN["h"], Fx.KLEIN["safe_u"], m.inhalt_h(kopf_hoch, unten),
			Fx.kf_oben(Fx.KLEIN), r["daumen_oben"])

	# Assert
	assert_float(feld_oben).is_equal_approx(264.0, TOLERANZ)
	assert_float(feld_oben - r["daumen_oben"]).is_equal_approx(HAFEN_ANSEHEN_H, TOLERANZ)
	assert_float(oben_hoch).is_equal_approx(r["sheet_oben"], TOLERANZ)
	assert_float(m.lesezeilen_sicht(oben_hoch, r["daumen_oben"])).is_equal_approx(24.0, TOLERANZ)


func test_sheet_oben_bm_r_se_ergibt_223() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act
	var r: Dictionary = _bm_r(m, Fx.SE, 80.0)

	# Assert
	assert_float(r["sheet_oben"]).is_equal_approx(223.0, TOLERANZ)
	assert_float(m.lesezeilen_sicht(r["sheet_oben"], r["daumen_oben"])).is_equal_approx(24.0, TOLERANZ)


func test_sheet_oben_untere_grenze_ueber_oberer_ergibt_untere() -> void:
	# Arrange: `sheet_min` 300 auf EO_KLEIN ergibt obere Grenze 268, untere min(344, 385,3 − 80) = 305,3 > 268.
	var m: OberflaecheMasse = Fx.masse({"karte_rest": 300, "sheet_min": 300})
	var d_oben: float = _drittel_oben(m, Fx.KLEIN)

	# Act
	var oben: float = m.sheet_oben(Fx.KLEIN["h"], Fx.KLEIN["safe_u"], 100.0, Fx.kf_oben(Fx.KLEIN), d_oben)

	# Assert
	assert_float(oben).is_equal_approx(305.3, TOLERANZ)


# --- AC-6 bogen_oben ------------------------------------------------------------------------------------------------

func test_bogen_oben_ref_ergibt_231_mit_band_251() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act / Assert
	assert_float(m.bogen_oben(Fx.kf_oben(Fx.REF))).is_equal_approx(231.0, TOLERANZ)
	assert_float(m.bogen_oben(Fx.kf_oben(Fx.REF, true))).is_equal_approx(251.0, TOLERANZ)


# --- AC-7 zieh_zu ---------------------------------------------------------------------------------------------------

func test_zieht_zu_sheet_ab_496_zug_94_faehrt_zurueck_95_schliesst() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act / Assert
	assert_bool(m.zieht_zu(94.0, Fx.REF["h"], Fx.REF["safe_u"], 496.0)).is_false()
	assert_int(m.rueckfahrt_ms).is_equal(150)
	assert_bool(m.zieht_zu(95.0, Fx.REF["h"], Fx.REF["safe_u"], 496.0)).is_true()


func test_zieht_zu_sheet_ab_271_schliesst_erst_ab_96() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act / Assert
	assert_bool(m.zieht_zu(95.0, Fx.REF["h"], Fx.REF["safe_u"], 271.0)).is_false()
	assert_bool(m.zieht_zu(96.0, Fx.REF["h"], Fx.REF["safe_u"], 271.0)).is_true()


func test_zieht_zu_hafenwahl_ab_570_schliesst_ab_72() -> void:
	# Arrange
	var m: OberflaecheMasse = Fx.masse()

	# Act / Assert
	assert_bool(m.zieht_zu(71.0, Fx.REF["h"], Fx.REF["safe_u"], 570.0)).is_false()
	assert_bool(m.zieht_zu(72.0, Fx.REF["h"], Fx.REF["safe_u"], 570.0)).is_true()
