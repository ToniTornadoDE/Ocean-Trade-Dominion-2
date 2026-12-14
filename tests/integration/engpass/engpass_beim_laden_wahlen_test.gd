## Prüft die Wahl Beim Laden von Fracht mit der echten [EngpassApi] (Engpass Story 027; GDD Regeln 7 und 12,
## AC-18, TR-engpass-004). Netz `WP`, Linie L = 1 (Besitzer 1, [1, 2, 3]), echtes [Engpass] mit Wirtschaft-Double
## für `wert_ersatz`; Fracht ruft `lade_regeln` und `wert_ersatz` über die API, nicht über ein Double.
extends GdUnitTestSuite

const T: int = 1794096000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const L: int = 1
const BESITZER: int = 1
const HAFEN: int = 2
const ERLOES_GRUND: int = 2000
const ERLOES_JE_SM: int = 50

# Ein Callable hält sein RefCounted-Ziel nicht am Leben: der Test behält den Stub.
var _stub: ZwStub = ZwStub.new()
var _netz: Liniennetz
var _register: Register
var _fracht: Fracht
var _haus: Engpass
var _sr: SrDouble


## Umlaufquelle ohne Wert: der Wegplan braucht keinen Bedarf.
class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit der aktuellen Liniennetz-Sicht.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return T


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
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(7200, 600, 60, 1200, 6, 300, 120).regeldaten
	_haus = Engpass.new(KernEinstellungen.new(), regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	var distanzen: Array[Array] = [[2, 3, 200], [2, 4, 120], [1, 3, 300]]
	_haus.wirtschaft_setzen(WaErloesDouble.new(ERLOES_GRUND, ERLOES_JE_SM, distanzen))
	_fracht.engpass_setzen(_haus.api())
	_sr = SrDouble.new(_fracht.api())
	var ln2: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	_register.liniennetz = LiniennetzLesesicht.aufbauen(_netz.zustand(), ln2.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T)
	for q: int in [L, 2, 3, 4]:
		_sr.bedient_melden(q, true)
	_fracht.abschluss_nach_aufruf()


func _wahl(wahl: String) -> void:
	var k: Kommando = Kommando.new()
	k.art = &"grundsatz_setzen"
	k.besitzer = BESITZER
	k.nutzdaten = {"fach": "beim_laden", "wahl": wahl}
	_haus.kommando_anwenden(k)


# Postenkennung einer Ladung wie beim Laden.
func _kennung(l: Ladung) -> int:
	return FrachtLaden.posten_kennung(l.kennung_quelle, l.kennung_zaehler)


# AC-18: P1 Welt 2 -> 3 (T + 100), P2 von Besitzer 1, Herkunft 1 -> 3 (T + 200), P3 Welt 2 -> 4 (T); je 60 TEU.
# Das Schiff fasst 120 TEU; geladen wird in der Reihenfolge der Wahl, es fahren zwei Ladungen.
func _laden(wahl: String) -> Array[int]:
	var p1: Ladung = _fracht.zustand().ladung_anlegen(2, 3, 60, 0, HAFEN, T + 100)
	var p2: Ladung = _fracht.zustand().ladung_anlegen(1, 3, 60, BESITZER, HAFEN, T + 200)
	var p3: Ladung = _fracht.zustand().ladung_anlegen(2, 4, 60, 0, HAFEN, T)
	_wahl(wahl)
	var posten: Array[Posten] = _sr.holen(HAFEN, L, Linie.Richtung.HIN, 120)
	var namen: Dictionary[int, int] = {_kennung(p1): 1, _kennung(p2): 2, _kennung(p3): 3}
	var r: Array[int] = []
	for p: Posten in posten:
		r.append(namen[p.kennung])
	return r


# AC-18, `aelteste`: früheste `warten_seit` zuerst: P3, P1.
func test_ac18_aelteste_laedt_p3_dann_p1() -> void:
	assert_array(_laden("aelteste")).is_equal([3, 1])


# AC-18, `direkt`: Direktfracht vor Umsteige-Ladung; P3 (über Hafen 3) bleibt liegen: P1, P2.
func test_ac18_direkt_laedt_p1_dann_p2() -> void:
	assert_array(_laden("direkt")).is_equal([1, 2])


# AC-18, `wertvoll`: größerer `wert_ersatz` zuerst (17 000, 12 000, 8 000): P2, P1.
func test_ac18_wertvoll_laedt_p2_dann_p1() -> void:
	assert_array(_laden("wertvoll")).is_equal([2, 1])
