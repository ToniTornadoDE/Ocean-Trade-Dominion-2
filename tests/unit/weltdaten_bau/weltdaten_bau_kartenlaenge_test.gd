## Prüft Kartenlänge, Startwert und Werkzeug-Konstanten des Bauwerkzeugs
## (Weltdaten Story 014, TR-weltdaten-008, GDD AC-01 und AC-04).
extends GdUnitTestSuite

const A: Vector2i = Vector2i(192, 102)
const K: Vector2i = Vector2i(160, 120)
const B: Vector2i = Vector2i(175, 160)


func _bogen(a: Vector2i, k: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var bogen: Array[Vector2i] = [a, k, b]
	return bogen


func _konstanten() -> WerkzeugKonstanten:
	return WerkzeugKonstanten.laden()


func _im_band(laenge: int, distanz: int, konst: WerkzeugKonstanten) -> bool:
	var unten: int = (1000 - konst.toleranz_pm) * konst.sm_je_dp * laenge
	var oben: int = (1000 + konst.toleranz_pm) * konst.sm_je_dp * laenge
	return unten <= 100000 * distanz and 100000 * distanz <= oben


# Konstanten
func test_konstanten_aus_json() -> void:
	var konst: WerkzeugKonstanten = _konstanten()
	assert_int(konst.segmente).is_equal(64)
	assert_int(konst.toleranz_pm).is_equal(150)
	assert_int(konst.sm_je_dp).is_equal(1)


# AC 1
func test_kartenlaenge_beispielbogen() -> void:
	var konst: WerkzeugKonstanten = _konstanten()
	var boegen: Array = [_bogen(A, K, B)]
	assert_int(Geometrie.kartenlaenge(boegen, konst.segmente)).is_equal(6710)


# AC 1
func test_kartenlaenge_gerader_bogen_ist_sehne() -> void:
	var konst: WerkzeugKonstanten = _konstanten()
	var boegen: Array = [_bogen(A, A, B)]
	assert_int(Geometrie.kartenlaenge(boegen, konst.segmente)).is_equal(6044)


# AC 2
func test_pfad_aus_zwei_boegen_ist_summe() -> void:
	# Zwei gerade Bögen je 5 dp lang: Summe 10 dp = 1000.
	var p0: Vector2i = Vector2i(0, 0)
	var p1: Vector2i = Vector2i(3, 4)
	var p2: Vector2i = Vector2i(6, 8)
	var boegen: Array = [_bogen(p0, p0, p1), _bogen(p1, p1, p2)]
	assert_int(Geometrie.kartenlaenge(boegen, 64)).is_equal(1000)


# AC 2: gerundet wird nach der Summe, nicht je Bogen
func test_pfad_rundet_nach_der_summe() -> void:
	# Je Bogen sqrt(2) dp = 141,42 -> einzeln gerundet 141 + 141 = 282; Summe 282,84 -> 283.
	var p0: Vector2i = Vector2i(0, 0)
	var p1: Vector2i = Vector2i(1, 1)
	var p2: Vector2i = Vector2i(2, 2)
	var boegen: Array = [_bogen(p0, p0, p1), _bogen(p1, p1, p2)]
	assert_int(Geometrie.kartenlaenge(boegen, 64)).is_equal(283)
	assert_int(Geometrie.kartenlaenge([_bogen(p0, p0, p1)], 64)).is_equal(141)


# AC 2: Rundung ist floor(x + 0,5), Halbe aufwärts
func test_rundung_halbe_aufwaerts() -> void:
	assert_int(Geometrie.runden(2.5)).is_equal(3)
	assert_int(Geometrie.runden(2.4999)).is_equal(2)
	assert_int(Geometrie.runden(0.5)).is_equal(1)


# AC 3
func test_distanz_start_beispiele_im_band() -> void:
	var konst: WerkzeugKonstanten = _konstanten()
	var d1: int = Geometrie.distanz_start(6710, konst.sm_je_dp)
	var d2: int = Geometrie.distanz_start(11650, konst.sm_je_dp)
	assert_int(d1).is_equal(67)
	assert_int(d2).is_equal(117)
	assert_bool(_im_band(6710, d1, konst)).is_true()
	assert_bool(_im_band(11650, d2, konst)).is_true()


# AC 3: Halbe aufwärts bei rund_div
func test_distanz_start_halbe_aufwaerts() -> void:
	assert_int(Geometrie.distanz_start(11650, 1)).is_equal(117)
	assert_int(Geometrie.distanz_start(11649, 1)).is_equal(116)


# Schutz: segmente unter 1 ergibt 0 statt NaN
func test_segmente_null_ergibt_null() -> void:
	var boegen: Array = [_bogen(A, K, B)]
	assert_int(Geometrie.kartenlaenge(boegen, 0)).is_equal(0)
