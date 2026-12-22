## Karte Story 023: Auswertung der Leistungsmessungen (KN AC-33, Schiffe AC-62, OQ-1) in [KarteLeistungMessung].
extends GdUnitTestSuite


func _intervalle(n: int, ms: float, langsam: int) -> Array[float]:
	var aus: Array[float] = []
	for i: int in n:
		aus.append(40.0 if i < langsam else ms)
	return aus


func _lauf(bilder: int, langsam: int, calls: int, welle: bool) -> Dictionary:
	var c: Array[int] = []
	for i: int in 5:
		c.append(calls)
	return KarteLeistungMessung.ac62_lauf(1, welle, false, _intervalle(bilder, 16.6, langsam), c)


func test_ac62_grenzwerte_3564_bilder_36_langsame_36_verlust_ein_draw_call() -> void:
	var ohne: Array[Dictionary] = [_lauf(3600, 0, 10, false)]
	var ok: Dictionary = KarteLeistungMessung.ac62_urteil([_lauf(3564, 36, 11, true)], ohne)
	assert_str(str(ok["urteil"])).is_equal("BESTANDEN")
	assert_str(str(KarteLeistungMessung.ac62_urteil([_lauf(3563, 0, 10, true)], ohne)["urteil"])).is_equal("NICHT BESTANDEN")
	assert_str(str(KarteLeistungMessung.ac62_urteil([_lauf(3600, 37, 10, true)], ohne)["urteil"])).is_equal("NICHT BESTANDEN")
	assert_str(str(KarteLeistungMessung.ac62_urteil([_lauf(3600, 0, 12, true)], ohne)["urteil"])).is_equal("NICHT BESTANDEN")
	var verlust: Dictionary = KarteLeistungMessung.ac62_urteil([_lauf(3570, 0, 10, true)], [_lauf(3607, 0, 10, false)])
	assert_bool(verlust["verlust_ok"]).is_false()
	assert_str(str(KarteLeistungMessung.ac62_urteil([], ohne)["urteil"])).is_equal("KEINE WERTE")


func test_ac62_kurzer_vorlauf_skaliert_die_bild_schwellen() -> void:
	var u: Dictionary = KarteLeistungMessung.ac62_urteil([_lauf(594, 6, 10, true)], [_lauf(600, 0, 10, false)], 10)
	assert_int(int(u["bilder_min"])).is_equal(594)
	assert_int(int(u["langsam_max"])).is_equal(6)
	assert_str(str(u["urteil"])).is_equal("BESTANDEN")


func test_ac33_ruhe_10_plus_minus_1_ohne_hoechstens_1_ziehen_mindestens_55() -> void:
	assert_str(str(KarteLeistungMessung.ac33_urteil(10.9, 1.0, 55.0)["urteil"])).is_equal("BESTANDEN")
	assert_bool(KarteLeistungMessung.ac33_urteil(11.2, 0.0, 60.0)["ruhe_mit_ok"]).is_false()
	assert_bool(KarteLeistungMessung.ac33_urteil(10.0, 1.1, 60.0)["ruhe_ohne_ok"]).is_false()
	assert_bool(KarteLeistungMessung.ac33_urteil(10.0, 0.0, 54.9)["ziehen_ok"]).is_false()


func test_oq1_median_und_maximum_gegen_16_ms() -> void:
	var o: Dictionary = KarteLeistungMessung.oq1([3000.0, 17000.0, 5000.0])
	assert_float(float(o["median_us"])).is_equal(5000.0)
	assert_float(float(o["max_us"])).is_equal(17000.0)
	assert_bool(o["unter_16_ms"]).is_false()
	assert_float(KarteLeistungMessung.fps(600, 60000.0)).is_equal(10.0)
	assert_int(KarteLeistungMessung.langsame([33.0, 32.9, 50.0])).is_equal(2)
