## Prüft `ladung_holen`: Kandidaten und Ordnung (Fracht Story 018: AC-28, AC-30, AC-40; TR-fracht-007).
## Netz `WP`, Regeldaten `R0`, Aufrufe über das `SR-Double`. Linien in Anlegereihenfolge:
## L = 1 (Besitzer 1, [1, 2, 3]), Q = 2, M = 3, N = 4 (Besitzer 2).
extends GdUnitTestSuite

const T0: int = 1794096000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const L: int = 1
const Q: int = 2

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


## Register mit der aktuellen Liniennetz-Sicht.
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
	for q: int in [L, Q, 3, 4]:
		_sr.bedient_melden(q, true)
	_fracht.abschluss_nach_aufruf()


func _sicht_neu() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	_register.liniennetz = LiniennetzLesesicht.aufbauen(_netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T0)


# Kennung eines Postens: Ursprungshafen in den oberen, Zähler in den unteren 32 Bit.
func _kennung(quelle: int, zaehler: int) -> int:
	return (quelle << 32) | zaehler


# Wartende Ladung mit fester Kennung (Hafen 1, zaehler): der Zähler wird vorher gesetzt.
func _ladung(zaehler: int, ziel: int, menge: int, besitzer: int, warten_seit: int) -> Ladung:
	_fracht.zustand().kennungszaehler_setzen(1, zaehler)
	return _fracht.zustand().ladung_anlegen(1, ziel, menge, besitzer, 1, warten_seit)


# Zustand als Text: alle Ladungen, Zähler und Index n von Hafen 1 bis 6.
func _stand() -> String:
	var teile: PackedStringArray = []
	for l: Ladung in _fracht.zustand().ladungen():
		teile.append("%d/%d h%d z%d m%d b%d p%d w%d l%d" % [l.kennung_quelle, l.kennung_zaehler, l.herkunft,
				l.ziel, l.menge, l.besitzer, l.hafen, l.warten_seit, l.lade_hafen])
	for h: int in range(1, 7):
		teile.append("z%d=%d n%d=%d" % [h, _fracht.zustand().naechster_kennungszaehler(h), h,
				_fracht.zustand().index_n(h)])
	return "\n".join(teile)


# AC-28: Tabelle A bis E, Kennungszähler von Hafen 1 bei 7.
func test_ac28_holen_laedt_a_ganz_und_teilt_b() -> void:
	var d: Ladung = _ladung(0, 3, 30, 2, T0 - 2000)
	var c: Ladung = _ladung(1, 5, 20, 0, T0 - 1000)
	var a: Ladung = _ladung(2, 3, 30, 0, T0 - 500)
	var b: Ladung = _ladung(3, 2, 40, 0, T0 - 500)
	var e: Ladung = _ladung(4, 3, 10, 0, T0 - 100)
	_fracht.zustand().kennungszaehler_setzen(1, 7)
	var n_vorher: int = _fracht.zustand().index_n(1)

	var posten: Array[Posten] = _sr.holen(1, L, Linie.Richtung.HIN, 50)

	assert_int(posten.size()).is_equal(2)
	assert_int(posten[0].kennung).is_equal(_kennung(1, 2))
	assert_int(posten[0].menge_teu).is_equal(30)
	assert_int(posten[0].ausstieg_hafen).is_equal(3)
	assert_int(posten[1].kennung).is_equal(_kennung(1, 7))
	assert_int(posten[1].menge_teu).is_equal(20)
	assert_int(posten[1].ausstieg_hafen).is_equal(2)
	assert_int(a.besitzer).is_equal(1)
	assert_int(a.hafen).is_equal(0)
	assert_int(a.lade_hafen).is_equal(1)
	assert_int(b.menge).is_equal(20)
	assert_int(b.besitzer).is_equal(0)
	assert_int(b.hafen).is_equal(1)
	assert_int(b.warten_seit).is_equal(T0 - 500)
	var fahrend: Ladung = _fracht.zustand().ladung_mit_kennung(1, 7)
	assert_object(fahrend).is_not_null()
	assert_int(fahrend.menge).is_equal(20)
	assert_int(fahrend.besitzer).is_equal(1)
	assert_int(fahrend.hafen).is_equal(0)
	assert_int(fahrend.warten_seit).is_equal(T0 - 500)
	assert_int(fahrend.lade_hafen).is_equal(1)
	assert_int(fahrend.ziel).is_equal(2)
	for unveraendert: Ladung in [c, d, e]:
		assert_int(unveraendert.hafen).is_equal(1)
		assert_int(unveraendert.lade_hafen).is_equal(0)
	assert_int(c.besitzer).is_equal(0)
	assert_int(d.besitzer).is_equal(2)
	assert_int(e.besitzer).is_equal(0)
	assert_int(e.menge).is_equal(10)
	assert_int(_fracht.zustand().naechster_kennungszaehler(1)).is_equal(8)
	assert_int(_fracht.zustand().index_n(1)).is_equal(n_vorher)


# AC-30: frei 0, unbekannte Linie und aufgelöste Linie liefern leer und ändern nichts.
func test_ac30_frei_null_unbekannte_und_aufgeloeste_linie_liefern_leer() -> void:
	_ladung(2, 3, 30, 0, T0 - 500)
	var vorher: String = _stand()
	assert_int(_sr.holen(1, L, Linie.Richtung.HIN, 0).size()).is_equal(0)
	assert_int(_sr.holen(1, 99, Linie.Richtung.HIN, 50).size()).is_equal(0)
	_netz.zustand().linie(L).status = Linie.Status.AUFGELOEST
	_sicht_neu()
	_fracht.api().linie_aufgeloest(L)
	assert_int(_sr.holen(1, L, Linie.Richtung.HIN, 50).size()).is_equal(0)
	assert_str(_stand()).is_equal(vorher)


# Zusatz: eine andere Richtung oder Linie nimmt die Ladung nicht mit; Ladung nach 5 gehört zu Q.
func test_holen_in_falscher_richtung_laedt_nichts() -> void:
	_ladung(2, 3, 30, 0, T0 - 500)
	var vorher: String = _stand()
	assert_int(_sr.holen(1, L, Linie.Richtung.ZURUECK, 50).size()).is_equal(0)
	assert_str(_stand()).is_equal(vorher)


# AC-40: gleiche warten_seit, Kennungen (Hafen 2, 4) und (Hafen 2, 6): ein Teil von (2, 4) fährt zuerst.
func test_ac40_gleiche_wartezeit_kleinere_kennung_faehrt_zuerst() -> void:
	_fracht.zustand().kennungszaehler_setzen(2, 4)
	var vier: Ladung = _fracht.zustand().ladung_anlegen(2, 3, 30, 0, 2, T0 - 500)
	_fracht.zustand().kennungszaehler_setzen(2, 6)
	var sechs: Ladung = _fracht.zustand().ladung_anlegen(2, 3, 30, 0, 2, T0 - 500)

	var posten: Array[Posten] = _sr.holen(2, L, Linie.Richtung.HIN, 10)

	assert_int(posten.size()).is_equal(1)
	assert_int(posten[0].menge_teu).is_equal(10)
	assert_int(vier.menge).is_equal(20)
	assert_int(sechs.menge).is_equal(30)
	assert_int(sechs.besitzer).is_equal(0)
	var teil: Ladung = _fracht.zustand().ladung_mit_kennung(2, 7)
	assert_int(posten[0].kennung).is_equal(_kennung(2, 7))
	assert_int(teil.besitzer).is_equal(1)
	assert_int(teil.herkunft).is_equal(2)
