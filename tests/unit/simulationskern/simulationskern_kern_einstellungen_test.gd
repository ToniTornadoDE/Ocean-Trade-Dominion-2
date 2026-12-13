## Prüft KernEinstellungen (Story 007, ADR-0001 Entscheidung 1 und Key Interfaces,
## ADR-0008 §6 und §7): Bauschalter, Gültigkeit und Einfrieren.
extends GdUnitTestSuite


func _bauen(testbau: bool, messbau: bool) -> KernEinstellungen:
	var e: KernEinstellungen = KernEinstellungen.new()
	e.testbau = testbau
	e.messbau = messbau
	return e


func test_beide_schalter_gesetzt_ist_ungueltig() -> void:
	var e: KernEinstellungen = _bauen(true, true)

	assert_bool(e.ist_gueltig()).is_false()


func test_beide_schalter_gesetzt_nach_einfrieren_bleibt_ungueltig() -> void:
	var e: KernEinstellungen = _bauen(true, true)

	e.einfrieren()

	assert_bool(e.ist_gueltig()).is_false()
	assert_bool(e.testbau).is_true()
	assert_bool(e.messbau).is_true()


func test_einzelne_schalter_und_keiner_sind_gueltig_und_unveraendert() -> void:
	var faelle: Array[Array] = [[true, false], [false, true], [false, false]]
	for fall: Array in faelle:
		var e: KernEinstellungen = _bauen(fall[0], fall[1])

		e.einfrieren()

		assert_bool(e.ist_gueltig()).is_true()
		assert_bool(e.testbau).is_equal(fall[0])
		assert_bool(e.messbau).is_equal(fall[1])


func test_standardwerte_sind_beide_aus() -> void:
	var e: KernEinstellungen = KernEinstellungen.new()

	assert_bool(e.testbau).is_false()
	assert_bool(e.messbau).is_false()
	assert_bool(e.ist_eingefroren()).is_false()


func test_vor_dem_einfrieren_sind_werte_aenderbar() -> void:
	var e: KernEinstellungen = _bauen(false, false)

	e.messbau = true

	assert_bool(e.messbau).is_true()


func test_aenderung_nach_einfrieren_ist_wirkungslos() -> void:
	var e: KernEinstellungen = _bauen(false, true)
	e.einfrieren()

	e.testbau = true
	e.messbau = false

	assert_bool(e.ist_eingefroren()).is_true()
	assert_bool(e.testbau).is_false()
	assert_bool(e.messbau).is_true()
	assert_bool(e.ist_gueltig()).is_true()


func test_einfrieren_zweimal_aendert_nichts() -> void:
	var e: KernEinstellungen = _bauen(true, false)

	e.einfrieren()
	e.einfrieren()

	assert_bool(e.testbau).is_true()
	assert_bool(e.ist_eingefroren()).is_true()


func test_kern_mit_beiden_schaltern_startet_nicht() -> void:
	var kern: Kern = Kern.new(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null, _bauen(true, true))

	assert_bool(kern.starten()).is_false()
	assert_str(kern.startfehler()).is_not_empty()
	assert_int(kern.module_in_ordnung().size()).is_equal(0)


func test_kern_gibt_einzelne_schalter_unveraendert_weiter_und_friert_ein() -> void:
	var faelle: Array[Array] = [[true, false], [false, true], [false, false]]
	for fall: Array in faelle:
		var e: KernEinstellungen = _bauen(fall[0], fall[1])

		var kern: Kern = Kern.new(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null, e)
		e.testbau = not fall[0]

		assert_str(kern.startfehler()).is_empty()
		assert_object(kern.einstellungen()).is_same(e)
		assert_bool(kern.einstellungen().testbau).is_equal(fall[0])
		assert_bool(kern.einstellungen().messbau).is_equal(fall[1])
		assert_bool(kern.einstellungen().ist_eingefroren()).is_true()


func test_quelltext_nennt_keine_verbotenen_engine_bezuege() -> void:
	var text: String = FileAccess.get_file_as_string("res://src/kern/kern_einstellungen.gd")
	var regex: RegEx = RegEx.create_from_string("\\b(OS|Engine|Time|JavaScriptBridge|Node)\\b")

	assert_str(text).is_not_empty()
	assert_object(regex.search(text)).is_null()
