## Prüft [PlattformLage] (web-plattform/001, AC-1): Felder, Neutralwerte, Begrenzung, kein Setter, neue Lage ist neues Objekt.
extends GdUnitTestSuite


func test_neutrale_lage_hat_die_werte_der_desktop_lage() -> void:
	var l: PlattformLage = PlattformLage.new()
	assert_float(l.safe_o).is_equal(0.0)
	assert_float(l.safe_u).is_equal(0.0)
	assert_float(l.safe_l).is_equal(0.0)
	assert_float(l.safe_r).is_equal(0.0)
	assert_float(l.tastatur_hoehe).is_equal(0.0)
	assert_bool(l.querformat).is_false()
	assert_bool(l.ist_ios).is_false()
	assert_bool(l.ist_app).is_false()
	assert_bool(l.reduzierte_bewegung_system).is_false()
	assert_int(l.schrift_faktor_pm).is_equal(1000)
	assert_bool(l.schrift_system_lesbar).is_false()
	assert_bool(l.ansage_ueber_host).is_false()


func test_alle_felder_kommen_aus_dem_bau() -> void:
	var l: PlattformLage = PlattformLage.new({
		&"safe_o": 47.0, &"safe_u": 34.0, &"safe_l": 3.0, &"safe_r": 4.0, &"tastatur_hoehe": 300.5,
		&"querformat": true, &"ist_ios": true, &"ist_app": true, &"reduzierte_bewegung_system": true,
		&"schrift_faktor_pm": 1500, &"schrift_system_lesbar": true, &"ansage_ueber_host": true,
	})
	assert_float(l.safe_o).is_equal(47.0)
	assert_float(l.safe_u).is_equal(34.0)
	assert_float(l.safe_l).is_equal(3.0)
	assert_float(l.safe_r).is_equal(4.0)
	assert_float(l.tastatur_hoehe).is_equal(300.5)
	assert_bool(l.querformat).is_true()
	assert_bool(l.ist_ios).is_true()
	assert_bool(l.ist_app).is_true()
	assert_bool(l.reduzierte_bewegung_system).is_true()
	assert_int(l.schrift_faktor_pm).is_equal(1500)
	assert_bool(l.schrift_system_lesbar).is_true()
	assert_bool(l.ansage_ueber_host).is_true()


func test_schriftfaktor_wird_auf_1000_bis_2000_begrenzt() -> void:
	assert_int(PlattformLage.new({&"schrift_faktor_pm": 500}).schrift_faktor_pm).is_equal(1000)
	assert_int(PlattformLage.new({&"schrift_faktor_pm": 2500}).schrift_faktor_pm).is_equal(2000)


func test_negative_tastaturhoehe_wird_null() -> void:
	assert_float(PlattformLage.new({&"tastatur_hoehe": -5.0}).tastatur_hoehe).is_equal(0.0)


func test_falscher_typ_und_unbekannter_schluessel_werden_ignoriert() -> void:
	var l: PlattformLage = PlattformLage.new({&"ist_ios": "ja", &"schrift_faktor_pm": 1200.5, &"unbekannt": 1})
	assert_bool(l.ist_ios).is_false()
	assert_int(l.schrift_faktor_pm).is_equal(1000)


func test_nan_und_inf_werden_zum_neutralen_wert() -> void:
	var l: PlattformLage = PlattformLage.new({
		&"safe_o": NAN, &"safe_u": INF, &"safe_l": -INF, &"safe_r": 5.0, &"tastatur_hoehe": INF,
	})
	assert_float(l.safe_o).is_equal(0.0)
	assert_float(l.safe_u).is_equal(0.0)
	assert_float(l.safe_l).is_equal(0.0)
	assert_float(l.safe_r).is_equal(5.0)
	assert_float(l.tastatur_hoehe).is_equal(0.0)
	assert_float(l.mit({&"safe_o": NAN}).safe_o).is_equal(0.0)


func test_es_gibt_keinen_oeffentlichen_setter() -> void:
	var l: PlattformLage = PlattformLage.new({&"safe_o": 10.0})
	for schluessel: StringName in PlattformLage.SCHLUESSEL:
		assert_bool(l.has_method("set_" + schluessel)).is_false()
		assert_bool(l.has_method("setze_" + schluessel)).is_false()
	# Unveränderlich per Konvention (kein Setter); die öffentlichen Properties sind über set() nicht beschreibbar.
	l.set("safe_o", 99.0)
	l.set("ist_ios", true)
	l.set("schrift_faktor_pm", 2000)
	assert_float(l.safe_o).is_equal(10.0)
	assert_bool(l.ist_ios).is_false()
	assert_int(l.schrift_faktor_pm).is_equal(1000)


func test_mit_liefert_ein_neues_objekt_und_laesst_das_alte_unveraendert() -> void:
	var alt: PlattformLage = PlattformLage.new({&"safe_o": 10.0, &"ist_ios": true})
	var neu: PlattformLage = alt.mit({&"tastatur_hoehe": 250.0})
	assert_bool(neu != alt).is_true()
	assert_float(alt.tastatur_hoehe).is_equal(0.0)
	assert_float(neu.tastatur_hoehe).is_equal(250.0)
	assert_float(neu.safe_o).is_equal(10.0)
	assert_bool(neu.ist_ios).is_true()


func test_gleich_vergleicht_alle_felder() -> void:
	var a: PlattformLage = PlattformLage.new({&"safe_u": 34.0})
	assert_bool(a.gleich(PlattformLage.new({&"safe_u": 34.0}))).is_true()
	assert_bool(a.gleich(PlattformLage.new({&"safe_u": 20.0}))).is_false()
	assert_bool(a.gleich(a.mit({&"ansage_ueber_host": true}))).is_false()
	assert_bool(a.gleich(null)).is_false()
