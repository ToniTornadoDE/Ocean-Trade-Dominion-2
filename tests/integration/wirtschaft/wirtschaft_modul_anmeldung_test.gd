## Prüft die Modulhülle Wirtschaft im Kern (Story 008, GDD AC-8, ADR-0005 §1).
extends GdUnitTestSuite


func _wirtschaft() -> Wirtschaft:
	var besitzer: Array[int] = [2, 1]
	return Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), WeltdatenW1.new(),
			SrLesesichtDouble.new(), besitzer)


func _kern(system: Fachsystem, ohne: StringName = &"") -> Kern:
	var kern: Kern = Kern.new(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(),
			null, KernEinstellungen.new())
	for s: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"wirtschaft": system}):
		if s.schluessel() != ohne:
			kern.modul_registrieren(s)
	return kern


# AC-8
func test_startzustand_legt_zwei_konten_an() -> void:
	var w: Wirtschaft = _wirtschaft()
	w.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())

	assert_int(w.konten.size()).is_equal(2)
	var k1: Konto = w.konto(1)
	var k2: Konto = w.konto(2)
	assert_int(k1.kasse).is_equal(10_000_000)
	assert_int(k2.kasse).is_equal(10_000_000)
	assert_int(k1.schuld).is_equal(0)
	assert_int(k2.schuld).is_equal(0)
	assert_int(k1.hauptbuch.size()).is_equal(0)
	assert_int(k1.kaufmarken.size()).is_equal(0)
	assert_int(k1.periode.erloese).is_equal(0)
	assert_int(w.naechster_stichtag_s()).is_equal(21_600)
	assert_object(w.konto(0)).is_null()
	assert_bool(k1.quelle < k2.quelle).is_true()


# AC-8
func test_erster_stichtag_wird_als_ereignis_geplant() -> void:
	var w: Wirtschaft = _wirtschaft()
	w.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())

	var geplant: Array[Ereignis] = w.geplante_ereignisse()
	assert_int(geplant.size()).is_equal(2)
	assert_int(geplant[0].zeit).is_equal(21_600)
	assert_str(String(geplant[0].art)).is_equal("stichtag")
	assert_int(geplant[0].quelle).is_equal(w.konto(1).quelle)
	assert_int(geplant[1].quelle).is_equal(w.konto(2).quelle)


func test_kommando_und_ereignisarten() -> void:
	var w: Wirtschaft = _wirtschaft()

	assert_array(w.kommandoarten()).contains_exactly([&"kredit_aufnehmen", &"kredit_tilgen"])
	assert_array(w.ereignisarten()).contains_exactly([&"stichtag"])
	for reserviert: StringName in [&"einstieg", &"logbuch", &"messung"]:
		assert_bool(w.kommandoarten().has(reserviert) or w.ereignisarten().has(reserviert)).is_false()


func test_start_gelingt_mit_wirtschaft_an_ihrer_stelle() -> void:
	var kern: Kern = _kern(_wirtschaft())

	assert_bool(kern.starten()).is_true()
	assert_str(kern.startfehler()).is_empty()


func test_zweites_modul_gleichen_schluessels_laesst_start_scheitern() -> void:
	var kern: Kern = _kern(_wirtschaft())
	kern.modul_registrieren(_wirtschaft())

	assert_bool(kern.starten()).is_false()


func test_fehlendes_modul_laesst_start_scheitern() -> void:
	var kern: Kern = _kern(_wirtschaft(), &"wirtschaft")

	assert_bool(kern.starten()).is_false()


func test_fremde_art_meldet_ueber_den_kern_port() -> void:
	var w: Wirtschaft = _wirtschaft()
	var kern: Kern = _kern(w)
	var kommando: Kommando = Kommando.new()
	kommando.art = &"kauf"

	assert_bool(w.kommando_pruefen(kommando).angenommen).is_false()
	assert_int(kern.fehler_wert()).is_equal(0)
	w.kommando_anwenden(kommando)
	assert_int(kern.fehler_wert()).is_equal(1)
	assert_int(w.fehlerzaehler()).is_equal(0)


func test_kopie_hat_eigene_konten() -> void:
	var w: Wirtschaft = _wirtschaft()
	w.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	var kopie: Wirtschaft = w.kopieren() as Wirtschaft
	kopie.konto(1).kasse = 5

	assert_int(w.konto(1).kasse).is_equal(10_000_000)


# Wirtschaft-Api
func test_api_ist_abstrakt_und_ohne_tags() -> void:
	var w: Wirtschaft = _wirtschaft()
	var api: WirtschaftApi = w.api()
	var namen: Array[String] = []
	for m: Dictionary in api.get_script().get_script_method_list():
		namen.append(m["name"])
	for n: String in ["kauf_pruefen", "kauf_buchen", "erloes_je_teu", "fracht_abgeliefert"]:
		assert_bool(namen.has(n)).is_true()
	assert_bool(api == w.api()).is_true()
	var quelltext: String = FileAccess.get_file_as_string("res://src/systeme/wirtschaft/api/wirtschaft_api.gd")
	assert_bool(quelltext.contains("@abstract\nclass_name WirtschaftApi")).is_true()
	assert_bool(quelltext.to_lower().contains("tag:")).is_false()


# Besitzerliste: Besitzer 0 und doppelte Einträge ergeben je höchstens ein Konto
func test_besitzer_null_und_doppelte_ergeben_kein_zusaetzliches_konto() -> void:
	var besitzer: Array[int] = [2, 0, 1, 2]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), SrLesesichtDouble.new(), besitzer)
	w.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())

	assert_int(w.konten.size()).is_equal(2)
	assert_int(w.konten[0].besitzer).is_equal(1)
	assert_int(w.konten[1].besitzer).is_equal(2)
