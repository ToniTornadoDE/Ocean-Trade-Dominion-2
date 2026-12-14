## Prüft den Besitz-Rückfall bei Linienänderung (Fracht Story 016: AC-36, AC-37, AC-69, AC-B1;
## TR-fracht-007). Netz `WP`, Regeldaten `R0`, Meldungen über das `SR-Double`; baut auf dem Aufbau von
## `fracht_wegplan_neurechnen_test.gd` auf. Linien in Anlegereihenfolge: L = 1, Q = 2, M = 3, N = 4.
extends GdUnitTestSuite

const T0: int = 1794096000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const L: int = 1
const Q: int = 2
const M: int = 3
const N: int = 4

# Ein Callable hält sein RefCounted-Ziel nicht am Leben: der Test behält den Stub.
var _stub: ZwStub = ZwStub.new()
var _netz: Liniennetz
var _register: Register
var _fracht: Fracht
var _sr: SrDouble


## Umlaufquelle ohne Wert: der Wegplan braucht keinen Bedarf.
class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit der aktuellen Liniennetz-Sicht; der Test tauscht die Sicht aus.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return T0


func before_test() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	_netz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	var defs: Array[NetzWp.LinienDef] = NetzWp.linien()
	for i: int in defs.size():
		_netz.zustand().setzen(Linie.new(i + 1, defs[i].besitzer, defs[i].haefen, 1))
	_register = Register.new()
	_fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	_fracht.zufall_setzen(_stub.zufall_wert)
	_fracht.welt_setzen(WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	_fracht.startzustand_anlegen(Gruendung.new(), _register)
	_sr = SrDouble.new(_fracht.api())
	_sicht_neu()
	for q: int in [L, Q, M, 4]:
		_sr.bedient_melden(q, true)
	# Grundstand: der Hook nach der Einrichtung rechnet die Pläne beider Besitzer einmal.
	_fracht.abschluss_nach_aufruf()


# Baut die Sicht aus dem Zustand des Liniennetzes neu.
func _sicht_neu() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	_register.liniennetz = LiniennetzLesesicht.aufbauen(_netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T0)


func _aufloesen(linie: int) -> void:
	_netz.zustand().linie(linie).status = Linie.Status.AUFGELOEST
	_sicht_neu()
	_fracht.api().linie_aufgeloest(linie)


func _erste(besitzer: int, von: int, nach: int) -> Wegplan.Eintrag:
	return _fracht.wegplan_lesen(besitzer).erste_linie(von, nach)


# Wartende Ladung an `hafen` (Herkunft = hafen) mit Ziel `ziel` für `besitzer`.
func _ladung(hafen: int, ziel: int, besitzer: int) -> Ladung:
	return _fracht.zustand().ladung_anlegen(hafen, ziel, 30, besitzer, hafen, T0 - 500)


# AC-36: Ladung nach 4 fällt zurück, Ladung nach 5 bleibt eigen; Menge, Kennung, warten_seit bleiben.
func test_ac36_aufloesen_von_m_macht_ladung_nach_4_zur_welt_ladung() -> void:
	var a: Ladung = _ladung(3, 4, 1)
	var b: Ladung = _ladung(3, 5, 1)
	var kennung: Vector2i = Vector2i(a.kennung_quelle, a.kennung_zaehler)
	_aufloesen(M)
	_fracht.abschluss_nach_aufruf()
	assert_int(a.besitzer).is_equal(0)
	assert_int(a.herkunft).is_equal(3)
	assert_int(a.menge).is_equal(30)
	assert_int(a.warten_seit).is_equal(T0 - 500)
	assert_int(a.hafen).is_equal(3)
	assert_object(_fracht.zustand().ladung_mit_kennung(kennung.x, kennung.y)).is_same(a)
	assert_int(b.besitzer).is_equal(1)


# AC-37: Besitzer 2 verliert mit N seine einzige Linie.
func test_ac37_aufloesen_der_einzigen_linie() -> void:
	var c: Ladung = _ladung(5, 6, 2)
	_aufloesen(N)
	_fracht.abschluss_nach_aufruf()
	assert_int(c.besitzer).is_equal(0)
	assert_int(c.herkunft).is_equal(5)


# AC-69: linie_bedient(M, nein) und zurück; Welt-Ladung bleibt Welt-Ladung.
func test_ac69_unbedient_und_wieder_bedient() -> void:
	var nach5: Ladung = _ladung(3, 5, 1)
	var nach4: Ladung = _ladung(3, 4, 1)
	assert_int(_erste(1, 3, 5).linie).is_equal(M)
	_sr.bedient_melden(M, false)
	_fracht.abschluss_nach_aufruf()
	assert_int(nach5.besitzer).is_equal(1)
	assert_int(_erste(1, 3, 5).linie).is_equal(Q)
	assert_int(_erste(1, 3, 5).richtung).is_equal(Linie.Richtung.HIN)
	assert_int(nach4.besitzer).is_equal(0)
	assert_object(_erste(1, 3, 4)).is_null()
	_sr.bedient_melden(M, true)
	_fracht.abschluss_nach_aufruf()
	assert_int(_erste(1, 3, 4).linie).is_equal(M)
	assert_int(nach4.besitzer).is_equal(0)


# Der Rückfall läuft auch, wenn zuerst gelesen wird (Lesen rechnet neu vor der Antwort).
func test_rueckfall_beim_lesen_ohne_hook() -> void:
	var nach4: Ladung = _ladung(3, 4, 1)
	_sr.bedient_melden(M, false)
	assert_object(_erste(1, 3, 4)).is_null()
	assert_int(nach4.besitzer).is_equal(0)


# AC-B1 (Übertrag aus fracht/015 AC-74): M aufgelöst und unbedient, beide Reihenfolgen; Posten auf
# Schiffen und fremde Besitzer bleiben unberührt.
func test_acb1_aufloesen_und_unbedient_in_beiden_reihenfolgen() -> void:
	for umgekehrt: bool in [false, true]:
		before_test()
		var nach4: Ladung = _ladung(3, 4, 1)
		var nach5: Ladung = _ladung(3, 5, 1)
		var fremd: Ladung = _ladung(5, 6, 2)
		var fahrend: Ladung = _fracht.zustand().ladung_anlegen(3, 4, 20, 1, 0, T0 - 500)
		_erste(1, 3, 5)
		var k: int = _fracht.wegplan_rechnungen()
		_netz.zustand().linie(M).status = Linie.Status.AUFGELOEST
		_sicht_neu()
		if umgekehrt:
			_sr.bedient_melden(M, false)
			_fracht.api().linie_aufgeloest(M)
		else:
			_fracht.api().linie_aufgeloest(M)
			_sr.bedient_melden(M, false)
		_fracht.abschluss_nach_aufruf()
		assert_int(_fracht.wegplan_rechnungen()).is_equal(k + 1)
		assert_int(nach4.besitzer).is_equal(0)
		assert_int(nach4.herkunft).is_equal(3)
		assert_int(nach5.besitzer).is_equal(1)
		assert_int(fremd.besitzer).is_equal(2)
		assert_int(fahrend.besitzer).is_equal(1)
		assert_int(_erste(1, 3, 5).linie).is_equal(Q)
