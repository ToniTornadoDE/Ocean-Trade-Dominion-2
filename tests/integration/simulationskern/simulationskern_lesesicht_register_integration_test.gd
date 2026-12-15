## Simulationskern Story 057 (AC-10 bis AC-13): echter Kern mit Liniennetz und Schiffe; die Sichten kommen über das
## Register des Verlaufs, im Fork aus der Kopie des Forks.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = (1 << 23) + 1
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]

var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _netz: Liniennetz
var _schiffe: SchiffeSystem


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var block: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	_kern.rueckstand_max_setzen(block[&"live_rueckstand_max_s"] as int)
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	_netz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, SchiffeFixture.welt_leser())
	_schiffe = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	_kern.api_anmelden(&"liniennetz", &"LiniennetzApi", _netz.api())
	_kern.api_anmelden(&"schiffe", &"SchiffeApi", _schiffe.api())
	_kern.api_anmelden(&"schiffe", &"UmlaufQuelle", _schiffe.umlauf_quelle())
	_kern.api_anmelden(&"fracht", &"FrachtApi", FrachtDouble.new())
	_kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
	var vorgaben: Dictionary = {&"liniennetz": _netz, &"schiffe": _schiffe}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern._nach_laden_ableiten(false)
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	var haefen: Array[int] = [1, 2, 3]
	_netz.zustand().setzen(Linie.new(L, SPIELER, haefen, 1))


func _schiff(quelle: int, zustand: SchiffZustand.Wert, ausscheidend: bool, hafen: int, an: SchiffeSystem) -> void:
	var s: Schiff = Schiff.new(quelle, SPIELER, &"1", hafen)
	s.zustand = zustand
	s.linie = L
	s.ausscheidend = ausscheidend
	an.zustand().schiff_setzen(s)


func _soll_kommando(soll: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten[SchiffeSystem.NUTZ_LINIE] = L
	k.nutzdaten[SchiffeSystem.NUTZ_SOLL] = soll
	return k


# AC-10
func test_liniennetz_sicht_im_echten_kern() -> void:
	var s: LiniennetzLesesicht = _kern._lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht
	assert_object(s).is_not_null()
	assert_object(s.linie(L)).is_not_null()
	assert_int(s.snapshot_id).is_equal(-1)
	assert_int(s.gueltig_ab_s).is_equal(_kern.spielzeit_s())


# AC-11
func test_schiffe_sicht_zeigt_schiff_am_kai() -> void:
	_schiff(1001, SchiffZustand.Wert.AM_KAI, false, 2, _schiffe)
	var s: SchiffeLesesicht = _kern._lesesichten.sicht(&"schiffe") as SchiffeLesesicht
	assert_object(s).is_not_null()
	assert_int(s.schiff(1001).zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s.schiff(1001).hafen).is_equal(2)
	assert_int(s.snapshot_id).is_equal(-1)


# AC-12: `schiffe_zugeteilt` zählt ohne Ausscheidende; 0 zeigt die Lage `OHNE_SCHIFFE` (LageUrteil).
func test_schiffe_zugeteilt_ohne_ausscheidende_ueber_register() -> void:
	var ohne: LiniennetzLesesicht = _kern._lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht
	assert_int(ohne.linie(L).lage).is_equal(LageUrteil.Lage.OHNE_SCHIFFE)
	_schiff(1002, SchiffZustand.Wert.FAEHRT, true, 1, _schiffe)
	var nur_ausscheidend: LiniennetzLesesicht = _kern._lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht
	assert_int(nur_ausscheidend.linie(L).lage).is_equal(LageUrteil.Lage.OHNE_SCHIFFE)
	_schiff(1001, SchiffZustand.Wert.FAEHRT, false, 1, _schiffe)
	var mit: LiniennetzLesesicht = _kern._lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht
	assert_int(mit.linie(L).lage).is_not_equal(LageUrteil.Lage.OHNE_SCHIFFE)


# AC-13
func test_schiffe_liest_liniennetz_sicht_im_hauptverlauf_und_im_fork() -> void:
	assert_str(String(_schiffe.kommando_pruefen(_soll_kommando(1)).grund)).is_not_equal("linie_unbekannt")
	var fork: KernFork = _kern.fork(&"prognose", 0)
	var kopie: SchiffeSystem = fork.systeme()[Kern.SYSTEMORDNUNG.find(&"schiffe")] as SchiffeSystem
	assert_bool(is_same(kopie, _schiffe)).is_false()
	assert_str(String(kopie.kommando_pruefen(_soll_kommando(1)).grund)).is_not_equal("linie_unbekannt")
	assert_object(fork.register.sicht(&"liniennetz")).is_not_null()
