## Prüft `ladung_abgeben` und die Ablieferung (Fracht Story 020: AC-31, AC-32, AC-34, AC-35, AC-38;
## TR-fracht-007, TR-fracht-008). Netz `WP`, Regeldaten `R0`, Aufrufe über das `SR-Double`, Meldungen an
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


# AC-31: Ablieferung am Zielhafen.
func test_ac31_ablieferung_meldet_einmal_entfernt_und_zaehlt() -> void:
	var l: Ladung = _fahrend(1, 3, 30, 1)
	var vorher: int = _fracht.zustand().ladungen_anzahl()
	_sr.abgeben(3, _posten(l, 3))
	assert_int(_wa.abgeliefert.size()).is_equal(1)
	var a: WaDouble.Ablieferung = _wa.abgeliefert[0]
	assert_array([a.besitzer, a.herkunft, a.ziel, a.menge]).is_equal([1, 1, 3, 30])
	assert_int(_fracht.zustand().ladungen_anzahl()).is_equal(vorher - 1)
	assert_object(_fracht.zustand().ladung_mit_kennung(l.kennung_quelle, l.kennung_zaehler)).is_null()
	assert_int(_fracht.zustand().abgeliefert_gesamt(1)).is_equal(30)
	assert_int(_fracht.zustand().abgeliefert_heute(1, 3)).is_equal(30)
	assert_int(_port.wert()).is_equal(0)


# AC-32 und AC-34: Umstieg wartet mit Besitzer; ohne Weg wird sie Welt-Ladung.
func test_ac32_umstieg_wartet_mit_besitzer_und_wird_geladen() -> void:
	_register.jetzt = T0 + 77
	var l: Ladung = _fahrend(1, 5, 30, 1)
	_sr.abgeben(3, _posten(l, 3))
	assert_int(_wa.abgeliefert.size()).is_equal(0)
	assert_int(l.hafen).is_equal(3)
	assert_int(l.besitzer).is_equal(1)
	assert_int(l.warten_seit).is_equal(T0 + 77)
	var geladen: Array[Posten] = _sr.holen(3, M, Linie.Richtung.HIN, 100)
	assert_int(geladen.size()).is_equal(1)
	assert_int(geladen[0].menge_teu).is_equal(30)


func test_ac34_ohne_weg_wird_welt_ladung_und_spaeter_abgeliefert() -> void:
	var l: Ladung = _fahrend(2, 1, 20, 2)
	_sr.abgeben(5, _posten(l, 5))
	assert_int(l.hafen).is_equal(5)
	assert_int(l.besitzer).is_equal(0)
	assert_int(l.herkunft).is_equal(5)
	assert_int(_wa.abgeliefert.size()).is_equal(0)
	var geladen: Array[Posten] = _sr.holen(5, Q, Linie.Richtung.ZURUECK, 100)
	assert_int(geladen.size()).is_equal(1)
	_sr.abgeben(1, geladen)
	assert_int(_wa.abgeliefert.size()).is_equal(1)
	var a: WaDouble.Ablieferung = _wa.abgeliefert[0]
	assert_array([a.besitzer, a.herkunft, a.ziel, a.menge]).is_equal([1, 5, 1, 20])


# AC-35 (abgeben): unbekannte Kennung zählt in F, sonst bleibt alles gleich.
func test_ac35_unbekannte_kennung_zaehlt_f_und_aendert_nichts() -> void:
	_fahrend(1, 3, 30, 1)
	var vorher: String = _stand()
	_sr.abgeben(3, [Posten.neu(FrachtLaden.posten_kennung(1, 4096), 10, 3)] as Array[Posten])
	assert_int(_port.wert()).is_equal(1)
	assert_str(_stand()).is_equal(vorher)
	assert_int(_wa.abgeliefert.size()).is_equal(0)


# Ein wartender Posten mit bekannter Kennung ist ebenfalls unbekannt auf dem Schiff.
func test_ac35_wartende_ladung_ist_kein_posten() -> void:
	var w: Ladung = _fracht.zustand().ladung_anlegen(1, 3, 10, 0, 1, T0)
	var vorher: String = _stand()
	_sr.abgeben(3, _posten(w, 3))
	assert_int(_port.wert()).is_equal(1)
	assert_str(_stand()).is_equal(vorher)


# AC-38: Ausstieg bleibt 3; nach dem gültigen Plan führt R mit Ausstieg 5.
func test_ac38_neuer_plan_gilt_beim_abgeben() -> void:
	var l: Ladung = _fahrend(1, 5, 30, 1)
	var posten: Array[Posten] = _posten(l, 3)
	_netz.zustand().linie(M).status = Linie.Status.AUFGELOEST
	_netz.zustand().setzen(Linie.new(R, 1, [3, 5] as Array[int], 1))
	_sicht_neu()
	_fracht.api().linie_aufgeloest(M)
	_fracht.api().linie_angelegt(R)
	_sr.bedient_melden(R, true)
	assert_int(posten[0].ausstieg_hafen).is_equal(3)
	_sr.abgeben(3, posten)
	assert_int(l.hafen).is_equal(3)
	assert_int(l.besitzer).is_equal(1)
	var e: Wegplan.Eintrag = _fracht.wegplan_lesen(1).erste_linie(3, 5)
	assert_int(e.linie).is_equal(R)
	assert_int(e.richtung).is_equal(Linie.Richtung.HIN)
	assert_int(e.ausstieg).is_equal(5)
	assert_int(e.linien).is_equal(1)
	assert_int(e.distanz_sm).is_equal(150)
