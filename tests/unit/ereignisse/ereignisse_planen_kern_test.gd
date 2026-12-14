## Prüft Weltplan, erste Planung und `ereignis_planen` im echten Kern (Ereignisse Story 007 Teil B; GDD AC-8, AC-10,
## AC-11; Entscheidung TD 2026-12-14). Der Kern vergibt `quelle` des Weltplans, reiht die Termine aus
## `geplante_ereignisse()` ein und bindet den Zufall. Nur die Ziehwerte von AC-10 und AC-11 ersetzt der Test durch `ZW-Stub`.
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const WELT_SEED: int = 20261214
const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4}
const ART_PLANEN: int = 40


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Ereignisse
	var start_s: int = 0


func _bauen() -> Aufbau:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = Ereignisse.new(KernEinstellungen.new(), befund.ereignis_regeln)
	a.haus.haefen_setzen(FnWelt12.haefen())
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, Regeldaten.new(1, null, PHASEN), null, KernEinstellungen.new())
	a.kern.ereignisplan_anmelden(&"ereignisse")
	a.kern.api_anmelden(&"fracht", &"FrachtApi", FrachtFake.new())
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"ereignisse": a.haus}):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	return a


func _gruenden(a: Aufbau) -> void:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = WELT_SEED
	a.start_s = a.sz.uhr.jetzt_s()
	assert_int(a.kern.welt_gruenden(g)).is_greater_equal(0)


func _laufen(a: Aufbau, sekunden: int) -> void:
	a.sz.uhr.vorwaerts(sekunden)
	a.kern.zeit_pruefen()
	var n: int = 0
	while a.kern.arbeit_offen() and n < 10000:
		a.kern.bild()
		n += 1


func _eintrag(kennung: int, hafen: int, zustand: int) -> EreignisEintrag:
	var e: EreignisEintrag = EreignisEintrag.new()
	e.kennung = kennung
	e.hafen = hafen
	e.anlass = &"ernte"
	e.faktor = 1600
	e.beginn = a_beginn()
	e.dauer = 86400
	e.zustand = zustand
	return e


func a_beginn() -> int:
	return 1794096000 + 90000


# Der wartende Eintrag (Art, Nummer) des Kerns oder null.
func _warte(a: Aufbau, art: StringName, nummer: int) -> Ereignis:
	for e: Ereignis in a.kern.warteschlange().eintraege_kopieren():
		if e.art == art and e.nummer == nummer:
			return e
	return null


# AC-8: Der Kern vergibt W, die erste Planung für S ist eingereiht; nach S steht (W, 0) Angekündigt im Zustand.
func test_ac8_gruendung_vergibt_weltplan_und_reiht_erste_planung_ein() -> void:
	var a: Aufbau = _bauen()
	_gruenden(a)
	var w: int = a.haus.zustand().quelle
	assert_int(w).is_greater(FnWelt12.ANZAHL)
	assert_int(a.haus.zustand().k).is_equal(0)
	assert_int(a.haus.zustand().eintraege().size()).is_equal(0)
	assert_int(a.haus.fehlerzaehler()).is_equal(0)
	var planen: Ereignis = _warte(a, Ereignisse.EREIGNIS_PLANEN, 0)
	assert_object(planen).is_not_null()
	assert_int(planen.zeit).is_equal(a.start_s)
	assert_int(planen.quelle).is_equal(w)
	_laufen(a, 1)
	var e: EreignisEintrag = a.haus.zustand().eintrag(0)
	assert_object(e).is_not_null()
	assert_int(e.zustand).is_equal(EreignisEintrag.ANGEKUENDIGT)
	assert_int(e.beginn).is_equal(a.start_s + 176400)
	var beginn: Ereignis = _warte(a, Ereignisse.EREIGNIS_BEGINN, 0)
	assert_object(beginn).is_not_null()
	assert_int(beginn.zeit).is_equal(e.beginn)
	assert_int(beginn.quelle).is_equal(w)
	assert_object(_warte(a, Ereignisse.EREIGNIS_PLANEN, 1)).is_not_null()
	assert_int(a.haus.fehlerzaehler()).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-10: k = 5, Häfen 1 bis 3 angekündigt; der Kern reiht Beginn (W, 5) und Planung (W, 6) ein.
func test_ac10_planung_im_echten_kern_reiht_beginn_und_naechste_planung_ein() -> void:
	var a: Aufbau = _bauen()
	_gruenden(a)
	var w: int = a.haus.zustand().quelle
	var z: EreignisseZustand = a.haus.zustand()
	z.k = 5
	z.eintrag_setzen(_eintrag(2, 1, EreignisEintrag.ANGEKUENDIGT))
	z.eintrag_setzen(_eintrag(3, 2, EreignisEintrag.ANGEKUENDIGT))
	z.eintrag_setzen(_eintrag(4, 3, EreignisEintrag.ANGEKUENDIGT))
	var stub: ZwStub = ZwStub.new()
	stub.setzen(w, ART_PLANEN, 40, 2555591991)
	stub.setzen(w, ART_PLANEN, 41, 2555591991)
	stub.setzen(w, ART_PLANEN, 42, 1234567890)
	stub.setzen(w, ART_PLANEN, 43, 3000000000)
	stub.setzen(w, ART_PLANEN, 44, 3000000000)
	a.haus.zufall_setzen(stub.zufall_wert)
	_laufen(a, 1)
	var e: EreignisEintrag = z.eintrag(5)
	assert_object(e).is_not_null()
	assert_int(e.hafen).is_equal(9)
	assert_that(e.anlass).is_equal(&"hafenstreik")
	assert_int(e.faktor).is_equal(550)
	assert_int(e.dauer).is_equal(172800)
	assert_int(e.beginn).is_equal(a.start_s + 176400)
	assert_int(e.zustand).is_equal(EreignisEintrag.ANGEKUENDIGT)
	assert_int(z.k).is_equal(6)
	var folge: Ereignis = _warte(a, Ereignisse.EREIGNIS_PLANEN, 6)
	assert_object(folge).is_not_null()
	assert_int(folge.zeit).is_equal(a.start_s + 103550)
	var beginn: Ereignis = _warte(a, Ereignisse.EREIGNIS_BEGINN, 5)
	assert_object(beginn).is_not_null()
	assert_int(beginn.zeit).is_equal(a.start_s + 176400)
	assert_int(beginn.quelle).is_equal(w)
	assert_array(stub.indizes(w, ART_PLANEN)).is_equal([40, 41, 42, 43, 44])
	assert_int(a.haus.fehlerzaehler()).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(0)


func _ac11(frei: int) -> Array:
	var a: Aufbau = _bauen()
	_gruenden(a)
	var w: int = a.haus.zustand().quelle
	var z: EreignisseZustand = a.haus.zustand()
	z.k = 7
	for h: int in FnWelt12.haefen():
		if h != frei:
			z.eintrag_setzen(_eintrag(100 + h, h, EreignisEintrag.AKTIV))
	var stub: ZwStub = ZwStub.new()
	stub.setzen(w, ART_PLANEN, 60, 0)
	a.haus.zufall_setzen(stub.zufall_wert)
	_laufen(a, 1)
	var folge: Ereignis = _warte(a, Ereignisse.EREIGNIS_PLANEN, 8)
	assert_object(folge).is_not_null()
	assert_int(z.k).is_equal(8)
	assert_int(z.naechste_planung).is_equal(a.start_s + 43200)
	assert_int(folge.zeit).is_equal(a.start_s + 43200)
	assert_int(a.haus.fehlerzaehler()).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(0)
	return [stub.indizes(w, ART_PLANEN), z.eintraege().size(), _warte(a, Ereignisse.EREIGNIS_BEGINN, 7)]


# AC-11: Kein Hafen frei: kein Ereignis, kein Beginn, k = 8, nächste Planung S + 43 200, Indizes 56 bis 60;
# mit freiem Hafen 4 gleiche Indizes und gleiche nächste Planung.
func test_ac11_kein_hafen_frei_im_echten_kern_plant_nur_die_naechste_planung() -> void:
	var gesperrt: Array = _ac11(0)
	assert_array(gesperrt[0] as Array).is_equal([56, 57, 58, 59, 60])
	assert_int(gesperrt[1] as int).is_equal(FnWelt12.ANZAHL)
	assert_object(gesperrt[2]).is_null()
	var frei: Array = _ac11(4)
	assert_array(frei[0] as Array).is_equal(gesperrt[0] as Array)
	assert_int(frei[1] as int).is_equal(FnWelt12.ANZAHL)
	assert_object(frei[2]).is_not_null()


# `geplante_ereignisse()`: Planung, Beginn je Angekündigtem, Ende je Aktivem; Quelle W, Nummer k.
func test_geplante_ereignisse_liefert_planung_beginn_und_ende_mit_nummer_k() -> void:
	var haus: Ereignisse = Ereignisse.new(KernEinstellungen.new(), null)
	var z: EreignisseZustand = haus.zustand()
	z.quelle = 77
	z.k = 9
	z.naechste_planung = 5000
	z.eintrag_setzen(_eintrag(3, 1, EreignisEintrag.ANGEKUENDIGT))
	var aktiv: EreignisEintrag = _eintrag(4, 2, EreignisEintrag.AKTIV)
	aktiv.beginn = 1000
	aktiv.dauer = 400
	z.eintrag_setzen(aktiv)
	z.eintrag_setzen(_eintrag(5, 3, EreignisEintrag.BEENDET))
	var liste: Array[Ereignis] = haus.geplante_ereignisse()
	assert_int(liste.size()).is_equal(3)
	assert_that(liste[0].art).is_equal(Ereignisse.EREIGNIS_PLANEN)
	assert_int(liste[0].nummer).is_equal(9)
	assert_int(liste[0].zeit).is_equal(5000)
	assert_that(liste[1].art).is_equal(Ereignisse.EREIGNIS_BEGINN)
	assert_int(liste[1].nummer).is_equal(3)
	assert_that(liste[2].art).is_equal(Ereignisse.EREIGNIS_ENDE)
	assert_int(liste[2].nummer).is_equal(4)
	assert_int(liste[2].zeit).is_equal(1400)
	for e: Ereignis in liste:
		assert_int(e.quelle).is_equal(77)
