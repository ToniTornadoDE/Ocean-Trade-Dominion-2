## Prognose Story 005: Formel `stufe` (GDD prognose.md, AC-20 bis AC-23 Formelteil). Schwellen 20 / 80 / 200 sind
## Grenzwert-Literale der GDD (Ausnahme der Test-Standards); kein Fließkomma, keine Division im Vergleich.
extends GdUnitTestSuite

const KLEIN: int = 20
const MITTEL: int = 80
const GROSS: int = 200
const DECKEL: int = 9_000_000_000_000_000


func _stufe(delta: int, basis_m: int, gross_pm: int = GROSS) -> int:
	return PrognoseStufe.stufe_idx(delta, basis_m, KLEIN, MITTEL, gross_pm)


# AC-1 (GDD AC-20)
func test_stufe_folge_der_gdd_liefert_minus3_minus2_plus2_plus3_plus3() -> void:
	var delta: Array[int] = [-33_333, -33_333, 100_000, 500_000, 1_200_000]
	var basis: Array[int] = [97_167, 388_667, 1_166_000, 2_332_000, 4_664_000]
	var erwartet: Array[int] = [-3, -2, 2, 3, 3]
	for i: int in delta.size():
		assert_int(_stufe(delta[i], basis[i])).override_failure_message("Messpunkt %d" % i).is_equal(erwartet[i])


# AC-2 (GDD AC-21)
func test_stufe_grenzen_bei_basis_100000_positiv() -> void:
	var d: Array[int] = [1_999, 2_000, 7_999, 8_000, 19_999, 20_000]
	var erwartet: Array[int] = [0, 1, 1, 2, 2, 3]
	for i: int in d.size():
		assert_int(_stufe(d[i], 100_000)).override_failure_message("d=%d" % d[i]).is_equal(erwartet[i])


func test_stufe_grenzen_bei_basis_100000_negativ() -> void:
	var d: Array[int] = [1_999, 2_000, 7_999, 8_000, 19_999, 20_000]
	var erwartet: Array[int] = [0, -1, -1, -2, -2, -3]
	for i: int in d.size():
		assert_int(_stufe(-d[i], 100_000)).override_failure_message("d=-%d" % d[i]).is_equal(erwartet[i])


func test_stufe_delta_null_ergibt_null() -> void:
	assert_int(_stufe(0, 100_000)).is_equal(0)


# AC-3 (GDD AC-22)
func test_stufe_grenzen_bei_krummer_basis_vergleichen_ohne_gerundete_schwelle() -> void:
	var d: Array[int] = [1_943, 1_944, 7_773, 7_774, 19_433, 19_434]
	var erwartet: Array[int] = [0, 1, 1, 2, 2, 3]
	for i: int in d.size():
		assert_int(_stufe(d[i], 97_167)).override_failure_message("d=%d" % d[i]).is_equal(erwartet[i])
		assert_int(_stufe(-d[i], 97_167)).override_failure_message("d=-%d" % d[i]).is_equal(-erwartet[i])


# AC-4 (GDD AC-23, Formelteil)
func test_stufe_deckel_gegen_deckel_mit_gross_400_ergibt_plus3() -> void:
	assert_int(_stufe(DECKEL, DECKEL, 400)).is_equal(3)
	assert_int(_stufe(-DECKEL, DECKEL, 400)).is_equal(-3)


func test_stufe_deckel_gegen_deckel_gilt_fuer_jedes_zulaessige_gross() -> void:
	for gross: int in range(120, 401):
		assert_int(_stufe(DECKEL, DECKEL, gross)).override_failure_message("gross=%d" % gross).is_equal(3)


func test_stufe_delta_ueber_dem_deckel_wird_auf_den_deckel_begrenzt() -> void:
	assert_int(_stufe(DECKEL * 100, DECKEL, 400)).is_equal(3)
	assert_int(_stufe(-9_223_372_036_854_775_807, DECKEL, 400)).is_equal(-3)
	assert_int(_stufe(-9_223_372_036_854_775_807 - 1, DECKEL, 400)).is_equal(-3)


func test_stufe_knapp_unter_gross_400_bleibt_bei_2() -> void:
	# d·1000 liegt mit 400·basis − 10^10 unter der großen Schwelle (400·basis) und über der mittleren.
	assert_int(_stufe(399 * 1_000_000, 1_000_000_000, 400)).is_equal(2)
	assert_int(_stufe(400 * 1_000_000, 1_000_000_000, 400)).is_equal(3)


func test_stufe_ist_rein_gleiche_eingabe_gleiche_antwort() -> void:
	var a: int = _stufe(500_000, 2_332_000)
	var b: int = _stufe(500_000, 2_332_000)
	assert_int(a).is_equal(b)


# Zusatz ohne AC: basis_m außerhalb von 1 bis Deckel wird begrenzt (kein Überlauf, keine Schwelle 0).
func test_stufe_basis_ausserhalb_des_bereichs_wird_begrenzt() -> void:
	# Eine Basis unter 1 zählt als 1 (keine Schwelle 0).
	assert_int(_stufe(1, 0)).is_equal(_stufe(1, 1))
	assert_int(_stufe(1, -5)).is_equal(_stufe(1, 1))
	# Eine Basis über dem Deckel zählt als Deckel: dieselbe Antwort wie bei basis_m = DECKEL.
	assert_int(_stufe(DECKEL, DECKEL * 100, 400)).is_equal(_stufe(DECKEL, DECKEL, 400))
