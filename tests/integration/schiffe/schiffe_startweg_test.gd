## Prüft die Anmeldung des Ereignisplans von Schiffe am echten Kern (Schiffe Story 015, AC-B1):
## Nach `Startweg.vor_start` und der Gründung steht das `ankunft` eines Schiffs in Überführung in der Warteschlange.
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const T_ANKUNFT: int = 1794300000
const SCHIFF: int = 1000
const PHASEN: Dictionary = {&"ankunft": 40}


func _gruenden(mit_startweg: bool) -> Array[Ereignis]:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.pruefen(500, 1200, 6, 500, 10, 600)
	assert_bool(p.ok()).is_true()
	var haus: SchiffeSystem = SchiffeSystem.new(KernEinstellungen.new(), p.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var s: Schiff = Schiff.new(SCHIFF, 0, &"1", 4)
	s.linie = 100
	s.zustand = SchiffZustand.Wert.UEBERFUEHRUNG
	s.t_start = T_ANKUNFT - 100
	s.t_ankunft = T_ANKUNFT
	s.reise_vergeben()
	haus.zustand().schiff_setzen(s)
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, Regeldaten.new(1, null, PHASEN), null, KernEinstellungen.new())
	kern.api_anmelden(&"liniennetz", &"LiniennetzApi", LiniennetzFake.new())
	kern.api_anmelden(&"fracht", &"FrachtApi", FrachtFake.new())
	kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
	var vorgaben: Dictionary = {&"schiffe": haus, sz.termine.schluessel(): sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	if mit_startweg:
		Startweg.vor_start(kern)
	assert_bool(kern.starten()).is_true()
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = 20261214
	assert_int(kern.welt_gruenden(g)).is_greater_equal(0)
	var liste: Array[Ereignis] = []
	for e: Ereignis in kern.warteschlange().eintraege_kopieren():
		if e.art == SchiffeSystem.EREIGNIS_ANKUNFT:
			liste.append(e)
	return liste


func test_startweg_meldet_schiffe_an_ankunft_steht_in_der_warteschlange() -> void:
	var liste: Array[Ereignis] = _gruenden(true)
	assert_int(liste.size()).is_equal(1)
	assert_int(liste[0].quelle).is_equal(SCHIFF)
	assert_int(liste[0].zeit).is_equal(T_ANKUNFT)
	assert_int(liste[0].nummer).is_equal(0)


func test_ohne_startweg_bleibt_die_warteschlange_ohne_ankunft() -> void:
	assert_int(_gruenden(false).size()).is_equal(0)
