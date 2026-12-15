## Prüft die Prüfung der gelieferten Ladung und die Rückgabe überzähliger Posten (Schiffe Story 018, GDD Regeln 10,
## 17, 18; AC-32 Teil 1, AC-33, AC-34). Aufbau wie in `schiffe_kai_zugewiesen_test.gd`: Linie L über die Häfen 1, 2, 3,
## `EG-Double`, `FN-Double`, echtes [SchiffeSystem]; der Kern ist nicht beteiligt.
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const SPIELER: int = 1
const L: int = 100
const T: int = 1794200000
const T_ANKUNFT: int = T + 22500
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"
const GRUND_S: int = 1200
const JE_TEU_S: int = 6


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit Liniennetz-Lesesicht und veränderlicher Laufzeit.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null
	var zeit: int = T

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return zeit


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var fracht: FrachtDouble = FrachtDouble.new()
	var engpass: EngpassDouble = EngpassDouble.new()
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var port: FehlerPort


func _welt_leser(kapazitaet: int) -> WeltLeser:
	var w: Dictionary = SchiffeFixture.welt()
	for k: Dictionary in w["schiffsklassen"]:
		if k["id"] == "1":
			k["kapazitaet"] = str(kapazitaet)
	return WeltLeser.aus_abschnitt(AbdruckHelfer.mit_abdruck(w))


func _bauen(kapazitaet: int = 120) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), _welt_leser(kapazitaet))
	a.port = FehlerPort.new(a.e)
	a.haus.fehler_port_setzen(a.port)
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2, 3]
	netz.zustand().setzen(Linie.new(L, SPIELER, haefen, 1))
	a.register.liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten,
			KeineQuelle.new(), {} as Dictionary[int, int], T)
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): LiniennetzFake.new(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.fracht,
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): a.engpass,
	}
	a.haus.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	a.haus.nach_laden_ableiten(a.register)
	a.engpass.schiffe_setzen(a.haus.api())
	return a


# Schiff K in Richtung hin, unterwegs von Hafen 1 nach Hafen 2 (Abschnitt 0), mit den Posten aus AC-25.
func _faehrt(a: Aufbau, quelle: int, hafen: int = 1, abschnitt: int = 0) -> Schiff:
	var s: Schiff = Schiff.new(quelle, SPIELER, KLASSE_K, hafen)
	s.linie = L
	s.richtung = Linie.Richtung.HIN
	s.abschnitt = abschnitt
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.t_start = T
	s.t_ankunft = T_ANKUNFT
	s.posten = [Posten.neu(1, 60, 2), Posten.neu(2, 40, 3)]
	s.reise_vergeben()
	a.haus.zustand().schiff_setzen(s)
	return s


func _ankunft(s: Schiff) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.zeit = T_ANKUNFT
	e.art = SchiffeSystem.EREIGNIS_ANKUNFT
	e.quelle = s.quelle
	e.nummer = s.reisezaehler - 1
	return e


func _kennungen(posten: Array[Posten]) -> Array[int]:
	var k: Array[int] = []
	for p: Posten in posten:
		k.append(p.kennung)
	return k


# AC-33 Fall 1: 90 TEU passen nicht in `frei` 80; alles geht zurück, E +1, Liegezeit 1200.
func test_ac33_zu_grosser_posten_geht_ganz_zurueck() -> void:
	var a: Aufbau = _bauen()
	var geliefert: Array[Posten] = [Posten.neu(9, 90, 3)]
	a.fracht.posten_setzen(2, L, Linie.Richtung.HIN, 80, geliefert)
	var s: Schiff = _faehrt(a, 1000)
	s.posten = [Posten.neu(1, 40, 3)]
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(s.ladung_teu()).is_equal(40)
	assert_int(s.t_abfahrt).is_equal(T_ANKUNFT + GRUND_S)
	assert_int(a.fracht.anzahl(&"ladung_zurueck")).is_equal(1)
	assert_int(_zurueck(a)[0].menge_teu).is_equal(90)
	assert_int(a.e.wert).is_equal(1)


# AC-33 Fall 2: 30 TEU gültig bleiben, 20 TEU mit Ausstieg 6 (nicht auf L) gehen zurück.
func test_ac33_ungueltiger_ausstieg_geht_zurueck() -> void:
	var a: Aufbau = _bauen()
	var geliefert: Array[Posten] = [Posten.neu(8, 30, 3), Posten.neu(9, 20, 6)]
	a.fracht.posten_setzen(2, L, Linie.Richtung.HIN, 80, geliefert)
	var s: Schiff = _faehrt(a, 1000)
	s.posten = [Posten.neu(1, 40, 3)]
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_array(_kennungen(s.posten)).is_equal([1, 8])
	assert_int(s.ladung_teu()).is_equal(70)
	assert_int(s.t_abfahrt).is_equal(T_ANKUNFT + GRUND_S + JE_TEU_S * 30)
	assert_int(_zurueck(a)[0].kennung).is_equal(9)
	assert_int(_zurueck(a).size()).is_equal(1)
	assert_int(a.e.wert).is_equal(1)


# AC-33 Fall 3: leer an Hafen 2, hin; Ausstiege 3, 2, 1: nur Ausstieg 3 liegt in Fahrtrichtung dahinter.
func test_ac33_haefen_nicht_in_fahrtrichtung_gehen_zurueck() -> void:
	var a: Aufbau = _bauen()
	var geliefert: Array[Posten] = [Posten.neu(7, 20, 3), Posten.neu(8, 20, 2), Posten.neu(9, 20, 1)]
	a.fracht.posten_setzen(2, L, Linie.Richtung.HIN, 120, geliefert)
	var s: Schiff = _faehrt(a, 1000)
	s.posten = []
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_array(_kennungen(s.posten)).is_equal([7])
	assert_array(_kennungen(_zurueck(a))).is_equal([8, 9])
	assert_int(a.e.wert).is_equal(1)
	assert_int(a.fracht.anzahl(&"ladung_zurueck")).is_equal(1)


# Ein passender Rest wird in gelieferter Reihenfolge weiter angenommen; ohne Rückgabe bleibt E unverändert.
func test_passende_lieferung_bleibt_ohne_fehler() -> void:
	var a: Aufbau = _bauen()
	var geliefert: Array[Posten] = [Posten.neu(7, 60, 3), Posten.neu(8, 60, 3)]
	a.fracht.posten_setzen(2, L, Linie.Richtung.HIN, 120, geliefert)
	var s: Schiff = _faehrt(a, 1000)
	s.posten = []
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(s.ladung_teu()).is_equal(120)
	assert_int(a.fracht.anzahl(&"ladung_zurueck")).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


# AC-34: Kapazität auf 100 gesunken, 110 TEU an Bord: alle bleiben, `frei` 0, keine Anfrage; nach Löschen von 60 TEU 50.
func test_ac34_gesunkene_kapazitaet_laesst_posten_an_bord() -> void:
	var a: Aufbau = _bauen(100)
	var s: Schiff = _faehrt(a, 1000)
	s.posten = [Posten.neu(1, 60, 3), Posten.neu(2, 50, 3)]
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(s.ladung_teu()).is_equal(110)
	assert_int(s.frei(100)).is_equal(0)
	assert_int(a.fracht.anzahl(&"ladung_holen")).is_equal(0)
	assert_int(a.fracht.anzahl(&"ladung_zurueck")).is_equal(0)
	var b: Aufbau = _bauen(100)
	var t: Schiff = _faehrt(b, 1001)
	t.posten = [Posten.neu(1, 60, 2), Posten.neu(2, 50, 3)]
	b.haus.ereignis_behandeln(_ankunft(t))
	assert_int(t.frei(100)).is_equal(50)
	assert_int(b.fracht.protokoll[1]["frei"] as int).is_equal(50)


# AC-32 Teil 1 (kleines Fixture): im Modus `SR` übersteigt die Summe nie `kapazitaet`, und der abgegebene Posten
# behält Kennung, Menge und Ausstiegshafen.
func test_ac32_summe_bleibt_unter_kapazitaet_und_abgabe_unveraendert() -> void:
	var a: Aufbau = _bauen()
	var folge: Array[int] = [1, 2, 3]
	a.fracht.linie_setzen(L, folge)
	a.fracht.sr_modus_setzen(true)
	var s: Schiff = _faehrt(a, 1000)
	s.posten = [Posten.neu(1, 100, 2)]
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_bool(s.ladung_teu() <= 120).is_true()
	assert_int(s.ladung_teu()).is_equal(20)
	var abgegeben: Array[Posten] = a.fracht.protokoll[0]["posten"]
	assert_int(abgegeben[0].kennung).is_equal(1)
	assert_int(abgegeben[0].menge_teu).is_equal(100)
	assert_int(abgegeben[0].ausstieg_hafen).is_equal(2)
	assert_int(a.e.wert).is_equal(0)


func _zurueck(a: Aufbau) -> Array[Posten]:
	for e: Dictionary in a.fracht.protokoll:
		if e["aufruf"] == &"ladung_zurueck":
			return e["posten"]
	return []
