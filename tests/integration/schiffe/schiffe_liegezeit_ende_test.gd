## Prüft `liegezeit_ende` (Schiffe und Reisen Story 019, GDD Regeln 9 und 11, AC-24, AC-35 Zeilen 13 bis 15):
## Kai freigeben, am Zwischenhafen und Wendehafen Wartet auf Abfahrt (Ablegen über `abfahrt`), am Wendehafen Richtungswechsel und genau ein
## `abfahrt_reservieren`. Aufbau wie in Story 017: Linie L über die Häfen 1, 2, 3, `EG-Double` mit einem Kai je
## Hafen, ein Liniennetz-Fake mit einstellbarer Abfahrtszeit, echtes [SchiffeSystem]; der Kern ist nicht beteiligt.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = 100
const T: int = 1794200000
const T_ENDE: int = T + 2000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null
	var zeit: int = T_ENDE

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return zeit


## Liniennetz-Fake: liefert [member t_abfahrt] (0: die Bereitzeit) und zeichnet jeden Aufruf auf.
class ReservierFake extends "res://tests/fixtures/schiffe/liniennetz_api_fake.gd":
	var t_abfahrt: int = 0
	var aufrufe: Array[Dictionary] = []
	var erfolge: Array[int] = []

	func abfahrt_erfolgt(_linie: int, _richtung: Linie.Richtung, t_jetzt: int) -> void:
		erfolge.append(t_jetzt)

	func abfahrt_reservieren(linie: int, richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
		aufrufe.append({"linie": linie, "richtung": richtung, "t_bereit": t_bereit})
		var r: Reservierung = Reservierung.new()
		r.t_abfahrt = t_abfahrt if t_abfahrt != 0 else t_bereit
		return r


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var fracht: FrachtDouble = FrachtDouble.new()
	var engpass: EngpassDouble = EngpassDouble.new()
	var netz: ReservierFake = ReservierFake.new()
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var port: FehlerPort


func _bauen(verdrahten: bool = true) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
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
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): a.netz,
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.fracht,
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): a.engpass,
	}
	if verdrahten:
		a.haus.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	a.haus.nach_laden_ableiten(a.register)
	a.engpass.schiffe_setzen(a.haus.api())
	return a


# Schiff Am Kai an `hafen` (Abschnitt `abschnitt`), Richtung `richtung`, Liegezeitende T_ENDE; der Kai ist belegt.
func _am_kai(a: Aufbau, quelle: int, hafen: int, abschnitt: int, richtung: Linie.Richtung) -> Schiff:
	var s: Schiff = Schiff.new(quelle, SPIELER, KLASSE_K, hafen, richtung)
	s.linie = L
	s.abschnitt = abschnitt
	s.zustand = SchiffZustand.Wert.AM_KAI
	s.t_abfahrt = T_ENDE
	s.planungsnummer = 3
	a.haus.zustand().schiff_setzen(s)
	a.engpass.kai_anfragen(quelle, hafen)
	a.engpass.protokoll.clear()
	return s


func _ende(s: Schiff, zeit: int = T_ENDE) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.zeit = zeit
	e.art = SchiffeSystem.EREIGNIS_LIEGEZEIT_ENDE
	e.quelle = s.quelle
	e.nummer = s.planungsnummer
	return e


# AC-24: Wendehafen, Abfahrt später: Kai frei, Wartet auf Abfahrt mit `t_abfahrt` aus der Reservierung, kein Kai belegt.
func test_ac24_wendehafen_spaetere_abfahrt_wartet_ohne_kai() -> void:
	var a: Aufbau = _bauen()
	a.netz.t_abfahrt = T + 22800
	var s: Schiff = _am_kai(a, 1000, 3, 2, Linie.Richtung.HIN)
	a.haus.ereignis_behandeln(_ende(s))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(s.t_abfahrt).is_equal(T + 22800)
	assert_int(a.engpass.belegt(3)).is_equal(0)
	assert_int(a.engpass.anzahl(&"kai_freigeben")).is_equal(1)
	assert_int(a.netz.aufrufe.size()).is_equal(1)
	assert_int(a.e.wert).is_equal(0)


# Zeile 13: Zwischenhafen: `kai_freigeben`, Wartet auf Abfahrt mit `t_abfahrt` gleich jetzt, ohne `abfahrt_reservieren`;
# Abgelegt wird erst über `abfahrt` in Phase 30 derselben Sekunde (Entscheidung 2026-12-15, GDD Regel 11, AC-23).
func test_zwischenhafen_wartet_auf_abfahrt_in_derselben_sekunde() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _am_kai(a, 1000, 2, 1, Linie.Richtung.HIN)
	var reisezaehler: int = s.reisezaehler
	a.haus.ereignis_behandeln(_ende(s))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(a.engpass.anzahl(&"kai_freigeben")).is_equal(1)
	assert_int(a.netz.aufrufe.size()).is_equal(0)
	assert_int(s.richtung).is_equal(Linie.Richtung.HIN)
	assert_int(s.t_abfahrt).is_equal(T_ENDE)
	assert_int(s.reisezaehler).is_equal(reisezaehler)
	var liste: Array[Ereignis] = a.haus.geplante_ereignisse()
	assert_int(liste.size()).is_equal(1)
	assert_str(String(liste[0].art)).is_equal("abfahrt")
	assert_int(liste[0].zeit).is_equal(T_ENDE)
	assert_int(liste[0].nummer).is_equal(s.planungsnummer)
	assert_int(a.e.wert).is_equal(0)
	# AC-23: das `abfahrt` derselben Sekunde legt ab; die Reise ist begonnen, `ankunft` ist geplant.
	a.haus.ereignis_behandeln(liste[0])
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_start).is_equal(T_ENDE)
	assert_int(s.reisezaehler).is_equal(reisezaehler + 1)
	assert_str(String(a.haus.geplante_ereignisse()[0].art)).is_equal("ankunft")
	assert_int(a.e.wert).is_equal(0)


# Zeile 14: Wendehafen, `t_abfahrt` gleich der aktuellen Sekunde: Richtung gewechselt, Reservierung für die neue
# Richtung, Wartet auf Abfahrt; `abfahrt` derselben Sekunde legt ab und ruft genau einmal `abfahrt_erfolgt`.
func test_wendehafen_abfahrt_jetzt_wartet_und_legt_ueber_abfahrt_ab() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _am_kai(a, 1000, 3, 2, Linie.Richtung.HIN)
	a.haus.ereignis_behandeln(_ende(s))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(s.richtung).is_equal(Linie.Richtung.ZURUECK)
	assert_int(s.t_abfahrt).is_equal(T_ENDE)
	assert_int(a.netz.aufrufe.size()).is_equal(1)
	assert_int(a.netz.aufrufe[0]["richtung"] as int).is_equal(Linie.Richtung.ZURUECK)
	assert_int(a.netz.aufrufe[0]["linie"] as int).is_equal(L)
	assert_int(a.netz.aufrufe[0]["t_bereit"] as int).is_equal(T_ENDE)
	assert_int(a.netz.erfolge.size()).is_equal(0)
	a.haus.ereignis_behandeln(a.haus.geplante_ereignisse()[0])
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_start).is_equal(T_ENDE)
	assert_int(s.t_ankunft).is_greater(T_ENDE)
	assert_int(a.netz.erfolge.size()).is_equal(1)
	assert_int(a.e.wert).is_equal(0)


# Wendehafen am ersten Hafen: von zurück nach hin.
func test_wendehafen_am_ersten_hafen_wechselt_nach_hin() -> void:
	var a: Aufbau = _bauen()
	a.netz.t_abfahrt = T_ENDE + 600
	var s: Schiff = _am_kai(a, 1000, 1, 0, Linie.Richtung.ZURUECK)
	a.haus.ereignis_behandeln(_ende(s))
	assert_int(s.richtung).is_equal(Linie.Richtung.HIN)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(a.netz.aufrufe[0]["richtung"] as int).is_equal(Linie.Richtung.HIN)


# Zeile 15: Abfahrt später: Wartet auf Abfahrt, genau ein `abfahrt_reservieren`, der Kai ist frei.
func test_wendehafen_spaetere_abfahrt_belegt_keinen_kai() -> void:
	var a: Aufbau = _bauen()
	a.netz.t_abfahrt = T_ENDE + 1
	var s: Schiff = _am_kai(a, 1000, 3, 2, Linie.Richtung.HIN)
	a.haus.ereignis_behandeln(_ende(s))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(a.netz.aufrufe.size()).is_equal(1)
	assert_int(a.engpass.belegt(3)).is_equal(0)


# Ein Schiff, das ganz oder teilweise leer ablegt, ändert nichts am Ablauf (Posten bleiben, wie sie sind).
func test_leeres_schiff_wartet_auf_abfahrt() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _am_kai(a, 1000, 2, 1, Linie.Richtung.HIN)
	s.posten = []
	a.haus.ereignis_behandeln(_ende(s))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(a.e.wert).is_equal(0)


# Reihenfolge: `kai_freigeben` (Phase 20) vor `kai_anfragen` (Phase 40) derselben Sekunde; das Ankommende findet den Kai frei.
func test_freigeben_kommt_vor_anfragen_und_der_kai_ist_frei() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _am_kai(a, 1000, 2, 1, Linie.Richtung.HIN)
	var b: Schiff = Schiff.new(1001, SPIELER, KLASSE_K, 1)
	b.linie = L
	b.abschnitt = 0
	b.zustand = SchiffZustand.Wert.FAEHRT
	b.t_start = T
	b.t_ankunft = T_ENDE
	b.reise_vergeben()
	a.haus.zustand().schiff_setzen(b)
	a.haus.ereignis_behandeln(_ende(s))
	var an: Ereignis = Ereignis.new()
	an.zeit = T_ENDE
	an.art = SchiffeSystem.EREIGNIS_ANKUNFT
	an.quelle = b.quelle
	an.nummer = b.reisezaehler - 1
	a.haus.ereignis_behandeln(an)
	assert_int(b.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_str(String(a.engpass.protokoll[0]["aufruf"])).is_equal("kai_freigeben")
	assert_str(String(a.engpass.protokoll[1]["aufruf"])).is_equal("kai_anfragen")
	assert_int(a.e.wert).is_equal(0)


# Fehlaufrufe: unbekanntes Schiff, falscher Zustand, veraltete Nummer: Schiff unverändert, kein Kai freigegeben, E steigt.
func test_fehlaufrufe_lassen_das_schiff_unveraendert() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _am_kai(a, 1000, 3, 2, Linie.Richtung.HIN)
	var alt: Ereignis = _ende(s)
	alt.nummer = s.planungsnummer - 1
	a.haus.ereignis_behandeln(alt)
	var fremd: Ereignis = _ende(s)
	fremd.quelle = 4711
	a.haus.ereignis_behandeln(fremd)
	s.zustand = SchiffZustand.Wert.FAEHRT
	a.haus.ereignis_behandeln(_ende(s))
	assert_int(a.e.wert).is_equal(3)
	assert_int(a.engpass.anzahl(&"kai_freigeben")).is_equal(0)
	assert_int(a.netz.aufrufe.size()).is_equal(0)
	assert_int(s.richtung).is_equal(Linie.Richtung.HIN)


# Ohne verdrahtete Nachbarn ist `liegezeit_ende` ein Fehlaufruf.
func test_ohne_nachbarn_ist_es_ein_fehlaufruf() -> void:
	var a: Aufbau = _bauen(false)
	var s: Schiff = _am_kai(a, 1000, 3, 2, Linie.Richtung.HIN)
	a.haus.ereignis_behandeln(_ende(s))
	assert_int(a.e.wert).is_equal(1)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
