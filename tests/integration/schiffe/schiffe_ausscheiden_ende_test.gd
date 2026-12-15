## Prüft das Ende des Ausscheidens (Schiffe Story 024, GDD Regeln 6, 16, 19, AC-21, AC-22): ein ausscheidendes Schiff
## ist am Ende der Überführung, der Fahrt oder der Liegezeit unzugeteilt; es legt nicht an, die Ladung geht über
## `ladung_zurueck` an den Hafen, es gibt weder `kai_anfragen` noch `abfahrt_reservieren`.
## Aufbau wie in Story 019 mit echtem [SchiffeSystem], Doubles für Fracht und Engpass und einem Liniennetz-Fake.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = 100
const T: int = 1794300000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return T


## Liniennetz-Fake: zeichnet `abfahrt_reservieren` und `abfahrt_erfolgt` auf.
class ReservierFake extends "res://tests/fixtures/schiffe/liniennetz_api_fake.gd":
	var reservierungen: int = 0
	var erfolge: int = 0

	func abfahrt_erfolgt(_linie: int, _richtung: Linie.Richtung, _t_jetzt: int) -> void:
		erfolge += 1

	func abfahrt_storniert(_linie: int, _richtung: Linie.Richtung, _n: int, _t_jetzt: int) -> Array[int]:
		var leer: Array[int] = []
		return leer

	func abfahrt_reservieren(_linie: int, _richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
		reservierungen += 1
		var r: Reservierung = Reservierung.new()
		r.t_abfahrt = t_bereit
		return r


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var fracht: FrachtDouble = FrachtDouble.new()
	var engpass: EngpassDouble = EngpassDouble.new()
	var netz: ReservierFake = ReservierFake.new()
	var e: Fehlerzaehler = Fehlerzaehler.new()


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.haus.fehler_port_setzen(FehlerPort.new(a.e))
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
	a.haus.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	a.haus.nach_laden_ableiten(a.register)
	a.engpass.schiffe_setzen(a.haus.api())
	return a


func _schiff(a: Aufbau, hafen: int, abschnitt: int, richtung: Linie.Richtung, zustand: SchiffZustand.Wert) -> Schiff:
	var s: Schiff = Schiff.new(1000, SPIELER, KLASSE_K, hafen, richtung)
	s.linie = L
	s.abschnitt = abschnitt
	s.zustand = zustand
	s.planungsnummer = 3
	a.haus.zustand().schiff_setzen(s)
	return s


func _posten(kennung: int, teu: int, ausstieg: int) -> Posten:
	return Posten.neu(kennung, teu, ausstieg)


func _senken(a: Aufbau) -> void:
	var k: Kommando = Kommando.new()
	k.art = &"schiffszahl_setzen"
	k.besitzer = SPIELER
	k.zeitstempel = T
	k.nutzdaten = {"linie": L, "soll": 0}
	a.haus.kommando_anwenden(k)


func _ankunft(s: Schiff, zeit: int) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.zeit = zeit
	e.art = SchiffeSystem.EREIGNIS_ANKUNFT
	e.quelle = s.quelle
	e.nummer = s.reisezaehler - 1
	return e


func _zurueck_teu(a: Aufbau, hafen: int) -> int:
	var summe: int = 0
	for eintrag: Dictionary in a.fracht.protokoll:
		if eintrag["aufruf"] == &"ladung_zurueck" and eintrag["hafen"] == hafen:
			for p: Posten in eintrag["posten"]:
				summe += p.menge_teu
	return summe


func _unzugeteilt(s: Schiff) -> void:
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(s.linie).is_equal(Schiff.KEINE_LINIE)
	assert_bool(s.ausscheidend).is_false()
	assert_int(s.ladung_teu()).is_equal(0)


# AC-21 Teil 1: Überführung zu Hafen 1 mit Ankunft T + 6000: unzugeteilt an Hafen 1, ohne `kai_anfragen`.
func test_ac21_ueberfuehrung_endet_am_ziel_unzugeteilt() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, 3, 2, Linie.Richtung.ZURUECK, SchiffZustand.Wert.UEBERFUEHRUNG)
	s.t_ankunft = T + 6000
	s.reise_vergeben()
	_senken(a)
	assert_bool(s.ausscheidend).is_true()
	a.haus.ereignis_behandeln(_ankunft(s, T + 6000))
	_unzugeteilt(s)
	assert_int(s.hafen).is_equal(1)
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(0)
	assert_int(a.fracht.anzahl(&"ladung_zurueck")).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


# AC-21 Teil 2: Fahrt mit 60 und 40 TEU kommt an Hafen 2 an: beide Posten (100 TEU) über `ladung_zurueck` an Hafen 2,
# weder `ladung_abgeben` noch `kai_anfragen` noch `abfahrt_reservieren`, `ladung_teu` 0, unzugeteilt.
func test_ac21_fahrt_mit_ladung_gibt_alle_posten_zurueck() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, 1, 0, Linie.Richtung.HIN, SchiffZustand.Wert.FAEHRT)
	s.posten = [_posten(1, 60, 3), _posten(2, 40, 1)]
	s.t_ankunft = T + 3000
	s.reise_vergeben()
	_senken(a)
	a.haus.ereignis_behandeln(_ankunft(s, T + 3000))
	_unzugeteilt(s)
	assert_int(s.hafen).is_equal(2)
	assert_int(a.fracht.anzahl(&"ladung_zurueck")).is_equal(1)
	assert_int(_zurueck_teu(a, 2)).is_equal(100)
	assert_int(a.fracht.anzahl(&"ladung_abgeben")).is_equal(0)
	assert_int(a.engpass.anzahl(&"kai_anfragen")).is_equal(0)
	assert_int(a.netz.reservierungen).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


# AC-22: Am Kai mit Liegezeitende t + 1980 und 110 TEU, dann ausscheidend: Ende bleibt, bei t + 1980 genau ein
# `kai_freigeben`, 110 TEU über `ladung_zurueck` an Hafen 2, kein `abfahrt_reservieren`, unzugeteilt, kein weiteres Ereignis.
func test_ac22_liegezeit_ende_gibt_kai_frei_und_ladung_zurueck() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, 2, 1, Linie.Richtung.HIN, SchiffZustand.Wert.AM_KAI)
	s.t_abfahrt = T + 1980
	s.posten = [_posten(1, 70, 3), _posten(2, 40, 3)]
	a.engpass.kai_anfragen(s.quelle, 2)
	a.engpass.protokoll.clear()
	_senken(a)
	assert_int(s.t_abfahrt).is_equal(T + 1980)
	var geplant: Array[Ereignis] = a.haus.geplante_ereignisse()
	assert_int(geplant.size()).is_equal(1)
	assert_int(geplant[0].zeit).is_equal(T + 1980)
	var e: Ereignis = geplant[0]
	a.haus.ereignis_behandeln(e)
	_unzugeteilt(s)
	assert_int(a.engpass.anzahl(&"kai_freigeben")).is_equal(1)
	assert_int(a.fracht.anzahl(&"ladung_zurueck")).is_equal(1)
	assert_int(_zurueck_teu(a, 2)).is_equal(110)
	assert_int(a.netz.reservierungen).is_equal(0)
	assert_int(a.haus.geplante_ereignisse().size()).is_equal(0)
	assert_int(a.e.wert).is_equal(0)
