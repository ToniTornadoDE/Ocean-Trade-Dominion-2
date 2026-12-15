## Prüft `linie_aufgeloest` (Schiffe Story 026, GDD Regeln 16 und 19, AC-31): Reede und Warteschlange sofort
## unzugeteilt ohne Storno, Am Kai und Fahrt ausscheidend, Ladung zurück, ein `linie_bedient(L, nein)`.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = 100
const T: int = 1794095000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null
	var zeit: int = T

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return zeit


## Liniennetz-Fake: zählt Stornos und Reservierungen.
class NetzFake extends "res://tests/fixtures/schiffe/liniennetz_api_fake.gd":
	var stornos: int = 0
	var reservierungen: int = 0
	var erfolge: int = 0

	func abfahrt_storniert(_linie: int, _richtung: Linie.Richtung, _n: int, _t_jetzt: int) -> Array[int]:
		stornos += 1
		var leer: Array[int] = []
		return leer

	func abfahrt_erfolgt(_linie: int, _richtung: Linie.Richtung, _t_jetzt: int) -> void:
		erfolge += 1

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
	var netz: NetzFake = NetzFake.new()
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var s1: Schiff
	var s2: Schiff
	var s3: Schiff
	var s4: Schiff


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


func _schiff(a: Aufbau, quelle: int, zustand: SchiffZustand.Wert) -> Schiff:
	var s: Schiff = Schiff.new(quelle, SPIELER, KLASSE_K, 1, Linie.Richtung.HIN)
	s.linie = L
	s.zustand = zustand
	s.planungsnummer = 3
	a.haus.zustand().schiff_setzen(s)
	return s


# Lage aus AC-31: S1 Wartet auf Abfahrt (20 TEU, Hafen 1), S2 Wartet auf Kai, S3 Am Kai, S4 Fährt zu Hafen 2.
func _lage() -> Aufbau:
	var a: Aufbau = _bauen()
	a.engpass.kai_anfragen(3, 1)
	a.s3 = _schiff(a, 3, SchiffZustand.Wert.AM_KAI)
	a.s3.t_abfahrt = T + 3000
	a.engpass.kai_anfragen(2, 1)
	a.s2 = _schiff(a, 2, SchiffZustand.Wert.WARTET_AUF_KAI)
	WartezeitZaehler.eintritt(a.haus.zustand(), SPIELER, T - 100)
	a.s1 = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	a.s1.t_abfahrt = T + 2000
	a.s1.posten = [Posten.neu(1, 20, 2)]
	a.s4 = _schiff(a, 4, SchiffZustand.Wert.FAEHRT)
	a.s4.t_ankunft = T + 1500
	a.s4.reise_vergeben()
	a.engpass.protokoll.clear()
	return a


func _ereignis(a: Aufbau, quelle: int) -> Ereignis:
	for e: Ereignis in a.haus.geplante_ereignisse():
		if e.quelle == quelle:
			return e
	return null


# AC-31: S1 und S2 sofort unzugeteilt, kein Storno, 20 TEU an Hafen 1, altes Abfahrtsereignis tut nichts.
func test_ac31_reede_und_warteschlange_sofort_unzugeteilt_ohne_storno() -> void:
	var a: Aufbau = _lage()
	var altes: Ereignis = _ereignis(a, 1)
	a.register.zeit = T + 50
	a.haus.api().linie_aufgeloest(L)
	for s: Schiff in [a.s1, a.s2]:
		assert_int(s.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
		assert_int(s.linie).is_equal(Schiff.KEINE_LINIE)
		assert_bool(s.ausscheidend).is_false()
	assert_int(a.netz.stornos).is_equal(0)
	assert_int(a.s1.ladung_teu()).is_equal(0)
	var zurueck: Array[Dictionary] = a.fracht.protokoll.filter(
			func(x: Dictionary) -> bool: return x["aufruf"] == &"ladung_zurueck")
	assert_int(zurueck.size()).is_equal(1)
	assert_int(zurueck[0]["hafen"] as int).is_equal(1)
	a.register.zeit = T + 2000
	a.haus.ereignis_behandeln(altes)
	assert_int(a.s1.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(a.netz.erfolge).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


# AC-31 (Folge): S3 und S4 ausscheidend, S4 nach Ankunft unzugeteilt, keine Reservierung, ein `linie_bedient(L, nein)`
# nach der Rückgabe der Ladung.
func test_ac31_folge_am_kai_und_fahrt_scheiden_aus_und_linie_bedient_einmal() -> void:
	var a: Aufbau = _lage()
	a.haus.api().linie_aufgeloest(L)
	assert_bool(a.s3.ausscheidend).is_true()
	assert_bool(a.s4.ausscheidend).is_true()
	assert_int(a.s3.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(a.s4.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	var bedient: Array[int] = []
	var zurueck_index: int = -1
	for i: int in a.fracht.protokoll.size():
		var eintrag: Dictionary = a.fracht.protokoll[i]
		if eintrag["aufruf"] == &"linie_bedient":
			bedient.append(i)
			assert_int(eintrag["linie"] as int).is_equal(L)
			assert_bool(eintrag["bedient"] as bool).is_false()
		elif eintrag["aufruf"] == &"ladung_zurueck":
			zurueck_index = i
	assert_int(bedient.size()).is_equal(1)
	assert_int(zurueck_index).is_greater_equal(0)
	assert_int(bedient[0]).is_greater(zurueck_index)
	var e4: Ereignis = _ereignis(a, 4)
	a.register.zeit = T + 1500
	a.haus.ereignis_behandeln(e4)
	assert_int(a.s4.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(a.s4.hafen).is_equal(2)
	a.register.zeit = T + 3000
	a.haus.ereignis_behandeln(_ereignis(a, 3))
	assert_int(a.s3.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(a.netz.reservierungen).is_equal(0)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(1)
	assert_int(a.e.wert).is_equal(0)


# Kai-Warteschlange: `kai_verlassen` genau einmal für S2, der Zähler `wartezeit_kai_s` ist fortgeschrieben.
func test_kai_warteschlange_ruft_kai_verlassen_einmal_und_schreibt_zaehler_fort() -> void:
	var a: Aufbau = _lage()
	a.register.zeit = T + 400
	a.haus.api().linie_aufgeloest(L)
	assert_int(a.engpass.anzahl(&"kai_verlassen")).is_equal(1)
	assert_int(a.engpass.protokoll[0]["schiff"] as int).is_equal(2)
	var z: WartezeitZaehler = a.haus.zustand().zaehler(SPIELER)
	assert_int(z.n).is_equal(0)
	assert_int(z.summe).is_equal(500)


# Ohne zugeteilte Schiffe kein `linie_bedient`; ohne Verdrahtung ein Fehlaufruf.
func test_ohne_zugeteilte_schiffe_kein_linie_bedient() -> void:
	var a: Aufbau = _bauen()
	a.haus.api().linie_aufgeloest(L)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(0)
	var haus: SchiffeSystem = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	var e: Fehlerzaehler = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(e))
	haus.api().linie_aufgeloest(L)
	assert_int(e.wert).is_equal(1)
