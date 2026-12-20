## Host-Aufbau und Kaufart von `schiff_kaufen` (Investitionen Story 005): [HostSysteme] reicht die Weltdaten an die Hülle
## weiter, und `KAUFART_SCHIFF` stimmt mit der Wirtschaft überein. Integrationstest, weil er Dateien liest und fremde
## Klassen benennt.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")


func _host_huelle() -> Investitionen:
	var befund: LadeBefund = RegeldatenLader.new().laden(Szenario.buendel_text(Szenario.PFAD_IN_WELT), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	for s: Fachsystem in HostSysteme.bauen(befund, KernEinstellungen.new()):
		if s is Investitionen:
			return s as Investitionen
	return null


func test_host_huelle_kennt_die_weltdaten_und_den_schiffspreis() -> void:
	var huelle: Investitionen = _host_huelle()
	assert_object(huelle).is_not_null()
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	g.verdrahten(huelle)
	for kopie: Investitionen in [huelle, huelle.kopieren() as Investitionen]:
		g.protokoll.leeren()
		g.verdrahten(kopie)
		var e: PruefErgebnis = kopie.kommando_pruefen(Szenario.kommando(Szenario.T_W, 1, &"schiff_kaufen",
				InvestitionenKauf.schiff_nutzdaten(1, Szenario.KLASSE_K)))
		assert_str(String(e.grund)).is_not_equal("klasse_unbekannt")
		assert_bool(e.angenommen).is_true()
		assert_array(g.protokoll.argumente_von(&"kauf_pruefen")).is_equal([1, 7_200_000])


func test_kaufart_schiff_gleicht_der_wirtschaft() -> void:
	assert_int(InvestitionenKauf.KAUFART_SCHIFF).is_equal(Wirtschaft.KAUF_ART_SCHIFF)
