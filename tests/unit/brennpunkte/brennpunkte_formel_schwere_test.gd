## Prüft die Schwere-Formeln `schwere_frachtberg`, `schwere_takt` (Teile) und `schwere_leer`
## (Brennpunkte Story 005; GDD AC-4; TR-brennpunkte-003). Reine Funktionen über Ganzzahlen.
extends GdUnitTestSuite

const TAKT: int = 21600
const LAGE_PM: int = 250
const N: int = 6
const KEINE: int = BrennpunkteFormeln.KEINE_ABFAHRT


func _f() -> Fehlerzaehler:
	return Fehlerzaehler.new()


func test_schwere_frachtberg_tabelle() -> void:
	var fehler: Fehlerzaehler = _f()
	assert_int(BrennpunkteFormeln.schwere_frachtberg(360, 180, fehler)).is_equal(2000)
	assert_int(BrennpunkteFormeln.schwere_frachtberg(180, 180, fehler)).is_equal(1000)
	assert_int(BrennpunkteFormeln.schwere_frachtberg(181, 180, fehler)).is_equal(1006)
	assert_int(fehler.wert).is_equal(0)


func test_schwere_leer_tabelle() -> void:
	var fehler: Fehlerzaehler = _f()
	assert_int(BrennpunkteFormeln.schwere_leer(208, 250, fehler)).is_equal(1168)
	assert_int(BrennpunkteFormeln.schwere_leer(0, 250, fehler)).is_equal(2000)
	assert_int(BrennpunkteFormeln.schwere_leer(249, 250, fehler)).is_equal(1004)
	assert_int(fehler.wert).is_equal(0)


func test_teil_mittel_beispiel_und_bedingung() -> void:
	var fehler: Fehlerzaehler = _f()
	assert_int(BrennpunkteFormeln.teil_mittel(172800, 6, N, TAKT, LAGE_PM, fehler)).is_equal(1067)
	assert_int(BrennpunkteFormeln.teil_mittel(162000, 6, N, TAKT, LAGE_PM, fehler)).is_equal(0)
	assert_int(BrennpunkteFormeln.teil_mittel(162001, 6, N, TAKT, LAGE_PM, fehler)).is_equal(1000)


func test_teil_mittel_nur_bei_vollem_fenster() -> void:
	assert_int(BrennpunkteFormeln.teil_mittel(500000, 5, N, TAKT, LAGE_PM, _f())).is_equal(0)


func test_teil_frueh_bedingung() -> void:
	var fehler: Fehlerzaehler = _f()
	var a: Array[int] = [27000]
	var b: Array[int] = [30000, 27001, 40000]
	assert_int(BrennpunkteFormeln.teil_frueh(a, TAKT, LAGE_PM, fehler)).is_equal(0)
	assert_int(BrennpunkteFormeln.teil_frueh(b, TAKT, LAGE_PM, fehler)).is_equal(1000)
	var leer: Array[int] = []
	assert_int(BrennpunkteFormeln.teil_frueh(leer, TAKT, LAGE_PM, fehler)).is_equal(0)
	assert_int(fehler.wert).is_equal(0)


func test_teil_still_tabelle() -> void:
	var fehler: Fehlerzaehler = _f()
	assert_int(BrennpunkteFormeln.teil_still(60000, 0, TAKT, fehler)).is_equal(1389)
	assert_int(BrennpunkteFormeln.teil_still(43200, 0, TAKT, fehler)).is_equal(0)
	assert_int(BrennpunkteFormeln.teil_still(43201, 0, TAKT, fehler)).is_equal(1000)


func test_teil_still_ohne_letzte_abfahrt_ist_null() -> void:
	assert_int(BrennpunkteFormeln.teil_still(999999, KEINE, TAKT, _f())).is_equal(0)


## Grenze t_jetzt 2^33 - 1: 8589934591 * 1000 / 43200 = 198842...; kein Überlauf, fester Referenzwert.
func test_teil_still_grenze_2_hoch_33_ohne_ueberlauf() -> void:
	var fehler: Fehlerzaehler = _f()
	var erwartet: int = (8589934591 * 1000 + 21600) / 43200
	assert_int(BrennpunkteFormeln.teil_still(8589934591, 0, TAKT, fehler)).is_equal(erwartet)
	assert_int(erwartet).is_equal(198841078)
	assert_int(fehler.wert).is_equal(0)


func test_schwere_takt_ist_maximum_ueber_richtungen_und_teile() -> void:
	var teile: Array[int] = [1067, 0, 0, 0, 1389, 0]
	assert_int(BrennpunkteFormeln.schwere_takt(teile)).is_equal(1389)
	var leer: Array[int] = []
	assert_int(BrennpunkteFormeln.schwere_takt(leer)).is_equal(0)
