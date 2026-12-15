## Prüft das Ausscheiden und Zurückholen (Schiffe Story 023, GDD Regeln 4 und 6, AC-18 Teil 2, AC-19, AC-20):
## Schiffe Am Kai, in Überführung und in Fahrt behalten beim Senken ihren Zustand und werden `ausscheidend`; sie zählen nicht
## in `schiffe_zugeteilt`. Beim Erhöhen holt das System sie zuerst zurück, ohne die `planungsnummer` zu ändern.
## Aufbau wie in Story 022 mit einem Liniennetz-Fake, der Reservierungen und Erfolge aufzeichnet.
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


## Liniennetz-Fake: zeichnet Reservierungen, Erfolge und Stornos auf.
class ReservierFake extends "res://tests/fixtures/schiffe/liniennetz_api_fake.gd":
	var t_reserviert: int = 0
	var reservierungen: Array[Dictionary] = []
	var erfolge: Array[Dictionary] = []

	func abfahrt_erfolgt(linie: int, richtung: Linie.Richtung, t_jetzt: int) -> void:
		erfolge.append({"linie": linie, "richtung": richtung, "t": t_jetzt})

	var stornos: Array[Dictionary] = []

	func abfahrt_storniert(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]:
		stornos.append({"linie": linie, "richtung": richtung, "n": n, "t": t_jetzt})
		var leer: Array[int] = []
		return leer

	func abfahrt_reservieren(linie: int, richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
		reservierungen.append({"linie": linie, "richtung": richtung, "t_bereit": t_bereit})
		var r: Reservierung = Reservierung.new()
		r.t_abfahrt = t_reserviert if t_reserviert != 0 else t_bereit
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
	assert_bool(ln.ok()).is_true()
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


func _schiff(a: Aufbau, quelle: int, zustand: SchiffZustand.Wert, t_abfahrt: int = Linie.KEINE) -> Schiff:
	var s: Schiff = Schiff.new(quelle, SPIELER, KLASSE_K, 1, Linie.Richtung.HIN)
	s.linie = L
	s.zustand = zustand
	s.t_abfahrt = t_abfahrt
	s.planungsnummer = 3
	a.haus.zustand().schiff_setzen(s)
	return s


func _setzen(a: Aufbau, soll: int) -> void:
	var k: Kommando = Kommando.new()
	k.art = &"schiffszahl_setzen"
	k.besitzer = SPIELER
	k.zeitstempel = T
	k.nutzdaten = {"linie": L, "soll": soll}
	a.haus.kommando_anwenden(k)


func _ende(s: Schiff) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.zeit = s.t_abfahrt
	e.art = SchiffeSystem.EREIGNIS_LIEGEZEIT_ENDE
	e.quelle = s.quelle
	e.nummer = s.planungsnummer
	return e


func _zugeteilt(a: Aufbau) -> int:
	return SchiffszahlPruefung.zugeteilt(a.haus.zustand(), L)


# AC-18 Teil 2: Aufgebot aus AC-17, `soll` 0: S1, S2, S3, S7 behalten den Zustand und sind ausscheidend, S4 bis S6 unzugeteilt,
# `schiffe_zugeteilt` 0, genau ein `linie_bedient(L, nein)`.
func test_ac18_senken_auf_null_markiert_ausscheidende_und_ruft_linie_bedient_einmal() -> void:
	var a: Aufbau = _bauen()
	var s1: Schiff = _schiff(a, 1, SchiffZustand.Wert.FAEHRT)
	var s2: Schiff = _schiff(a, 2, SchiffZustand.Wert.UEBERFUEHRUNG)
	var s3: Schiff = _schiff(a, 3, SchiffZustand.Wert.AM_KAI, T + 500)
	a.engpass.kai_anfragen(3, 1)
	var s4: Schiff = _schiff(a, 4, SchiffZustand.Wert.WARTET_AUF_KAI)
	a.engpass.kai_anfragen(4, 1)
	WartezeitZaehler.eintritt(a.haus.zustand(), SPIELER, T - 100)
	var s5: Schiff = _schiff(a, 5, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T + 43200)
	var s6: Schiff = _schiff(a, 6, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T + 21600)
	var s7: Schiff = _schiff(a, 7, SchiffZustand.Wert.FAEHRT)
	var zustaende: Array[int] = [s1.zustand, s2.zustand, s3.zustand, s7.zustand]
	var nummern: Array[int] = [s1.planungsnummer, s2.planungsnummer, s3.planungsnummer, s7.planungsnummer]
	_setzen(a, 0)
	var rest: Array[Schiff] = [s1, s2, s3, s7]
	for i: int in rest.size():
		assert_bool(rest[i].ausscheidend).is_true()
		assert_int(rest[i].zustand).is_equal(zustaende[i])
		assert_int(rest[i].planungsnummer).is_equal(nummern[i])
		assert_int(rest[i].linie).is_equal(L)
	for s: Schiff in [s4, s5, s6]:
		assert_int(s.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
		assert_bool(s.ausscheidend).is_false()
	assert_int(_zugeteilt(a)).is_equal(0)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(1)
	assert_bool(a.fracht.protokoll[0]["bedient"] as bool).is_false()
	assert_int(a.e.wert).is_equal(0)


# Teilsenken: nur die Auswahl wird ausscheidend; die übrigen bleiben zugeteilt, kein `linie_bedient`.
func test_senken_um_eins_markiert_nur_die_auswahl() -> void:
	var a: Aufbau = _bauen()
	var s1: Schiff = _schiff(a, 1, SchiffZustand.Wert.FAEHRT)
	var s7: Schiff = _schiff(a, 7, SchiffZustand.Wert.FAEHRT)
	_setzen(a, 1)
	assert_bool(s7.ausscheidend).is_true()
	assert_bool(s1.ausscheidend).is_false()
	assert_int(_zugeteilt(a)).is_equal(1)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(0)


# AC-19: ausscheidendes Schiff in Fahrt und eines Am Kai kommen bei T + 100 zurück; Zeiten, `planungsnummer` und
# geplante Ereignisse bleiben, beide machen normal weiter; `linie_bedient(L, ja)` genau einmal.
func test_ac19_zurueckholen_laesst_zeiten_nummer_und_ereignisse_unveraendert() -> void:
	var a: Aufbau = _bauen()
	var s1: Schiff = _schiff(a, 1, SchiffZustand.Wert.FAEHRT)
	s1.abschnitt = 1
	s1.hafen = 1
	s1.t_start = T - 5000
	s1.t_ankunft = T + 30000
	var s2: Schiff = _schiff(a, 2, SchiffZustand.Wert.AM_KAI, T + 1200)
	a.engpass.kai_anfragen(2, 1)
	s1.ausscheidend = true
	s2.ausscheidend = true
	var vorher: Array[String] = _ereignisse(a)
	assert_int(_zugeteilt(a)).is_equal(0)
	var k: Kommando = Kommando.new()
	k.art = &"schiffszahl_setzen"
	k.besitzer = SPIELER
	k.zeitstempel = T + 100
	k.nutzdaten = {"linie": L, "soll": 2}
	a.haus.kommando_anwenden(k)
	for s: Schiff in [s1, s2]:
		assert_bool(s.ausscheidend).is_false()
		assert_int(s.planungsnummer).is_equal(3)
	assert_int(s1.t_ankunft).is_equal(T + 30000)
	assert_int(s2.t_abfahrt).is_equal(T + 1200)
	assert_array(_ereignisse(a)).is_equal(vorher)
	assert_int(_zugeteilt(a)).is_equal(2)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(1)
	assert_bool(a.fracht.protokoll[0]["bedient"] as bool).is_true()
	# Normal weiter: das Liegezeitende von S2 wirkt wie bei jedem Schiff.
	a.haus.ereignis_behandeln(_ende(s2))
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(a.e.wert).is_equal(0)


# Die Werte der `linie_bedient`-Aufrufe in Reihenfolge.
func _bedient(a: Aufbau) -> Array[bool]:
	var r: Array[bool] = []
	for e: Dictionary in a.fracht.protokoll:
		if e["aufruf"] == &"linie_bedient":
			r.append(e["bedient"] as bool)
	return r


func _ereignisse(a: Aufbau) -> Array[String]:
	var r: Array[String] = []
	for e: Ereignis in a.haus.geplante_ereignisse():
		r.append("%s:%d:%d:%d" % [String(e.art), e.quelle, e.zeit, e.nummer])
	return r


# AC-20: S1 Fährt, S2 Wartet auf Abfahrt (T + 20600); in Sekunde T erst `soll` 0, dann `soll` 2: S2 nach dem ersten unzugeteilt, S1
# ausscheidend; nach dem zweiten S1 zurück, S2 wieder zugeteilt Am Kai, Liegezeit endet bei T + 1200, reserviert T + 20600,
# genau ein `abfahrt_erfolgt`, `t_ankunft` T + 35600; je ein `linie_bedient(nein)` und `(ja)`.
func test_ac20_erst_null_dann_zwei_in_derselben_sekunde() -> void:
	var a: Aufbau = _bauen()
	a.netz.t_reserviert = T + 20600
	var s1: Schiff = _schiff(a, 1, SchiffZustand.Wert.FAEHRT)
	s1.t_start = T - 1000
	s1.t_ankunft = T + 14000
	var s2: Schiff = _schiff(a, 2, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, T + 20600)
	s2.richtung = Linie.Richtung.HIN
	_setzen(a, 0)
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_bool(s1.ausscheidend).is_true()
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(1)
	assert_bool(a.fracht.protokoll[0]["bedient"] as bool).is_false()
	_setzen(a, 2)
	assert_bool(s1.ausscheidend).is_false()
	assert_int(s2.linie).is_equal(L)
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s2.t_abfahrt).is_equal(T + 1200)
	assert_int(a.fracht.anzahl(&"linie_bedient")).is_equal(2)
	assert_bool(_bedient(a)[1]).is_true()
	a.haus.ereignis_behandeln(_ende(s2))
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(s2.t_abfahrt).is_equal(T + 20600)
	assert_int(a.netz.reservierungen.size()).is_equal(1)
	var abfahrt: Ereignis = null
	for e: Ereignis in a.haus.geplante_ereignisse():
		if e.quelle == 2 and e.art == &"abfahrt":
			abfahrt = e
	assert_object(abfahrt).is_not_null()
	assert_int(abfahrt.zeit).is_equal(T + 20600)
	a.register.zeit = T + 20600
	a.haus.ereignis_behandeln(abfahrt)
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s2.t_ankunft).is_equal(T + 35600)
	assert_int(a.netz.erfolge.size()).is_equal(1)
	assert_int(a.e.wert).is_equal(0)
