## Simulationskern Story 057 (AC-1 bis AC-9): LesesichtRegister über Hook `lesesicht(register)`, Zyklus-Sperre,
## ein Register je Verlauf und je Fork. Kommandos ersetzt der Test durch direktes Setzen des Zustandswerts.
extends GdUnitTestSuite

const SCHLUESSEL_K: StringName = &"wirtschaft"
const SCHLUESSEL_B: StringName = &"investitionen"
const SCHLUESSEL_OHNE: StringName = &"ki"


## Sicht mit einem Wert.
class WertSicht extends Lesesicht:
	var wert: int = 0


## Testsystem mit Hook: liefert den Zustandswert; fragt optional einen anderen Schlüssel an und zeichnet auf.
class SichtSystem extends TestSystemBasis:
	var frage: StringName = &""
	var innere: Array[Lesesicht] = []
	var register_gesehen: Array[LesesichtRegister] = []
	var invariante_register: Array[LesesichtRegister] = []
	var kontext_register: Array[LesesichtRegister] = []

	func lesesicht(register: LesesichtRegister) -> Lesesicht:
		if frage != &"":
			innere.append(register.sicht(frage))
		var s: WertSicht = WertSicht.new()
		s.wert = zustandswert
		s.snapshot_id = 99
		return s

	func startzustand_anlegen(_g: Gruendung, lesesichten: LesesichtRegister) -> void:
		register_gesehen.append(lesesichten)

	func nach_laden_ableiten(lesesichten: LesesichtRegister) -> void:
		register_gesehen.append(lesesichten)

	func nach_laden(kontext: Ladekontext) -> void:
		kontext_register.append(kontext.lesesichten)

	func invarianten() -> Array[Invariante]:
		var inv: Invariante = Invariante.new()
		inv.name = &"probe"
		inv.pruefung = func(r: LesesichtRegister) -> bool:
			invariante_register.append(r)
			return true
		return [inv] as Array[Invariante]

	func kopieren() -> Fachsystem:
		var k: SichtSystem = SichtSystem.new(schluessel())
		k.zustandswert = zustandswert
		k.frage = frage
		return k


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _k: SichtSystem
var _b: SichtSystem


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var block: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	_kern.rueckstand_max_setzen(block[&"live_rueckstand_max_s"] as int)
	_k = SichtSystem.new(SCHLUESSEL_K)
	_b = SichtSystem.new(SCHLUESSEL_B)
	var vorgaben: Dictionary = {SCHLUESSEL_K: _k, SCHLUESSEL_B: _b}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()


func _register() -> LesesichtRegister:
	return _kern._lesesichten


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = 5
	return g


func _stand() -> Array:
	return [_kern.fehler_wert(), _kern.spielzeit_s(), _kern.zufall_zustand().als_liste()]


# AC-1
func test_hook_liefert_sicht_mit_id_minus_1_und_laufzeit() -> void:
	_k.zustandswert = 7
	var s: WertSicht = _register().sicht(SCHLUESSEL_K) as WertSicht
	assert_object(s).is_not_null()
	assert_int(s.wert).is_equal(7)
	assert_int(s.snapshot_id).is_equal(-1)
	assert_int(s.gueltig_ab_s).is_equal(_register().laufzeit_s())
	assert_int(_register().laufzeit_s()).is_equal(_kern.spielzeit_s())


# AC-2, AC-4
func test_ohne_hook_und_unbekannter_schluessel_null_ohne_wirkung() -> void:
	var vorher: Array = _stand()
	assert_object(_register().sicht(SCHLUESSEL_OHNE)).is_null()
	assert_object(_register().sicht(&"gibt_es_nicht")).is_null()
	for i: int in 100:
		_register().sicht(SCHLUESSEL_K)
		_register().sicht(SCHLUESSEL_B)
		_register().sicht(SCHLUESSEL_OHNE)
	assert_array(_stand()).is_equal(vorher)


# AC-3
func test_kein_zwischenspeicher() -> void:
	var a: WertSicht = _register().sicht(SCHLUESSEL_K) as WertSicht
	var b: WertSicht = _register().sicht(SCHLUESSEL_K) as WertSicht
	assert_bool(is_same(a, b)).is_false()
	assert_int(b.wert).is_equal(a.wert)
	_k.zustandswert = 42
	var c: WertSicht = _register().sicht(SCHLUESSEL_K) as WertSicht
	assert_bool(is_same(b, c)).is_false()
	assert_int(c.wert).is_equal(42)
	assert_int(a.wert).is_equal(0)


# AC-5 direkter Zyklus
func test_direkter_zyklus_endet_mit_null_innen() -> void:
	_k.frage = SCHLUESSEL_K
	var vorher: Array = _stand()
	assert_object(_register().sicht(SCHLUESSEL_K)).is_not_null()
	assert_int(_k.innere.size()).is_equal(1)
	assert_object(_k.innere[0]).is_null()
	assert_array(_stand()).is_equal(vorher)
	_k.frage = &""
	assert_object(_register().sicht(SCHLUESSEL_K)).is_not_null()
	assert_int(_k.innere.size()).is_equal(1)


# AC-5 indirekter Zyklus
func test_indirekter_zyklus_endet_und_sperre_ist_danach_aufgehoben() -> void:
	_k.frage = SCHLUESSEL_B
	_b.frage = SCHLUESSEL_K
	var vorher: Array = _stand()
	assert_object(_register().sicht(SCHLUESSEL_K)).is_not_null()
	assert_object(_k.innere[0]).is_not_null()
	assert_object(_b.innere[0]).is_null()
	assert_array(_stand()).is_equal(vorher)
	assert_object(_register().sicht(SCHLUESSEL_K)).is_not_null()
	assert_int(_b.innere.size()).is_equal(2)


# AC-6: Gründung, gescheiterte und wiederholte Gründung; Laden
func test_eine_instanz_nach_gruendung_scheitern_und_wiederholung() -> void:
	var haupt: LesesichtRegister = _register()
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_bool(is_same(_kern.gruendung_ablauf().lesesichten(), haupt)).is_true()
	for r: LesesichtRegister in _k.register_gesehen:
		assert_bool(is_same(r, haupt)).is_true()
	assert_int(_k.register_gesehen.size()).is_greater_equal(2)
	_sz.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.SCHEITERN)
	_kern.welt_gruenden(_gruendung())
	assert_bool(is_same(_kern.gruendung_ablauf().lesesichten(), haupt)).is_true()
	assert_bool(is_same(_kern._lesesichten, haupt)).is_true()


func test_eine_instanz_bei_laden_und_invarianten() -> void:
	var haupt: LesesichtRegister = _register()
	_kern._nach_laden_ableiten(false)
	assert_int(_k.kontext_register.size()).is_equal(1)
	assert_bool(is_same(_k.kontext_register[0], haupt)).is_true()
	assert_bool(is_same(_k.register_gesehen.back(), haupt)).is_true()
	assert_int(_k.invariante_register.size()).is_greater_equal(1)
	for r: LesesichtRegister in _k.invariante_register:
		assert_bool(is_same(r, haupt)).is_true()


# AC-7
func test_fork_hat_eigenes_register_mit_fork_spielzeit() -> void:
	var fork: KernFork = _kern.fork(&"prognose", 0)
	assert_bool(is_same(fork.register, _register())).is_false()
	assert_int(fork.register.laufzeit_s()).is_equal(fork.spielzeit_s())
	assert_int(fork.register.laufzeit_s()).is_equal(_kern.spielzeit_s())
	var kopie: SichtSystem = fork.systeme()[Kern.SYSTEMORDNUNG.find(SCHLUESSEL_K)] as SichtSystem
	assert_bool(is_same(kopie, _k)).is_false()
	assert_bool(is_same(kopie.register_gesehen.back(), fork.register)).is_true()
	_k.zustandswert = 5
	assert_int((fork.register.sicht(SCHLUESSEL_K) as WertSicht).wert).is_equal(0)


# AC-8
func test_fork_und_hauptverlauf_getrennt() -> void:
	var fork: KernFork = _kern.fork(&"prognose", 0)
	var kopie: SichtSystem = fork.systeme()[Kern.SYSTEMORDNUNG.find(SCHLUESSEL_K)] as SichtSystem
	kopie.zustandswert = 11
	assert_int((fork.register.sicht(SCHLUESSEL_K) as WertSicht).wert).is_equal(11)
	assert_int((_register().sicht(SCHLUESSEL_K) as WertSicht).wert).is_equal(0)
	_k.zustandswert = 22
	assert_int((_register().sicht(SCHLUESSEL_K) as WertSicht).wert).is_equal(22)
	assert_int((fork.register.sicht(SCHLUESSEL_K) as WertSicht).wert).is_equal(11)


# AC-9
func test_zwei_forks_getrennt() -> void:
	var a: KernFork = _kern.fork(&"prognose", 0)
	var b: KernFork = _kern.fork(&"kontrolle", 0)
	var i: int = Kern.SYSTEMORDNUNG.find(SCHLUESSEL_K)
	(a.systeme()[i] as SichtSystem).zustandswert = 9
	assert_int((a.register.sicht(SCHLUESSEL_K) as WertSicht).wert).is_equal(9)
	assert_int((b.register.sicht(SCHLUESSEL_K) as WertSicht).wert).is_equal(0)

