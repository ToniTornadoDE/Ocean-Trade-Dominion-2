## Nachholen in Zeitscheiben auf SZ (Story 023): AC-10, AC-30 und der Zustandsteil von AC-58.
## Die Prüfsumme läuft über die Abschnitte der Systeme (Pruefsumme.ueber_abschnitte); die
## Fake-Scheibe zählt Ereignisse, ein Scheibenende nach n Ereignissen ist ein Budget von n * JE_EREIGNIS_US.
extends GdUnitTestSuite

const JE_EREIGNIS_US: int = 100
const ART_ZUG: StringName = &"test_zug"

var _sz: SzFabrik.SzAufbau
var _schlange: EreignisWarteschlange
var _spielzeit: Spielzeit
var _fehler: Fehlerzaehler
var _lauf: EreignisLauf
var _systeme: Array[Fachsystem]


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	assert_bool(_sz.kern.starten()).is_true()
	_systeme = _sz.kern.module_in_ordnung()
	_schlange = EreignisWarteschlange.new()
	_spielzeit = Spielzeit.new(_sz.uhr.jetzt_s())
	_fehler = Fehlerzaehler.new()
	_lauf = EreignisLauf.new(_schlange, _spielzeit, _fehler, _systeme, 7000)


func _planen(umgekehrt: bool = false) -> void:
	var liste: Array[Ereignis] = _sz.termine.geplante_ereignisse()
	if umgekehrt:
		liste.reverse()
	for ereignis: Ereignis in liste:
		assert_bool(_lauf.ereignis_planen(ereignis, _sz.phasen[ART_ZUG] as int)).is_true()


func _summe() -> int:
	var schreiber: Array[AbschnittSchreiber] = []
	for system: Fachsystem in _systeme:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		s.schluessel = system.schluessel()
		s.version = system.version()
		system.abschnitt_schreiben(s)
		schreiber.append(s)
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(schreiber)
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


func _ziel_s() -> int:
	var summe: int = _sz.uhr.jetzt_s()
	for schritt: int in _sz.uhr_schritte_s:
		summe += schritt
	return summe


# Prüfsumme je Ereignissekunde, live: Sekunde für Sekunde bis zur Zielzeit.
func _live_summen() -> Dictionary:
	var zeiten: Dictionary = {}
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		zeiten[ereignis.zeit] = true
	var summen: Dictionary = {}
	for t: int in range(_spielzeit.sekunden() + 1, _ziel_s() + 1):
		_lauf.bis(t)
		if zeiten.has(t):
			summen[t] = _summe()
	return summen


func _nachholen_bauen(ereignisse_je_scheibe: int, invarianten: Array[Invariante] = [],
		testbau: bool = false, summen: Dictionary = {}) -> Nachholen:
	_sz.scheibe.zuwachs_setzen(0, JE_EREIGNIS_US)
	_sz.scheibe.budget_setzen(ereignisse_je_scheibe * JE_EREIGNIS_US)
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.testbau = testbau
	var melden: Callable = func(zeit_s: int) -> void:
		_sz.scheibe.ereignis_melden(1)
		summen[zeit_s] = _summe()
	return Nachholen.new(_lauf, _spielzeit, _sz.scheibe, _zustand_nachholen(), einstellungen,
			invarianten, null, melden)


var _kz: KernZustand


func _zustand_nachholen() -> KernZustand:
	_kz = KernZustand.new(KernStatus.new())
	_kz.geladen()
	return _kz


# AC-30
@warning_ignore("unused_parameter")
func test_ac30_scheibenenden_nach_1_7_und_allen_ereignissen(
		je_scheibe: int, erwartete_scheiben: int, test_parameters: Array = [[1, 6], [7, 1], [1000, 1]]) -> void:
	# Live-Lauf auf frischem SZ
	_planen()
	var live: Dictionary = _live_summen()
	var live_ende: int = _summe()
	assert_int(_fehler.wert).is_equal(0)
	assert_int(live.size()).is_equal(5)
	# Nachholen auf neuem SZ
	before_test()
	_planen()
	var summen: Dictionary = {}
	var nachholen: Nachholen = _nachholen_bauen(je_scheibe, [], false, summen)
	assert_bool(nachholen.starten(_ziel_s())).is_true()
	var gesamt: int = 0
	while nachholen.laeuft():
		gesamt += nachholen.scheibe_rechnen()
		assert_object(_schlange.laufender_schluessel()).is_null()
	assert_int(gesamt).is_equal(5)
	assert_int(nachholen.scheiben()).is_equal(erwartete_scheiben)
	for n: int in nachholen.ereignisse_je_scheibe():
		assert_bool(n <= je_scheibe).is_true()
	assert_dict(summen).is_equal(live)
	assert_int(_summe()).is_equal(live_ende)
	assert_int(_fehler.wert).is_equal(0)
	assert_int(_spielzeit.sekunden()).is_equal(_ziel_s())
	assert_str(_kz.zustand()).is_equal(KernZustand.LIVE)


func test_scheibe_rechnet_mindestens_ein_ereignis_auch_bei_budget_0() -> void:
	_planen()
	var nachholen: Nachholen = _nachholen_bauen(0)
	nachholen.starten(_ziel_s())
	assert_int(nachholen.scheibe_rechnen()).is_equal(1)


func test_abwesenheit_0_hat_keine_scheiben_und_geht_nach_live() -> void:
	_planen()
	var nachholen: Nachholen = _nachholen_bauen(1)
	assert_bool(nachholen.starten(_spielzeit.sekunden())).is_false()
	assert_int(nachholen.scheibe_rechnen()).is_equal(0)
	assert_int(nachholen.scheiben()).is_equal(0)
	assert_str(_kz.zustand()).is_equal(KernZustand.LIVE)


func test_leere_warteschlange_springt_in_einer_scheibe_zur_uhr() -> void:
	var nachholen: Nachholen = _nachholen_bauen(1)
	nachholen.starten(_ziel_s())
	assert_int(nachholen.scheibe_rechnen()).is_equal(0)
	assert_int(nachholen.scheiben()).is_equal(1)
	assert_bool(nachholen.laeuft()).is_false()
	assert_int(_spielzeit.sekunden()).is_equal(_ziel_s())
	assert_str(_kz.zustand()).is_equal(KernZustand.LIVE)


func test_testbau_prueft_invarianten_nach_jedem_ereignis() -> void:
	_planen()
	var gut: Invariante = Invariante.new()
	gut.name = &"immer_wahr"
	gut.pruefung = func(_s: LesesichtRegister) -> bool: return true
	var schlecht: Invariante = Invariante.new()
	schlecht.name = &"nie_wahr"
	schlecht.pruefung = func(_s: LesesichtRegister) -> bool: return false
	var nachholen: Nachholen = _nachholen_bauen(3, [gut, schlecht], true)
	nachholen.starten(_ziel_s())
	while nachholen.laeuft():
		nachholen.scheibe_rechnen()
	assert_int(nachholen.pruefungen()).is_equal(10)
	assert_int(nachholen.verstoesse().size()).is_equal(5)
	assert_str(nachholen.verstoesse()[0]).contains("nie_wahr").contains("10")


func test_ohne_testbau_laufen_keine_invariantenpruefungen() -> void:
	_planen()
	var gut: Invariante = Invariante.new()
	gut.pruefung = func(_s: LesesichtRegister) -> bool: return false
	var nachholen: Nachholen = _nachholen_bauen(3, [gut], false)
	nachholen.starten(_ziel_s())
	while nachholen.laeuft():
		nachholen.scheibe_rechnen()
	assert_int(nachholen.pruefungen()).is_equal(0)
	assert_array(nachholen.verstoesse()).is_empty()


# AC-10
func test_ac10_umgekehrte_einfuegefolge_gleiche_summe() -> void:
	_planen(false)
	_live_summen()
	var vorwaerts: int = _summe()
	before_test()
	_planen(true)
	var nachholen: Nachholen = _nachholen_bauen(1000)
	nachholen.starten(_ziel_s())
	while nachholen.laeuft():
		nachholen.scheibe_rechnen()
	assert_int(_summe()).is_equal(vorwaerts)


# AC-58, Zustandsteil
func test_ac58_zustand_nach_sz_ohne_tag_listen() -> void:
	_planen()
	var nachholen: Nachholen = _nachholen_bauen(1000)
	nachholen.starten(_ziel_s())
	while nachholen.laeuft():
		nachholen.scheibe_rechnen()
	for system: Fachsystem in _systeme:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		system.abschnitt_schreiben(s)
		var text: String = str(s.werte()).to_lower()
		assert_bool(text.contains("tags")).is_false()
		assert_bool(text.contains("tags_gekappt")).is_false()
		assert_bool(text.contains("tags_je_objekt_max")).is_false()
