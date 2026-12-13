## Prüft Hafenabstand und Referenzraum des Bauwerkzeugs
## (Weltdaten Story 019, TR-weltdaten-008, GDD AC-08 und AC-31).
extends GdUnitTestSuite


func _sehne_min() -> int:
	return WerkzeugKonstanten.laden().sehne_min


## Zwei Häfen auf einer Waagerechten im Abstand `abstand` dp.
func _paar(abstand: int) -> Dictionary:
	return {1: Vector2i(100, 100), 2: Vector2i(100 + abstand, 100)}


func _gerade(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	return GeometrieK.gerade(a, b)


# Konstante
func test_sehne_min_kommt_aus_werkzeug_json() -> void:
	assert_int(_sehne_min()).is_equal(40)
	assert_bool(WerkzeugKonstanten.laden().gueltig()).is_true()


# AC 1
func test_abstand_39_faellt_durch_und_nennt_paar() -> void:
	var erg: LagePruefung.LageErgebnis = LagePruefung.hafenabstand_pruefen(_paar(39), _sehne_min())
	assert_int(erg.verstoesse.size()).is_equal(1)
	var v: LagePruefung.LageVerstoss = erg.verstoesse[0] as LagePruefung.LageVerstoss
	assert_str(v.art).is_equal(LagePruefung.ART_ABSTAND)
	assert_array(v.haefen).is_equal([1, 2])
	assert_int(v.abstand_quadrat).is_equal(39 * 39)
	assert_int(v.sehne_min).is_equal(40)
	assert_str(v.text()).contains("1-2")


# AC 1
func test_abstand_40_besteht() -> void:
	assert_bool(LagePruefung.hafenabstand_pruefen(_paar(40), _sehne_min()).bestanden()).is_true()


# AC 1: diagonal, ganzzahlig im Quadrat: 28² + 28² = 1568 < 1600, 29² + 28² = 1625 >= 1600
func test_abstand_diagonal_exakt_im_quadrat() -> void:
	var knapp: Dictionary = {1: Vector2i(0, 0), 2: Vector2i(28, 28)}
	var genug: Dictionary = {1: Vector2i(0, 0), 2: Vector2i(29, 28)}
	assert_bool(LagePruefung.hafenabstand_pruefen(knapp, 40).bestanden()).is_false()
	assert_bool(LagePruefung.hafenabstand_pruefen(genug, 40).bestanden()).is_true()


# AC 1: alle Paare, aufsteigend, jedes Paar einmal
func test_alle_zu_nahen_paare_werden_gemeldet() -> void:
	var h: Dictionary = {3: Vector2i(10, 0), 1: Vector2i(0, 0), 2: Vector2i(20, 0), 4: Vector2i(300, 0)}
	var erg: LagePruefung.LageErgebnis = LagePruefung.hafenabstand_pruefen(h, 40)
	assert_int(erg.verstoesse.size()).is_equal(3)
	assert_array((erg.verstoesse[0] as LagePruefung.LageVerstoss).haefen).is_equal([1, 2])
	assert_array((erg.verstoesse[1] as LagePruefung.LageVerstoss).haefen).is_equal([1, 3])
	assert_array((erg.verstoesse[2] as LagePruefung.LageVerstoss).haefen).is_equal([2, 3])


func test_fixtures_k_und_d_bestehen_abstand() -> void:
	assert_bool(LagePruefung.hafenabstand_pruefen(GeometrieK.haefen(), 40).bestanden()).is_true()
	assert_bool(LagePruefung.hafenabstand_pruefen(GeometrieD.haefen(), 40).bestanden()).is_true()


# AC 2
func test_hafen_x_390_besteht_x_391_faellt_und_nennt_punkt() -> void:
	assert_bool(LagePruefung.referenzraum_pruefen({1: Vector2i(390, 100)}, {}).bestanden()).is_true()
	var erg: LagePruefung.LageErgebnis = LagePruefung.referenzraum_pruefen({1: Vector2i(391, 100)}, {})
	assert_int(erg.verstoesse.size()).is_equal(1)
	var v: LagePruefung.LageVerstoss = erg.verstoesse[0] as LagePruefung.LageVerstoss
	assert_str(v.art).is_equal(LagePruefung.ART_HAFEN)
	assert_array(v.haefen).is_equal([1])
	assert_that(v.punkt).is_equal(Vector2i(391, 100))
	assert_str(v.text()).contains("391")


# AC 2
func test_hafen_y_844_besteht_y_845_faellt() -> void:
	assert_bool(LagePruefung.referenzraum_pruefen({1: Vector2i(100, 844)}, {}).bestanden()).is_true()
	var erg: LagePruefung.LageErgebnis = LagePruefung.referenzraum_pruefen({1: Vector2i(100, 845)}, {})
	assert_int(erg.verstoesse.size()).is_equal(1)
	assert_that((erg.verstoesse[0] as LagePruefung.LageVerstoss).punkt).is_equal(Vector2i(100, 845))


# AC 2: Untergrenze 0
func test_hafen_null_besteht_minus_eins_faellt() -> void:
	assert_bool(LagePruefung.referenzraum_pruefen({1: Vector2i(0, 0)}, {}).bestanden()).is_true()
	assert_bool(LagePruefung.referenzraum_pruefen({1: Vector2i(-1, 0)}, {}).bestanden()).is_false()
	assert_bool(LagePruefung.referenzraum_pruefen({1: Vector2i(0, -1)}, {}).bestanden()).is_false()


# AC 3
func test_verbindungspunkt_ausserhalb_faellt_und_nennt_paar_und_punkt() -> void:
	var a: Vector2i = Vector2i(100, 100)
	var b: Vector2i = Vector2i(300, 100)
	var bogen_ok: Dictionary = {Vector2i(1, 2): [_gerade(a, Vector2i(390, 844)), _gerade(Vector2i(390, 844), b)]}
	assert_bool(LagePruefung.referenzraum_pruefen({}, bogen_ok).bestanden()).is_true()
	var aussen: Vector2i = Vector2i(391, 500)
	var bogen_zu: Dictionary = {Vector2i(1, 2): [_gerade(a, aussen), _gerade(aussen, b)]}
	var erg: LagePruefung.LageErgebnis = LagePruefung.referenzraum_pruefen({}, bogen_zu)
	assert_int(erg.verstoesse.size()).is_equal(1)
	var v: LagePruefung.LageVerstoss = erg.verstoesse[0] as LagePruefung.LageVerstoss
	assert_str(v.art).is_equal(LagePruefung.ART_VERBINDUNG)
	assert_array(v.haefen).is_equal([1, 2])
	assert_that(v.punkt).is_equal(aussen)
	assert_str(v.text()).contains("391")


# AC 3
func test_kontrollpunkt_darf_ausserhalb_des_bildes_liegen() -> void:
	var a: Vector2i = Vector2i(100, 100)
	var b: Vector2i = Vector2i(300, 100)
	for k: Vector2i in [Vector2i(-250, -200), Vector2i(650, 1100), Vector2i(500, 900)]:
		var bogen: Array[Vector2i] = [a, k, b]
		assert_bool(LagePruefung.referenzraum_pruefen({}, {Vector2i(1, 2): [bogen]}).bestanden()).is_true()


# AC 3: jenseits des K-Bereichs bricht ab (GDD Formeln, Variable K)
func test_kontrollpunkt_jenseits_des_bereichs_faellt() -> void:
	var a: Vector2i = Vector2i(100, 100)
	var b: Vector2i = Vector2i(300, 100)
	for k: Vector2i in [Vector2i(-251, 0), Vector2i(651, 0), Vector2i(0, -201), Vector2i(0, 1101)]:
		var bogen: Array[Vector2i] = [a, k, b]
		var erg: LagePruefung.LageErgebnis = LagePruefung.referenzraum_pruefen({}, {Vector2i(1, 2): [bogen]})
		assert_int(erg.verstoesse.size()).is_equal(1)
		var v: LagePruefung.LageVerstoss = erg.verstoesse[0] as LagePruefung.LageVerstoss
		assert_str(v.art).is_equal(LagePruefung.ART_KONTROLLPUNKT)
		assert_that(v.punkt).is_equal(k)


func test_fixtures_k_und_d_liegen_im_referenzraum() -> void:
	assert_bool(LagePruefung.referenzraum_pruefen(GeometrieK.haefen(), {}).bestanden()).is_true()
	assert_bool(LagePruefung.referenzraum_pruefen(GeometrieD.haefen(), {}).bestanden()).is_true()
