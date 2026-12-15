## Prüft die Umsteige-Bremse mit dem echten [Fracht] und der echten [EngpassApi] (Engpass Story 029; GDD
## Regeln 10 bis 12, AC-21, AC-24, TR-engpass-004). EG-Netz: X = [1, 2], Y = [2, 3], Z = [3, 4], alle von
## Besitzer 1. Fracht ruft `lade_regeln` über die API und bremst mit der eigenen Lesesicht der wartenden
## Ladung; die Bremse speichert nichts, jedes `ladung_holen` prüft die aktuelle Kette.
extends GdUnitTestSuite

const T: int = 1794096000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const X: int = 1
const Y: int = 2
const Z: int = 3
const BESITZER: int = 1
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


## Quelle der Engpass-Lesesicht: wartende Ladung von b aus der Lesesicht von Fracht (ADR-0005 §8).
class FrachtQuelle extends EngpassPaarSicht.Quelle:
	var fracht: Fracht = null

	func wartend_b(besitzer: int, hafen: int) -> int:
		return fracht.lesesicht_aufbauen(T).wartend_besitzer(hafen, besitzer)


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
	_netz.zustand().setzen(Linie.new(X, BESITZER, [1, 2] as Array[int], 1))
	_netz.zustand().setzen(Linie.new(Y, BESITZER, [2, 3] as Array[int], 1))
	_netz.zustand().setzen(Linie.new(Z, BESITZER, [3, 4] as Array[int], 1))
	_register = Register.new()
	_fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	_fracht.zufall_setzen(_stub.zufall_wert)
	_fracht.welt_setzen(WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	_fracht.startzustand_anlegen(Gruendung.new(), _register)
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(7200, 600, 60, 1200, 6, 300, 120).regeldaten
	_haus = Engpass.new(KernEinstellungen.new(), regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	var distanzen: Array[Array] = [[2, 3, 200], [2, 4, 120], [1, 3, 300]]
	_haus.wirtschaft_setzen(WaErloesDouble.new(ERLOES_GRUND, ERLOES_JE_SM, distanzen))
	var quelle: FrachtQuelle = FrachtQuelle.new()
	quelle.fracht = _fracht
	_haus.sicht_quelle_setzen(quelle)
	_fracht.engpass_setzen(_haus.api())
	_sr = SrDouble.new(_fracht.api())
	_liniennetz_melden()
	for q: int in [X, Y, Z]:
		_sr.bedient_melden(q, true)
	_fracht.abschluss_nach_aufruf()


# Liniennetz-Sicht des Registers neu aufbauen (nach Änderung des Netzes).
func _liniennetz_melden() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	_register.liniennetz = LiniennetzLesesicht.aufbauen(_netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T)


# Postenkennung einer Ladung wie beim Laden.
func _kennung(l: Ladung) -> int:
	return FrachtLaden.posten_kennung(l.kennung_quelle, l.kennung_zaehler)


# AC-21: X-Schiff an Hafen 1 Richtung 2, frei 120; Welt-Ladung 1->4 (60), 1->3 (30), 1->2 (30), alt zu neu.
# [param w2] und [param w3] sind die TEU von Besitzer 1 an Hafen 2 und 3; dazu 700 Welt-Ladung an Hafen 2
# und 700 TEU von Besitzer 2 an Hafen 3, die nicht zählen. Gibt die Ziele der geladenen Posten zurück.
func _laden(w2: int, w3: int) -> Array[int]:
	var z: FrachtZustand = _fracht.zustand()
	var a: Ladung = z.ladung_anlegen(1, 4, 60, 0, 1, T)
	var b: Ladung = z.ladung_anlegen(1, 3, 30, 0, 1, T + 1)
	var c: Ladung = z.ladung_anlegen(1, 2, 30, 0, 1, T + 2)
	if w2 > 0:
		z.ladung_anlegen(2, 4, w2, BESITZER, 2, T)
	if w3 > 0:
		z.ladung_anlegen(3, 1, w3, BESITZER, 3, T)
	z.ladung_anlegen(1, 4, 700, 0, 2, T)
	z.ladung_anlegen(4, 1, 700, 2, 3, T)
	var posten: Array[Posten] = _sr.holen(1, X, Linie.Richtung.HIN, 120)
	var namen: Dictionary[int, int] = {_kennung(a): 4, _kennung(b): 3, _kennung(c): 2}
	var r: Array[int] = []
	for p: Posten in posten:
		r.append(namen[p.kennung])
	return r


# AC-21, Zeile 1: w(2) = w(3) = 599: keine Bremse, es lädt 1->4, 1->3, 1->2.
func test_ac21_599_599_laedt_alle_drei() -> void:
	assert_array(_laden(599, 599)).is_equal([4, 3, 2])


# AC-21, Zeile 2: w(2) = 600: 1->4 und 1->3 (Umstieg an Hafen 2) bleiben liegen, nur 1->2 lädt.
func test_ac21_600_0_laedt_nur_1_nach_2() -> void:
	assert_array(_laden(600, 0)).is_equal([2])


# AC-21, Zeile 3: w(3) = 600 bremst nur 1->4 (Umstieg an 2 und 3): 1->3, 1->2.
func test_ac21_0_600_laedt_1_nach_3_und_1_nach_2() -> void:
	assert_array(_laden(0, 600)).is_equal([3, 2])


# AC-24: 600 TEU von b kommen über `ladung_zurueck` an Hafen 2; Welt-Ladung 1->4 bleibt liegen.
# Die Bremse speichert nichts: Fällt Hafen 2 aus dem Wegplan (neue Linie W = [1, 3]), lädt sie sofort.
func test_ac24_zurueck_bremst_bis_der_weg_hafen_2_meidet() -> void:
	var z: FrachtZustand = _fracht.zustand()
	var eigene: Ladung = z.ladung_anlegen(2, 4, 600, BESITZER, 2, T)
	var fahrend: Array[Posten] = _sr.holen(2, Y, Linie.Richtung.HIN, 600)
	assert_int(fahrend.size()).is_equal(1)
	_sr.zurueck(2, fahrend)
	assert_int(eigene.menge).is_equal(600)
	var welt: Ladung = z.ladung_anlegen(1, 4, 60, 0, 1, T)
	assert_int(_sr.holen(1, X, Linie.Richtung.HIN, 120).size()).is_equal(0)
	assert_int(welt.hafen).is_equal(1)
	var sicht: EngpassBesitzerSicht = _haus.besitzer_sicht(BESITZER)
	var gefunden: bool = false
	for e: EngpassBesitzerSicht.Eintrag in sicht.engpaesse:
		if e.hafen == 2:
			gefunden = e.gruende.has(EngpassBesitzerSicht.Grund.UMSTIEG)
	assert_bool(gefunden).is_true()
	_netz.zustand().setzen(Linie.new(4, BESITZER, [1, 3] as Array[int], 1))
	_liniennetz_melden()
	_sr.bedient_melden(4, true)
	var danach: Array[Posten] = _sr.holen(1, 4, Linie.Richtung.HIN, 120)
	assert_int(danach.size()).is_equal(1)
	assert_int(danach[0].menge_teu).is_equal(60)
