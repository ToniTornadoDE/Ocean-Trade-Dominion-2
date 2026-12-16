## Brennpunkte Story 020: Adapter auf das LesesichtRegister des echten Kerns (AC-1, AC-2).
## Der Kern ist echt (Liniennetz, Schiffe, Engpass, Register ohne eingespeiste Sichten). Engpass liefert seine
## Sicht über den echten Hook `lesesicht(register)` (Fassade [EngpassRegisterLesesicht]); Fracht ist ein
## Testsystem ohne Hook.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = (1 << 23) + 1
const STAU_DAUER_S: int = 14400
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _netz: Liniennetz
var _schiffe: SchiffeSystem
var _engpass: Engpass


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var block: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	_kern.rueckstand_max_setzen(block[&"live_rueckstand_max_s"] as int)
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	_netz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, SchiffeFixture.welt_leser())
	_schiffe = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	var ep: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(STAU_DAUER_S, 600, 60, 1200, 6, 300, 120)
	assert_bool(ep.ok()).is_true()
	_engpass = Engpass.new(KernEinstellungen.new(), ep.regeldaten, SchiffeFixture.welt_leser())
	_kern.api_anmelden(&"liniennetz", &"LiniennetzApi", _netz.api())
	_kern.api_anmelden(&"schiffe", &"SchiffeApi", _schiffe.api())
	_kern.api_anmelden(&"schiffe", &"UmlaufQuelle", _schiffe.umlauf_quelle())
	_kern.api_anmelden(&"fracht", &"FrachtApi", FrachtDouble.new())
	_kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	_kern.api_anmelden(&"engpass", &"EngpassApi", _engpass.api())
	var vorgaben: Dictionary = {&"liniennetz": _netz, &"schiffe": _schiffe, &"engpass": _engpass}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern._nach_laden_ableiten(false)
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	var haefen: Array[int] = [1, 2, 3]
	_netz.zustand().setzen(Linie.new(L, SPIELER, haefen, 1))


func _quellen(register: LesesichtRegister) -> BrennpunkteQuellenRegister:
	return BrennpunkteQuellenRegister.new(register, SchiffeFixture.welt_leser())


# AC-1: Quellen-Adapter liest Linien und Schiffe aus dem Register des Kerns.
func test_quellen_adapter_liest_linie_und_schiffe_aus_dem_kern_register() -> void:
	var s: Schiff = Schiff.new(1001, SPIELER, &"1", 1)
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.linie = L
	_schiffe.zustand().schiff_setzen(s)
	var q: BrennpunkteQuellenRegister = _quellen(_kern._lesesichten)
	assert_array(q.linien_von(SPIELER)).is_equal([L])
	assert_array(q.linien_von(2)).is_empty()
	assert_array(q.haefen_der_linie(L)).is_equal([1, 2, 3])
	assert_array(q.fahrt_ladung(L)).is_equal([0])
	assert_array(q.fahrt_kapazitaet(L)).has_size(1)
	assert_int(q.kai_wartende(L, 1)).is_equal(0)
	assert_array(q.engpaesse(SPIELER)).is_empty()


# AC-1: Katalog-Adapter, im Fork aus dem Register des Forks.
func test_katalog_adapter_liest_im_fork_aus_dem_fork_register() -> void:
	var haupt: BrennpunktKatalogSichtenRegister = BrennpunktKatalogSichtenRegister.new(_kern._lesesichten, STUFEN)
	assert_array(haupt.linien_am_hafen(2)).is_equal([L])
	var fork: KernFork = _kern.fork(&"prognose", 0)
	var im_fork: BrennpunktKatalogSichtenRegister = BrennpunktKatalogSichtenRegister.new(fork.register, STUFEN)
	assert_array(im_fork.linien_am_hafen(2)).is_equal([L])
	_netz.zustand().setzen(Linie.new(L + 1, SPIELER, [2, 3] as Array[int], 1))
	assert_array(haupt.linien_am_hafen(2)).is_equal([L, L + 1])
	assert_array(im_fork.linien_am_hafen(2)).is_equal([L])
	assert_int(haupt.stufe(L)).is_equal(1)
	assert_array(haupt.takt_stufen_s()).is_equal(STUFEN)


# AC-2: Engpass im Szenario erscheint als Befund; echter Engpass, Sicht über die Fassade des Registers.
func test_engpass_im_szenario_erscheint_als_befund() -> void:
	var dauer: int = STAU_DAUER_S
	var paar: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	paar.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(1001, 1, 0))
	paar.stau_seit = _kern._lesesichten.laufzeit_s() - 2 * dauer
	_engpass.zustand().paar_setzen(SPIELER, 2, paar)
	var g: EngpassZustand.EngpassGrundsaetze = EngpassZustand.EngpassGrundsaetze.new()
	g.bei_stau = &"kurz_laden"
	_engpass.zustand().grundsaetze_setzen(SPIELER, g)
	assert_object(_kern._lesesichten.sicht(&"engpass")).is_instanceof(EngpassRegisterLesesicht)
	var q: BrennpunkteQuellenRegister = _quellen(_kern._lesesichten)
	var liste: BrennpunktListe = BrennpunkteLesesicht.liste_lesen(SPIELER, q, Bm0Regeldaten.regeln(),
			Fehlerzaehler.new())
	assert_int(liste.eintraege.size()).is_greater_equal(1)
	var b: Brennpunkt = liste.eintraege[0]
	assert_int(b.art).is_equal(Brennpunkt.Art.ENGPASS)
	assert_int(b.hafen).is_equal(2)
	assert_int(b.schwere).is_equal(2000)
	assert_array(q.engpaesse(2)).is_empty()
	var k: BrennpunktKatalogSichtenRegister = BrennpunktKatalogSichtenRegister.new(_kern._lesesichten, STUFEN)
	assert_int(k.grund_schwere(2, &"kai")).is_equal(2000)
	assert_int(k.grund_schwere(2, &"umstieg")).is_equal(0)
	assert_str(k.grundsatz(&"bei_stau")).is_equal("kurz_laden")
