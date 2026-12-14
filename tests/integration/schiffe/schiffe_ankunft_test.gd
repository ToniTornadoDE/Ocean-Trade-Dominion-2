## Prüft das Ereignis `ankunft` und die Kai-Anfrage (Schiffe Story 016, GDD Regel 9, AC-35 Zeilen 4 bis 8, AC-37,
## AC-B1 für den Eintritt in Wartet auf Kai). Aufbau wie in Story 015: Linie L über die Häfen 1, 2, 3, `EG-Double`
## mit einem Kai je Hafen, echtes [SchiffeSystem]. Der Kern ist nicht beteiligt: das Ereignis wird in der Reihenfolge
## `quelle` direkt gegeben (die Reihenfolge im echten Lauf sichert der Kern, simulationskern/058).
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const SPIELER: int = 1
const L: int = 100
const T: int = 1794200000
const T_ANKUNFT: int = T + 22500
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit Liniennetz-Lesesicht und der Laufzeit des Tests.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return T


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var fracht: FrachtDouble = FrachtDouble.new()
	var engpass: EngpassDouble = EngpassDouble.new()
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var port: FehlerPort


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.port = FehlerPort.new(a.e)
	a.haus.fehler_port_setzen(a.port)
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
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
	return a


# Schiff in Überführung von Hafen 4 zum letzten Hafen (Richtung hin), erste Reisekennung vergeben.
func _ueberfuehrung(a: Aufbau, quelle: int) -> Schiff:
	var s: Schiff = Schiff.new(quelle, SPIELER, KLASSE_K, 4)
	s.linie = L
	s.richtung = Linie.Richtung.HIN
	s.zustand = SchiffZustand.Wert.UEBERFUEHRUNG
	s.t_start = T
	s.t_ankunft = T_ANKUNFT
	s.reise_vergeben()
	a.haus.zustand().schiff_setzen(s)
	return s


func _ankunft(s: Schiff, nummer: int = 0) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.zeit = T_ANKUNFT
	e.art = SchiffeSystem.EREIGNIS_ANKUNFT
	e.quelle = s.quelle
	e.nummer = nummer
	return e


# AC-35 Zeilen 4 und 7: Überführung, freier Kai: genau ein `kai_anfragen`, Am Kai, Hafen und Abschnitt am Ziel.
func test_ueberfuehrung_bei_freiem_kai_ist_am_kai() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _ueberfuehrung(a, 1000)
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(1)
	assert_int(a.engpass.protokoll[0]["schiff"] as int).is_equal(1000)
	assert_int(a.engpass.protokoll[0]["hafen"] as int).is_equal(3)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s.hafen).is_equal(3)
	assert_int(s.abschnitt).is_equal(2)
	assert_object(a.haus.zustand().zaehler(SPIELER)).is_null()
	assert_int(a.e.wert).is_equal(0)


# AC-35 Zeilen 5 und 8 und Story-AC 2: belegter Kai: Wartet auf Kai, der Zähler zählt ab der Ankunft.
func test_belegter_kai_wartet_und_zaehler_zaehlt_die_wartezeit() -> void:
	var a: Aufbau = _bauen()
	a.engpass.kai_anfragen(5, 3)
	var s: Schiff = _ueberfuehrung(a, 1000)
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(2)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	assert_int(s.hafen).is_equal(3)
	assert_int(s.abschnitt).is_equal(2)
	var z: WartezeitZaehler = a.haus.zustand().zaehler(SPIELER)
	assert_int(z.n).is_equal(1)
	assert_int(z.t).is_equal(T_ANKUNFT)
	assert_int(WartezeitZaehler.wartezeit_kai_s(a.haus.zustand(), SPIELER, T_ANKUNFT + 500)).is_equal(500)
	assert_int(a.e.wert).is_equal(0)


# Fährt: die Ankunft rückt den Abschnitt in Fahrtrichtung vor (Hafen 1 nach Hafen 2).
func test_faehrt_rueckt_den_abschnitt_vor() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _ueberfuehrung(a, 1000)
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.hafen = 1
	s.abschnitt = 0
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(a.engpass.protokoll[0]["hafen"] as int).is_equal(2)
	assert_int(s.hafen).is_equal(2)
	assert_int(s.abschnitt).is_equal(1)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(a.e.wert).is_equal(0)


# Story-AC 3: zwei Schiffe, ein Kai, dieselbe Sekunde: die kleinere `quelle` kommt zuerst und erhält ihn.
func test_kleinere_quelle_erhaelt_den_kai_das_andere_wartet() -> void:
	var a: Aufbau = _bauen()
	var klein: Schiff = _ueberfuehrung(a, 1000)
	var gross: Schiff = _ueberfuehrung(a, 1001)
	for s: Schiff in [klein, gross]:
		a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(klein.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(gross.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(2)
	assert_int(a.haus.zustand().zaehler(SPIELER).n).is_equal(1)
	assert_int(a.e.wert).is_equal(0)


# AC-B1 (Eintritt): lehnt der Zähler den Eintritt ab (Zeit vor `t`), meldet Schiffe genau einmal
# `FEHLER_WARTEZEIT` mit der `quelle`; E steigt um 1, der Zähler bleibt.
func test_ablehnung_des_zaehlers_meldet_einen_fehler() -> void:
	var a: Aufbau = _bauen()
	a.engpass.kai_anfragen(5, 3)
	a.haus.zustand().zaehler_setzen(SPIELER, WartezeitZaehler.neu(7, 0, T_ANKUNFT + 100))
	var s: Schiff = _ueberfuehrung(a, 1000)
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(a.e.wert).is_equal(1)
	assert_str(String(a.port.erste_art())).is_equal(String(SchiffeZuteilung.FEHLER_WARTEZEIT))
	assert_int(a.port.erster_schluessel()).is_equal(1000)
	var z: WartezeitZaehler = a.haus.zustand().zaehler(SPIELER)
	assert_int(z.summe).is_equal(7)
	assert_int(z.n).is_equal(0)
	assert_int(z.t).is_equal(T_ANKUNFT + 100)


# Eine veraltete Nummer oder ein falscher Zustand ist ein Fehlaufruf: kein Aufruf an Engpass, Zustand bleibt, E + 1.
func test_veraltete_nummer_aendert_nichts_und_zaehlt_e() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _ueberfuehrung(a, 1000)
	a.haus.ereignis_behandeln(_ankunft(s, 5))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.UEBERFUEHRUNG)
	assert_int(s.hafen).is_equal(4)
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(0)
	assert_int(a.e.wert).is_equal(1)


func test_ankunft_im_falschen_zustand_aendert_nichts_und_zaehlt_e() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _ueberfuehrung(a, 1000)
	s.zustand = SchiffZustand.Wert.AM_KAI
	a.haus.ereignis_behandeln(_ankunft(s))
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(0)
	assert_int(a.e.wert).is_equal(1)
