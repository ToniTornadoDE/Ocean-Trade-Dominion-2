## Prüft `ladung_zurueck` und `warten_seit` (Fracht Story 021: AC-33, AC-35 zurück, AC-76; TR-fracht-007). Netz `WP`, Regeldaten `R0`, Aufrufe über das `SR-Double`, Meldungen an
## das `WA-Double`. Linien in Anlegereihenfolge: L = 1 (Besitzer 1, [1, 2, 3]), Q = 2, M = 3, N = 4 (Besitzer 2).
extends GdUnitTestSuite

const T0: int = 1794096000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const L: int = 1
const Q: int = 2
const M: int = 3
const R: int = 5

# Ein Callable hält sein RefCounted-Ziel nicht am Leben: der Test behält den Stub.
var _stub: ZwStub = ZwStub.new()
var _netz: Liniennetz
var _register: Register
var _fracht: Fracht
var _sr: SrDouble
var _wa: WaDouble
var _port: FehlerPort


## Umlaufquelle ohne Wert: der Wegplan braucht keinen Bedarf.
class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit der aktuellen Liniennetz-Sicht; die Laufzeit lässt sich setzen.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null
	var jetzt: int = T0

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return jetzt


func before_test() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	_netz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	var defs: Array[NetzWp.LinienDef] = NetzWp.linien()
	for i: int in defs.size():
		_netz.zustand().setzen(Linie.new(i + 1, defs[i].besitzer, defs[i].haefen, 1))
	_register = Register.new()
	_fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	_port = FehlerPort.new()
	_fracht.fehler_port_setzen(_port)
	_wa = WaDouble.new()
	_fracht.wirtschaft_setzen(_wa)
	_fracht.zufall_setzen(_stub.zufall_wert)
	_fracht.welt_setzen(WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	_fracht.startzustand_anlegen(Gruendung.new(), _register)
	_sr = SrDouble.new(_fracht.api())
	_sicht_neu()
	for q: int in [L, Q, M, 4]:
		_sr.bedient_melden(q, true)
	_fracht.abschluss_nach_aufruf()


func _sicht_neu() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	_register.liniennetz = LiniennetzLesesicht.aufbauen(_netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T0)


# Ladung auf einem Schiff (hafen 0) und ihr Posten mit dem Ausstieg `ausstieg`.
func _fahrend(herkunft: int, ziel: int, menge: int, besitzer: int) -> Ladung:
	return _fracht.zustand().ladung_anlegen(herkunft, ziel, menge, besitzer, 0, T0 - 500)


func _posten(l: Ladung, ausstieg: int) -> Array[Posten]:
	return [Posten.neu(FrachtLaden.posten_kennung(l.kennung_quelle, l.kennung_zaehler), l.menge, ausstieg)] as Array[Posten]


# Zustand als Text: alle Ladungen, Zähler und abgelieferte TEU.
func _stand() -> String:
	var teile: PackedStringArray = []
	for l: Ladung in _fracht.zustand().ladungen():
		teile.append("%d/%d h%d z%d m%d b%d p%d w%d l%d" % [l.kennung_quelle, l.kennung_zaehler, l.herkunft,
				l.ziel, l.menge, l.besitzer, l.hafen, l.warten_seit, l.lade_hafen])
	for b: int in [0, 1, 2]:
		teile.append("a%d=%d" % [b, _fracht.zustand().abgeliefert_gesamt(b)])
	return "\n".join(teile)


# AC-33: Posten für Ziel 3 kommt an Hafen 2 zurück: wartet mit Besitzer 1; über Hafen 3 abgeliefert.
func test_ac33_zurueck_an_fremdem_hafen_wartet_mit_besitzer() -> void:
	_register.jetzt = T0 + 40
	var l: Ladung = _fahrend(1, 3, 30, 1)
	_sr.zurueck(2, _posten(l, 3))
	assert_int(l.hafen).is_equal(2)
	assert_int(l.besitzer).is_equal(1)
	assert_int(l.warten_seit).is_equal(T0 + 40)
	assert_int(_wa.abgeliefert.size()).is_equal(0)


func test_ac33_zurueck_am_ziel_ist_abgeliefert_wie_ac31() -> void:
	var l: Ladung = _fahrend(1, 3, 30, 1)
	_sr.zurueck(3, _posten(l, 3))
	assert_int(_wa.abgeliefert.size()).is_equal(1)
	var a: WaDouble.Ablieferung = _wa.abgeliefert[0]
	assert_array([a.besitzer, a.herkunft, a.ziel, a.menge]).is_equal([1, 1, 3, 30])
	assert_object(_fracht.zustand().ladung_mit_kennung(l.kennung_quelle, l.kennung_zaehler)).is_null()
	assert_int(_fracht.zustand().abgeliefert_gesamt(1)).is_equal(30)
	assert_int(_port.wert()).is_equal(0)


# AC-35 (zurück): unbekannte Kennung zählt F von 1 auf 2, sonst bleibt alles gleich.
func test_ac35_zurueck_unbekannte_kennung_zaehlt_f() -> void:
	_fahrend(1, 3, 30, 1)
	_sr.abgeben(3, [Posten.neu(FrachtLaden.posten_kennung(1, 4096), 10, 3)] as Array[Posten])
	assert_int(_port.wert()).is_equal(1)
	var vorher: String = _stand()
	_sr.zurueck(3, [Posten.neu(FrachtLaden.posten_kennung(1, 4096), 10, 3)] as Array[Posten])
	assert_int(_port.wert()).is_equal(2)
	assert_str(_stand()).is_equal(vorher)
	assert_int(_wa.abgeliefert.size()).is_equal(0)


# AC-76: Rückgabe am Ladehafen behält warten_seit; an anderem Hafen gilt jetzt.
func _welt_ladungen() -> Array[Ladung]:
	var z: FrachtZustand = _fracht.zustand()
	return [z.ladung_anlegen(1, 3, 30, 0, 1, T0 - 500), z.ladung_anlegen(1, 3, 20, 0, 1, T0 - 100)] as Array[Ladung]


func test_ac76_zurueck_am_lade_hafen_behaelt_warten_seit_und_laedt_zuerst() -> void:
	var ladungen: Array[Ladung] = _welt_ladungen()
	_register.jetzt = T0
	var geladen: Array[Posten] = _sr.holen(1, L, Linie.Richtung.HIN, 30)
	assert_int(geladen.size()).is_equal(1)
	assert_int(geladen[0].kennung).is_equal(FrachtLaden.posten_kennung(ladungen[0].kennung_quelle,
			ladungen[0].kennung_zaehler))
	assert_int(ladungen[0].lade_hafen).is_equal(1)
	_register.jetzt = T0 + 600
	_sr.zurueck(1, geladen)
	assert_int(ladungen[0].hafen).is_equal(1)
	assert_int(ladungen[0].besitzer).is_equal(1)
	assert_int(ladungen[0].warten_seit).is_equal(T0 - 500)
	assert_int(ladungen[0].lade_hafen).is_equal(0)
	var wieder: Array[Posten] = _sr.holen(1, L, Linie.Richtung.HIN, 30)
	assert_int(wieder.size()).is_equal(1)
	assert_int(wieder[0].kennung).is_equal(geladen[0].kennung)


func test_ac76_zurueck_an_anderem_hafen_setzt_jetzt() -> void:
	var ladungen: Array[Ladung] = _welt_ladungen()
	_register.jetzt = T0
	var geladen: Array[Posten] = _sr.holen(1, L, Linie.Richtung.HIN, 30)
	_register.jetzt = T0 + 600
	_sr.zurueck(2, geladen)
	assert_int(ladungen[0].hafen).is_equal(2)
	assert_int(ladungen[0].warten_seit).is_equal(T0 + 600)
