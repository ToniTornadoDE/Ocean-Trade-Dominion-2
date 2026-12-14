## Prüft Bediente Linien und Neurechnen des Wegplans genau einmal (Fracht Story 015: AC-27, AC-74;
## TR-fracht-006, TR-fracht-007). Netz `WP`, Regeldaten `R0`, Zufall über den `ZW-Stub`, Meldungen über
## das `SR-Double`. Linien in Anlegereihenfolge: L = 1, Q = 2, M = 3, N = 4, S = 5.
extends GdUnitTestSuite

const T0: int = 1794096000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const L: int = 1
const Q: int = 2
const M: int = 3
const S: int = 5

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


# Baut die Sicht aus dem Zustand des Liniennetzes neu.
func _sicht_neu() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	_register.liniennetz = LiniennetzLesesicht.aufbauen(_netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T0)


func _aufloesen(linie: int) -> void:
	_netz.zustand().linie(linie).status = Linie.Status.AUFGELOEST
	_sicht_neu()
	_fracht.api().linie_aufgeloest(linie)


func _anlegen_s() -> void:
	_netz.zustand().setzen(Linie.new(S, 1, [2, 4] as Array[int], 1))
	_sicht_neu()
	_fracht.api().linie_angelegt(S)


func _erste(besitzer: int, von: int, nach: int) -> Wegplan.Eintrag:
	return _fracht.wegplan_lesen(besitzer).erste_linie(von, nach)


# AC-27: der Zähler bleibt bei Anfragen und Spieltagen, steigt nur bei einer Änderung der Menge.
func test_ac27_zaehler_folgt_der_menge_aktiver_und_bedienter_linien() -> void:
	_erste(1, 3, 5)
	var k: int = _fracht.wegplan_rechnungen()
	assert_int(k).is_equal(2)  # Besitzer 1 und 2
	for i: int in 50:
		_sr.holen(3, M, Linie.Richtung.HIN, 40)
	for i: int in 50:
		_sr.abgeben(3, [Posten.neu(5, 30, 3)] as Array[Posten])
	for tag: int in 2:
		for e: Ereignis in _fracht.geplante_ereignisse():
			_fracht.ereignis_behandeln(e)
		_fracht.abschluss_nach_aufruf()
	_erste(1, 3, 5)
	assert_int(_fracht.wegplan_rechnungen()).is_equal(k)
	# S angelegt, SR-Double ruft kein linie_bedient: Menge gleich.
	_anlegen_s()
	_erste(1, 3, 5)
	assert_int(_fracht.wegplan_rechnungen()).is_equal(k)
	# linie_bedient(S, ja), L aufgelöst, linie_bedient(M, nein): je eine Änderung.
	_sr.bedient_melden(S, true)
	_erste(1, 3, 5)
	assert_int(_fracht.wegplan_rechnungen()).is_equal(k + 1)
	_aufloesen(L)
	_erste(1, 3, 5)
	assert_int(_fracht.wegplan_rechnungen()).is_equal(k + 2)
	_sr.bedient_melden(M, false)
	_erste(1, 3, 5)
	assert_int(_fracht.wegplan_rechnungen()).is_equal(k + 3)
	# Taktwechsel für Q (ohne Meldung), zweites linie_bedient(M, nein), unbedientes M aufgelöst: kein Neurechnen.
	_netz.zustand().linie(Q).takt_stufe = 2
	_sicht_neu()
	_erste(1, 3, 5)
	_sr.bedient_melden(M, false)
	_erste(1, 3, 5)
	_aufloesen(M)
	_erste(1, 3, 5)
	_fracht.abschluss_nach_aufruf()
	assert_int(_fracht.wegplan_rechnungen()).is_equal(k + 3)


# AC-74 (Zähler und Plan): M löst auf und wird unbedient, in beiden Reihenfolgen: ein Rechnen, gleicher Plan.
func test_ac74_aufloesen_und_unbedient_rechnet_genau_einmal() -> void:
	var plaene: Array[Wegplan] = []
	for umgekehrt: bool in [false, true]:
		before_test()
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
		var e: Wegplan.Eintrag = _erste(1, 3, 5)
		assert_int(e.linie).is_equal(Q)
		assert_int(e.richtung).is_equal(Linie.Richtung.HIN)
		assert_object(_erste(1, 3, 4)).is_null()
		assert_int(_fracht.wegplan_rechnungen()).is_equal(k + 1)
		plaene.append(_fracht.wegplan_lesen(1))
	for von: int in NetzWp.HAEFEN:
		for nach: int in NetzWp.HAEFEN:
			var a: Wegplan.Eintrag = plaene[0].erste_linie(von, nach)
			var b: Wegplan.Eintrag = plaene[1].erste_linie(von, nach)
			assert_bool(a == null).is_equal(b == null)
			if a != null:
				assert_int(a.linie).is_equal(b.linie)
				assert_int(a.ausstieg).is_equal(b.ausstieg)
				assert_int(a.distanz_sm).is_equal(b.distanz_sm)


# Die Marke ohne Lesen: der Hook rechnet genau einmal, ein zweiter Hook-Aufruf rechnet nichts.
func test_hook_rechnet_uebrige_marke_einmal() -> void:
	_fracht.abschluss_nach_aufruf()
	var k: int = _fracht.wegplan_rechnungen()
	_sr.bedient_melden(M, false)
	_sr.bedient_melden(M, true)
	_sr.bedient_melden(4, false)
	_fracht.abschluss_nach_aufruf()
	_fracht.abschluss_nach_aufruf()
	assert_int(_fracht.wegplan_rechnungen()).is_equal(k + 1)  # nur Besitzer 2 hat sich geändert


# Ein Ruf, der die Menge nicht ändert, setzt keine Marke und rechnet nichts.
func test_ruf_ohne_aenderung_rechnet_nichts() -> void:
	_erste(1, 3, 5)
	var k: int = _fracht.wegplan_rechnungen()
	_sr.bedient_melden(M, true)
	_fracht.api().linie_angelegt(M)
	_erste(1, 3, 5)
	assert_int(_fracht.wegplan_rechnungen()).is_equal(k)


# Besitzer ohne bediente Linie: leerer Plan, kein Weg.
func test_besitzer_ohne_linie_hat_keinen_weg() -> void:
	assert_object(_erste(9, 1, 3)).is_null()
	assert_object(_erste(1, 5, 6)).is_not_null()
