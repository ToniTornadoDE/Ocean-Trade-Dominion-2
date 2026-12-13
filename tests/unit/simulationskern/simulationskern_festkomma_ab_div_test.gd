## Prüft `Festkomma.ab_div` (abrundende Division; GDD Engpass `kais_noetig`, Schiffe `e_schiff_max`).
extends GdUnitTestSuite


func test_ab_div_rundet_immer_ab_auch_bei_negativen_werten() -> void:
	# Arrange
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var faelle: Array[Array] = [
		[7, 2, 3], [6, 2, 3], [0, 5, 0], [1, 86400, 0], [86400, 86400, 1],
		[-7, 2, -4], [-6, 2, -3], [7, -2, -4], [-7, -2, 3], [-1, 5, -1],
	]

	# Act / Assert
	for f: Array in faelle:
		assert_int(Festkomma.ab_div(f[0], f[1], e)).is_equal(f[2])
	assert_int(e.wert).is_equal(0)


func test_ab_div_durch_null_ist_null_und_zaehlt() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Festkomma.ab_div(5, 0, e)).is_equal(0)
	assert_int(e.wert).is_equal(1)
