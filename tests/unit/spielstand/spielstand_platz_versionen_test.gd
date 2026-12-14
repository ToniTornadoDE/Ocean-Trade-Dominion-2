## Story simulationskern/055 Teil C: Versionen der Platz-Abschnitte für die Produktions-Brücke.
extends GdUnitTestSuite


func test_kern_log_und_fenster_tragen_die_build_version() -> void:
	var module: Array[Fachsystem] = []
	assert_int(PlatzVersionen.fuer(KernAbschnitt.SCHLUESSEL, module)).is_equal(KernAbschnitt.VERSION)
	assert_int(PlatzVersionen.fuer(Kern.LOG_SCHLUESSEL, module)).is_equal(Kern.LOG_VERSION)
	assert_int(PlatzVersionen.fuer(Kern.FENSTER_SCHLUESSEL, module)).is_equal(Kern.FENSTER_VERSION)


func test_platz_bauen_setzt_die_version_je_schluessel() -> void:
	var module: Array[Fachsystem] = []
	var platz: Dictionary = PlatzVersionen.platz_bauen(
			{"kern": [1], "log": [], "fenster": {"auftraege": []}, "einstieg": [2]}, module, {&"einstieg": 4})
	assert_int((platz["kern"] as PlatzFormat.Abschnitt).version).is_equal(KernAbschnitt.VERSION)
	assert_int((platz["log"] as PlatzFormat.Abschnitt).version).is_equal(Kern.LOG_VERSION)
	assert_int((platz["fenster"] as PlatzFormat.Abschnitt).version).is_equal(Kern.FENSTER_VERSION)
	assert_int((platz["einstieg"] as PlatzFormat.Abschnitt).version).is_equal(4)
