## Prüft Ereignislast und Flottengrenze von Schiffe und Reisen (Story 004: etappe_min_s,
## e_schiff_max, flotte_grenze; GDD Formulas, Tabellen AC-4 und AC-5).
extends GdUnitTestSuite

## Je Zeile: etappe_min_s, erwartetes e_schiff_max.
const E_SCHIFF: Array[Array] = [
	[1320, 197], [7700, 34], [10950, 24], [86399, 4], [86400, 3], [101700, 3],
	[129599, 3], [129600, 2], [259199, 2], [259200, 1], [1203600, 1],
]
## Je Zeile: reise_s, grund_s, erwartetes etappe_min_s.
const ETAPPE: Array[Array] = [[6500, 1200, 7700], [9750, 1200, 10950], [100500, 1200, 101700]]
## Je Zeile: ereignisse_pro_tag, anteil_schiffe_pm, e_schiff_max, erwartetes flotte_grenze.
const GRENZE_ZEILEN: Array[Array] = [
	[26000, 700, 34, 267], [26000, 700, 24, 379], [26000, 700, 3, 3033],
	[26000, 500, 34, 191], [26000, 900, 34, 344], [0, 700, 34, 0],
	[1000000, 900, 1, 450000],
]


func test_ac4_e_schiff_max_tabelle() -> void:
	for z: Array in E_SCHIFF:
		var f: Fehlerzaehler = Fehlerzaehler.new()
		assert_int(SchiffeFormeln.e_schiff_max(z[0], f)).is_equal(z[1])
		assert_int(f.wert).is_equal(0)


func test_ac4_etappe_min_s_ist_reise_plus_grund() -> void:
	for z: Array in ETAPPE:
		assert_int(SchiffeFormeln.etappe_min_s(z[0], z[1])).is_equal(z[2])


func test_ac4_e_etappe_ist_drei() -> void:
	assert_int(SchiffeFormeln.E_ETAPPE).is_equal(3)


func test_e_schiff_max_etappe_null_liefert_null_und_zaehlt_fehler() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(SchiffeFormeln.e_schiff_max(0, f)).is_equal(0)
	assert_int(f.wert).is_equal(1)


func test_ac5_flotte_grenze_tabelle() -> void:
	for z: Array in GRENZE_ZEILEN:
		var f: Fehlerzaehler = Fehlerzaehler.new()
		assert_int(SchiffeFormeln.flotte_grenze(z[0], z[1], 2, z[2], f)).is_equal(z[3])
		assert_int(f.wert).is_equal(0)


func test_ac5_ganzzahldivision_schneidet_ab_statt_zu_runden() -> void:
	# 26000 * 700 / (1000 * 2 * 34) = 267,647...: abgeschnitten 267, rund_div wäre 268.
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(SchiffeFormeln.flotte_grenze(26000, 700, 2, 34, f)).is_equal(267)
	assert_int(Festkomma.rund_div(26000 * 700, 1000 * 2 * 34, Fehlerzaehler.new())).is_equal(268)


func test_flotte_grenze_nenner_null_liefert_null_und_zaehlt_fehler() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(SchiffeFormeln.flotte_grenze(26000, 700, 0, 34, f)).is_equal(0)
	assert_int(f.wert).is_equal(1)
	assert_int(SchiffeFormeln.flotte_grenze(26000, 700, 2, 0, f)).is_equal(0)
	assert_int(f.wert).is_equal(2)


func test_flotte_grenze_ueberlauf_saettigt_zaehler_und_zaehlt_fehler() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	# Der Zähler sättigt auf GRENZE; danach teilt die Formel durch 1000 · 2 · 34.
	assert_int(SchiffeFormeln.flotte_grenze(Fehlerzaehler.GRENZE, 900, 2, 34, f)) \
			.is_equal(Fehlerzaehler.GRENZE / 68000)
	assert_int(f.wert).is_equal(1)
