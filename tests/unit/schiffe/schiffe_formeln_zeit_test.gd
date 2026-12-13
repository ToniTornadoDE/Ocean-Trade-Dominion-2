## Prüft die Zeitformeln von Schiffe und Reisen (Story 002: reise_s, liegezeit_s, halt_s;
## GDD Formulas, Tabellen AC-1 bis AC-3).
extends GdUnitTestSuite

## Je Zeile: distanz, geschwindigkeit, zeit_faktor_pm, erwartetes reise_s.
const REISE: Array[Array] = [
	[670, 1200, 500, 100500], [65, 1800, 500, 6500], [30, 3000, 200, 720],
	[1000, 300, 1000, 1200000], [31, 800, 250, 3488], [35, 3000, 201, 844],
]
## Je Zeile: grund_s, je_teu_s, geloescht_teu, geladen_teu, erwartetes liegezeit_s.
const LIEGE: Array[Array] = [
	[1200, 6, 0, 0, 1200], [1200, 6, 1, 0, 1206], [1200, 6, 100, 80, 2280],
	[1200, 6, 120, 120, 2640], [1200, 6, 300, 300, 4800], [600, 2, 0, 0, 600],
	[3600, 20, 2000, 2000, 83600],
]
## Je Zeile: kapazitaet, fuell_plan_pm, grund_s, je_teu_s, erwartetes halt_s.
const HALT: Array[Array] = [
	[120, 500, 1200, 6, 1920], [300, 500, 1200, 6, 3000], [25, 310, 1200, 6, 1296],
	[25, 309, 1200, 6, 1290], [20, 300, 600, 2, 624], [2000, 1000, 3600, 20, 83600],
]


func test_ac1_reise_s_tabelle() -> void:
	for z: Array in REISE:
		var f: Fehlerzaehler = Fehlerzaehler.new()
		assert_int(SchiffeFormeln.reise_s(z[0], z[1], z[2], f)).is_equal(z[3])
		assert_int(f.wert).is_equal(0)


func test_ac1_halbe_rundet_von_null_weg() -> void:
	# 31 * 360 * 250 / 800 = 3487,5 -> 3488 (nicht 3487 wie bei Ganzzahldivision).
	assert_int(SchiffeFormeln.reise_s(31, 800, 250, Fehlerzaehler.new())).is_equal(3488)


func test_reise_s_geschwindigkeit_null_liefert_null_und_zaehlt_fehler() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(SchiffeFormeln.reise_s(10, 0, 500, f)).is_equal(0)
	assert_int(f.wert).is_equal(1)


func test_ac2_liegezeit_s_tabelle() -> void:
	for z: Array in LIEGE:
		assert_int(SchiffeFormeln.liegezeit_s(z[0], z[1], z[2], z[3])).is_equal(z[4])


func test_ac3_halt_s_tabelle() -> void:
	for z: Array in HALT:
		var f: Fehlerzaehler = Fehlerzaehler.new()
		assert_int(SchiffeFormeln.halt_s(z[0], z[1], z[2], z[3], f)).is_equal(z[4])
		assert_int(f.wert).is_equal(0)


func test_ac3_halbe_rundet_von_null_weg() -> void:
	# 2 * 25 * 310 / 1000 = 15,5 -> 16; 2 * 25 * 309 / 1000 = 15,45 -> 15.
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(SchiffeFormeln.halt_s(25, 310, 0, 1, f)).is_equal(16)
	assert_int(SchiffeFormeln.halt_s(25, 309, 0, 1, f)).is_equal(15)
