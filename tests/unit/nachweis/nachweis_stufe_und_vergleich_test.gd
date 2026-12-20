## Nachweis Story 011: Formeln `stufe` und `vergleich` und Wahl des Messpunkts für `sp`
## (GDD nachweis.md AC-13 bis AC-18, AC-73 Teil `sp`). Nur Werte im Speicher, kein Kern, keine Datei.
extends GdUnitTestSuite

const KLEIN_PM: int = 20
const MITTEL_PM: int = 80
const GROSS_PM: int = 200
const BK_MIN: int = 800_000
const FENSTER_MAX_S: int = 172_800
const MESSPUNKTE_S: Array[int] = [3_600, 14_400, 43_200, 86_400, 172_800]

var _fehler: FehlerPort


func before_test() -> void:
	_fehler = FehlerPort.new()


func _stufe(ergebnis: int, basis: int) -> int:
	return NachweisStufe.stufe_idx(ergebnis, basis, KLEIN_PM, MITTEL_PM, GROSS_PM)


# AC-1 (GDD AC-13, AC-14)
func test_stufe_tabelle_bei_basis_1575000() -> void:
	var faelle: Array[Array] = [
		[630_000, 3], [100_000, 1], [31_499, 0], [31_500, 1], [125_999, 1], [126_000, 2],
		[314_999, 2], [315_000, 3], [-126_000, -2], [-125_999, -1], [0, 0],
	]
	for f: Array in faelle:
		assert_int(_stufe(f[0], 1_575_000)).is_equal(f[1])


func test_stufe_rest_unter_der_kleinen_schwelle() -> void:
	assert_int(_stufe(25_000, 1_500_000)).is_equal(0)


# AC-2 (GDD AC-15)
func test_stufe_ohne_ueberlauf_bei_grosser_basis() -> void:
	var gross: int = 9_000_000_000_000_000
	var zwei61: int = 1 << 61
	assert_int(_stufe(zwei61, gross)).is_equal(3)
	assert_int(_stufe(-zwei61, gross)).is_equal(-3)
	assert_int(NachweisStufe.betrag(zwei61)).is_equal(gross)
	assert_int(NachweisStufe.betrag(-zwei61)).is_equal(gross)


func test_stufe_basis_wird_in_den_bereich_geklemmt() -> void:
	assert_int(NachweisStufe.stufe_idx(5, 0, KLEIN_PM, MITTEL_PM, GROSS_PM)).is_equal(3)
	assert_int(NachweisStufe.stufe_idx(1, 1 << 62, KLEIN_PM, MITTEL_PM, GROSS_PM)).is_equal(0)


# AC-3 (GDD AC-16)
func test_vergleich_und_abstand() -> void:
	var faelle: Array[Array] = [
		[2, 3, 1, 1], [3, 3, 0, 0], [3, 1, -1, -2], [1, -1, 2, -2], [-1, -3, 1, -2],
		[0, 2, 1, 2], [-2, 0, -1, 2], [0, 0, 0, 0],
	]
	for f: Array in faelle:
		assert_int(NachweisVergleich.vergleich(f[0], f[1], true)).is_equal(f[2])
		assert_int(NachweisVergleich.abstand(f[0], f[1])).is_equal(f[3])


func test_vergleich_ohne_prognose_ist_9() -> void:
	assert_int(NachweisVergleich.vergleich(0, 2, false)).is_equal(NachweisVergleich.OHNE_PROGNOSE)
	assert_int(NachweisVergleich.OHNE_PROGNOSE).is_equal(9)


# AC-4 (GDD AC-17, AC-73)
func test_messpunkt_wahl_aus_fuenf_messpunkten() -> void:
	var mp: Array[int] = MESSPUNKTE_S
	assert_array(mp).is_equal([3_600, 14_400, 43_200, 86_400, 172_800])
	assert_int(mp[NachweisVergleich.messpunkt_index(28_800, 5, mp)]).is_equal(14_400)
	assert_int(mp[NachweisVergleich.messpunkt_index(1_800, 5, mp)]).is_equal(3_600)
	assert_int(mp[NachweisVergleich.messpunkt_index(86_399, 5, mp)]).is_equal(43_200)
	assert_int(mp[NachweisVergleich.messpunkt_index(172_800, 5, mp)]).is_equal(172_800)
	assert_int(mp[NachweisVergleich.messpunkt_index(21_600, 5, mp)]).is_equal(14_400)


func test_messpunkt_nicht_erreicht_ist_ohne_prognose() -> void:
	var mp: Array[int] = MESSPUNKTE_S
	# Benötigt ist Messpunkt 2 (14 400); die Ablage hat nur einen.
	assert_int(NachweisVergleich.messpunkt_index(28_800, 1, mp)).is_equal(-1)
	assert_int(NachweisVergleich.messpunkt_index(28_800, 0, mp)).is_equal(-1)
	assert_int(NachweisVergleich.messpunkt_index(1_800, 0, mp)).is_equal(-1)
	assert_int(NachweisVergleich.messpunkt_index(1_800, 1, mp)).is_equal(0)
	# Mehr erreichte als Plätze wird begrenzt.
	assert_int(NachweisVergleich.messpunkt_index(172_800, 9, mp)).is_equal(4)


func test_messpunkt_laenge_null_und_leeres_array() -> void:
	var mp: Array[int] = MESSPUNKTE_S
	var leer: Array[int] = []
	# Länge 0 liegt vor dem ersten Messpunkt: benötigt ist der erste.
	assert_int(NachweisVergleich.messpunkt_index(0, 5, mp)).is_equal(0)
	assert_int(NachweisVergleich.messpunkt_index(0, 0, mp)).is_equal(-1)
	assert_int(NachweisVergleich.messpunkt_index(28_800, 5, leer)).is_equal(-1)
	assert_int(NachweisVergleich.messpunkt_index(0, 0, leer)).is_equal(-1)


func test_sp_aus_delta_und_basis_ohne_gespeicherte_stufe() -> void:
	var sp: int = NachweisVergleich.sp(100_000, 1_575_000, 14_400, BK_MIN, KLEIN_PM, MITTEL_PM, GROSS_PM, _fehler)
	assert_int(sp).is_equal(1)
	# Schwelle mittel auf 60: 100 000 000 >= 94 500 000 (GDD AC-45).
	var sp60: int = NachweisVergleich.sp(100_000, 1_575_000, 14_400, BK_MIN, KLEIN_PM, 60, GROSS_PM, _fehler)
	assert_int(sp60).is_equal(2)
	assert_int(_fehler.wert()).is_equal(0)


func test_sp_basis_boden_greift_bei_kleinen_erloesen() -> void:
	# basis_boden = 133 333; delta 5 000 → 5 000 000 >= 2 666 660, aber < 10 666 640.
	assert_int(NachweisVergleich.sp(5_000, 0, 14_400, BK_MIN, KLEIN_PM, MITTEL_PM, GROSS_PM, _fehler)).is_equal(1)
