## `startladung` (Fracht Story 033, GDD Regel 16, AC-77, TR-fracht-013): Fracht legt im Startzustand eine fahrende Ladung an
## und liefert ihren Posten. Welt `FN-Welt12`, Regeldaten `R0`, Zufall über den `ZW-Stub`, Ablieferung an das `WA-Double`.
extends GdUnitTestSuite

const T0: int = 1794096000
const BESITZER: int = 1
const HAFEN: int = 1
const ZIEL: int = 2
const MENGE: int = 120

# Ein Callable hält sein RefCounted-Ziel nicht am Leben: der Test behält den Stub.
var _stub: ZwStub = null
var _port: FehlerPort = null
var _wa: WaDouble = null
var _fracht: Fracht = null


func before_test() -> void:
	_stub = ZwStub.new()
	_port = FehlerPort.new()
	_wa = WaDouble.new()
	_fracht = _neu()


func _neu() -> Fracht:
	var register: FrachtRegister = FrachtRegister.new()
	register.zeit = T0
	var f: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	f.fehler_port_setzen(_port)
	f.wirtschaft_setzen(_wa)
	f.zufall_setzen(_stub.zufall_wert)
	f.startzustand_anlegen(Gruendung.new(), register)
	return f


func _wartende_teu(f: Fracht) -> int:
	var teu: int = 0
	for l: Ladung in f.zustand().wartende():
		teu += l.menge
	return teu


func _plan(f: Fracht) -> Array:
	return f.geplante_ereignisse().map(func(e: Ereignis) -> Array: return [e.art, e.quelle, e.zeit])


# AC-77 (a)
func test_es_entsteht_genau_eine_fahrende_ladung_mit_posten() -> void:
	var zaehler: int = _fracht.zustand().naechster_kennungszaehler(HAFEN)

	var p: Posten = _fracht.api().startladung(BESITZER, HAFEN, ZIEL, MENGE)

	assert_int(_fracht.zustand().ladungen_anzahl()).is_equal(1)
	var l: Ladung = _fracht.zustand().ladungen()[0]
	assert_array([l.kennung_quelle, l.kennung_zaehler, l.herkunft, l.lade_hafen, l.ziel, l.menge, l.besitzer, l.hafen,
			l.warten_seit]).is_equal([HAFEN, zaehler, HAFEN, HAFEN, ZIEL, MENGE, BESITZER, 0, T0])
	assert_array([p.kennung, p.menge_teu, p.ausstieg_hafen]).is_equal(
			[FrachtLaden.posten_kennung(HAFEN, zaehler), MENGE, ZIEL])
	assert_int(_fracht.zustand().naechster_kennungszaehler(HAFEN)).is_equal(zaehler + 1)
	assert_int(_port.wert()).is_equal(0)


# AC-77 (b)
func test_deckel_zufall_und_plan_bleiben_unberuehrt() -> void:
	var ohne: Fracht = _neu()
	_stub.protokoll.clear()

	_fracht.api().startladung(BESITZER, HAFEN, ZIEL, MENGE)

	assert_int(_wartende_teu(_fracht)).is_equal(0)
	assert_int(_stub.protokoll.size()).is_equal(0)
	assert_array(_plan(_fracht)).is_equal(_plan(ohne))
	assert_int(_fracht.zustand().index_n(HAFEN)).is_equal(ohne.zustand().index_n(HAFEN))


# AC-77 (c)
func test_die_abgabe_am_ziel_meldet_genau_eine_ablieferung() -> void:
	var p: Posten = _fracht.api().startladung(BESITZER, HAFEN, ZIEL, MENGE)
	_fracht.api().ladung_abgeben(ZIEL, [p] as Array[Posten])
	assert_int(_wa.abgeliefert.size()).is_equal(1)
	var a: WaDouble.Ablieferung = _wa.abgeliefert[0]
	assert_array([a.besitzer, a.herkunft, a.ziel, a.menge]).is_equal([BESITZER, HAFEN, ZIEL, MENGE])
	assert_int(_fracht.zustand().ladungen_anzahl()).is_equal(0)
	assert_int(_port.wert()).is_equal(0)


# AC-77 (c): ohne Menge kein Posten, keine Kennung verbraucht.
func test_menge_null_legt_nichts_an() -> void:
	var zaehler: int = _fracht.zustand().naechster_kennungszaehler(HAFEN)
	assert_object(_fracht.api().startladung(BESITZER, HAFEN, ZIEL, 0)).is_null()
	assert_int(_fracht.zustand().ladungen_anzahl()).is_equal(0)
	assert_int(_fracht.zustand().naechster_kennungszaehler(HAFEN)).is_equal(zaehler)
	assert_int(_port.wert()).is_equal(0)


# Die Ladung ist eine gewöhnliche: Sie übersteht Schreiben und Lesen des Abschnitts.
func test_die_startladung_uebersteht_den_abschnitt() -> void:
	_fracht.api().startladung(BESITZER, HAFEN, ZIEL, MENGE)
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	_fracht.abschnitt_schreiben(s)
	var gelesen: Fracht = _neu()
	assert_bool(gelesen.abschnitt_lesen(AbschnittLeser.new(s.werte()), Fracht.VERSION)).is_true()
	var l: Ladung = gelesen.zustand().ladungen()[0]
	assert_array([l.herkunft, l.lade_hafen, l.ziel, l.menge, l.besitzer, l.hafen, l.warten_seit]).is_equal(
			[HAFEN, HAFEN, ZIEL, MENGE, BESITZER, 0, T0])
