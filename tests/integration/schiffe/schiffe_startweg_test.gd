## Prüft die Anmeldung des Ereignisplans von Schiffe am echten Kern (Schiffe Story 015, AC-B1):
## Nach `Startweg.vor_start` und der Gründung steht das `ankunft` eines Schiffs in Überführung in der Warteschlange.
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const T_ANKUNFT: int = 1794300000
const SCHIFF: int = 1000
const PHASEN: Dictionary = {&"ankunft": 40}


# Legt das Schiff bei der Gründung an, wie sonst Investitionen: Was vorher im Abschnitt stand, gehört zur alten Welt.
class SchiffeMitStartschiff extends SchiffeSystem:
	var startschiff: Schiff = null

	func startzustand_anlegen(gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
		super.startzustand_anlegen(gruendung, lesesichten)
		zustand().schiff_setzen(startschiff)


func _gruenden(mit_startweg: bool, regeln: Regeldaten = null) -> Array[Ereignis]:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.pruefen(500, 1200, 6, 500, 10, 600)
	assert_bool(p.ok()).is_true()
	var haus: SchiffeMitStartschiff = SchiffeMitStartschiff.new(KernEinstellungen.new(), p.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var s: Schiff = Schiff.new(SCHIFF, 0, &"1", 4)
	s.linie = 100
	s.zustand = SchiffZustand.Wert.UEBERFUEHRUNG
	s.t_start = T_ANKUNFT - 100
	s.t_ankunft = T_ANKUNFT
	s.reise_vergeben()
	haus.startschiff = s
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, regeln if regeln != null else Regeldaten.new(1, null, PHASEN), null, KernEinstellungen.new())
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


# schiffe/016 AC-B2: Mit den echten Regeldaten steht die Phase von `ankunft` (ID 12, Phase 40) in der Datei;
# das Ereignis des Schiffs wird ohne `ereignisphase_fehlt` eingereiht.
func test_echte_regeldaten_tragen_die_phasen_der_schiffe_ereignisse() -> void:
	var befund: LadeBefund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string("res://assets/data/regeldaten/regeldaten.json"), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var phasen: Dictionary = befund.regeln.ereignisphasen()
	assert_int(phasen[&"liegezeit_ende"] as int).is_equal(20)
	assert_int(phasen[&"abfahrt"] as int).is_equal(30)
	assert_int(phasen[&"ankunft"] as int).is_equal(40)
	# Der Kern reiht ein `ankunft` ohne Phase nicht ein und meldet `ereignisphase_fehlt`: Steht es in der
	# Warteschlange, hat der Start die Phase gefunden. (E des ganzen Kerns ist hier nicht 0: Fracht plant
	# `fracht_entsteht` u. a. ohne Eintrag in den Regeldaten, Quelle 0. Das ist nicht Sache von Schiffe.)
	var liste: Array[Ereignis] = _gruenden(true, befund.regeln)
	assert_int(liste.size()).is_equal(1)
	assert_int(liste[0].quelle).is_equal(SCHIFF)
