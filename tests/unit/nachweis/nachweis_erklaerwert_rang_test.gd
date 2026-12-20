## Nachweis Story 013: Formel `erklaerwert_rang` (GDD nachweis.md AC-19 bis AC-26). Nur Werte im Speicher.
extends GdUnitTestSuite

const GEW_WZ: int = 1000
const GEW_WT: int = 500
const MIN_PM: int = 200
const GRUND: int = 2_000

var _fehler: FehlerPort


func before_test() -> void:
	_fehler = FehlerPort.new()


func _m(erl: int, teu: int) -> int:
	return NachweisErklaerwert.mittlerer_erloes_je_teu(erl, 0, teu, 0, GRUND, _fehler)


func _c(m: int, bk: int, d_teu: int, d_ws: int, d_w: int, gew_wz: int = GEW_WZ) -> Array[int]:
	return NachweisErklaerwert.beitraege(m, bk, d_teu, d_ws, d_w, gew_wz, GEW_WT, _fehler)


# AC-1 (GDD AC-19, AC-20)
func test_beispiel_aus_der_formel() -> void:
	var m: int = _m(3_780_000, 720)
	assert_int(m).is_equal(5_250)
	var bk: int = NachweisErklaerwert.mittlere_betriebskosten([3] as Array[int], [800_000] as Array[int], _fehler)
	assert_int(bk).is_equal(800_000)
	var c: Array[int] = _c(m, bk, 120, 0, 4)
	assert_array(c).is_equal([630_000, 0, -10_500])
	assert_int(NachweisErklaerwert.ursache(c, 630_000, 3, MIN_PM)).is_equal(1)


func test_wartezeit_mit_gewicht() -> void:
	var c: Array[int] = _c(5_250, 800_000, 120, 7_200, 4)
	assert_array(c).is_equal([630_000, -66_667, -10_500])
	assert_int(NachweisErklaerwert.ursache(c, 630_000, 3, MIN_PM)).is_equal(1)


func test_wartezeit_als_ursache() -> void:
	var c: Array[int] = _c(5_000, 800_000, 2, -14_400, 0)
	assert_int(c[1]).is_equal(133_333)
	assert_int(NachweisErklaerwert.ursache(c, 200_000, 3, MIN_PM)).is_equal(2)


# AC-2 (GDD AC-21, AC-22)
func test_gewicht_null_und_wartende_fracht() -> void:
	var c: Array[int] = _c(5_250, 800_000, 120, 7_200, 4, 0)
	assert_int(c[1]).is_equal(0)
	var m: int = NachweisErklaerwert.mittlerer_erloes_je_teu(1_000_000, 50_000, 200, 0, GRUND, _fehler)
	assert_int(m).is_equal(5_250)
	var c2: Array[int] = _c(m, 0, 19, 0, -40)
	assert_array(c2).is_equal([99_750, 0, 105_000])
	assert_int(NachweisErklaerwert.ursache(c2, 300_000, 3, MIN_PM)).is_equal(3)


# AC-3 (GDD AC-23, AC-24)
func test_mindestanteil_und_gleichstand() -> void:
	var c: Array[int] = _c(5_000, 0, 4, 0, 0)
	assert_int(c[0]).is_equal(20_000)
	assert_int(NachweisErklaerwert.ursache(c, 100_000, 2, MIN_PM)).is_equal(1)
	assert_int(NachweisErklaerwert.ursache(c, 100_000, 2, 201)).is_equal(0)
	var g: Array[int] = _c(5_000, 0, 10, 0, -20)
	assert_array(g).is_equal([50_000, 0, 50_000])
	assert_int(NachweisErklaerwert.ursache(g, 100_000, 2, MIN_PM)).is_equal(1)


# AC-4 (GDD AC-25, AC-26)
func test_keine_ursache_und_ebene_null() -> void:
	var neg: Array[int] = [-50_000, 0, -10]
	assert_int(NachweisErklaerwert.ursache(neg, 100_000, 2, MIN_PM)).is_equal(0)
	var pos: Array[int] = [90_000, 0, 0]
	assert_int(NachweisErklaerwert.ursache(pos, 100_000, 0, MIN_PM)).is_equal(0)
	assert_int(NachweisErklaerwert.ursache(pos, 0, 0, MIN_PM)).is_equal(0)


func test_negatives_ergebnis_nimmt_negative_beitraege() -> void:
	var c: Array[int] = [-50_000, 80_000, -60_000]
	assert_int(NachweisErklaerwert.ursache(c, -100_000, -2, MIN_PM)).is_equal(3)


func test_nenner_null_ohne_division_durch_null() -> void:
	assert_int(NachweisErklaerwert.mittlerer_erloes_je_teu(0, 0, 0, 0, GRUND, _fehler)).is_equal(GRUND)
	var bk: int = NachweisErklaerwert.mittlere_betriebskosten([0, 0] as Array[int], [800_000, 900_000] as Array[int], _fehler)
	assert_int(bk).is_equal(0)
	assert_array(_c(GRUND, bk, 0, 7_200, 0)).is_equal([0, 0, 0])
	assert_int(_fehler.wert()).is_equal(0)


func test_mittlere_betriebskosten_gewichtet() -> void:
	var bk: int = NachweisErklaerwert.mittlere_betriebskosten([2, 1] as Array[int], [800_000, 1_100_000] as Array[int], _fehler)
	assert_int(bk).is_equal(900_000)


func test_ohne_ueberlauf_bei_grossem_ergebnis() -> void:
	var c: Array[int] = [500_000_000_000, 0, 0]
	assert_int(NachweisErklaerwert.ursache(c, 1 << 61, 3, 500)).is_equal(0)
