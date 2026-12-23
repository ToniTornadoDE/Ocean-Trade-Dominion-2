## EO Story 020 (GDD Regel 25, AC-48): Skalierung der Darstellungswerte und Umbruch zu breiter Knopfreihen.
extends GdUnitTestSuite


func test_skaliert_verdoppelt_nur_die_genannten_felder_und_laesst_die_vorlage() -> void:
	var werte := ErgebniskarteWerte.new()
	werte.groesse_satz = 15
	werte.rand = 16
	werte.schrift = Color.RED
	var neu: ErgebniskarteWerte = EoSchrift.skaliert(werte, EoSchrift.FELDER_KARTE, 2000)
	assert_int(neu.groesse_satz).is_equal(30)
	assert_int(neu.rand).is_equal(16)
	assert_object(neu.schrift).is_equal(Color.RED)
	assert_int(werte.groesse_satz).is_equal(15)


func test_skaliert_gibt_bei_100_prozent_die_vorlage_zurueck() -> void:
	var werte := ErgebniskarteWerte.new()
	assert_object(EoSchrift.skaliert(werte, EoSchrift.FELDER_KARTE, 1000)).is_same(werte)
	assert_object(EoSchrift.thema(1000)).is_null()


func test_reihe_mit_platz_steht_in_gleich_breiten_spalten() -> void:
	var r: EoUmbruchReihe = await _reihe(320.0, [50.0, 60.0, 70.0])
	assert_int(r.zeilen()).is_equal(1)
	assert_array(_breiten(r)).is_equal([100.0, 100.0, 100.0])


func test_reihe_gibt_einem_zu_langen_kind_mehr_breite() -> void:
	var r: EoUmbruchReihe = await _reihe(320.0, [140.0, 60.0, 70.0])
	assert_int(r.zeilen()).is_equal(1)
	assert_array(_breiten(r)).is_equal([140.0, 80.0, 80.0])


func test_zu_schmale_reihe_bricht_um_und_waechst() -> void:
	var r: EoUmbruchReihe = await _reihe(320.0, [150.0, 60.0, 120.0])
	assert_int(r.zeilen()).is_equal(2)
	assert_array(_breiten(r)).is_equal([155.0, 155.0, 155.0])
	assert_float(r.get_combined_minimum_size().y).is_equal(90.0)
	assert_object((r.get_child(2) as Control).position).is_equal(Vector2(0.0, 50.0))


func _reihe(breite: float, mindest: Array[float]) -> EoUmbruchReihe:
	var r: EoUmbruchReihe = auto_free(EoUmbruchReihe.new())
	r.luecke = 10.0
	for m: float in mindest:
		var c := Control.new()
		c.custom_minimum_size = Vector2(m, 40.0)
		r.add_child(c)
	add_child(r)
	r.size = Vector2(breite, 40.0)
	await get_tree().process_frame
	await get_tree().process_frame
	return r


func _breiten(r: EoUmbruchReihe) -> Array:
	return r.get_children().map(func(c: Control) -> float: return c.size.x)
