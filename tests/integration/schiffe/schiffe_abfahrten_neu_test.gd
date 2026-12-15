## Prüft `takt_geaendert` und die Übernahme der Zeiten aus `abfahrten_neu` (Schiffe Story 025, GDD Regeln 13 und 14,
## AC-28 und AC-29; ADR-0005 §8): Wartende nach `t_abfahrt`, dann `quelle`, `planungsnummer` +1, Am Kai ohne neue Zeit.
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


## Liniennetz-Fake: zeichnet `abfahrten_neu` auf und liefert je Richtung vorgegebene Zeiten;
## `abfahrt_reservieren` rechnet `letzte_abfahrt` plus aktuellen Takt.
class NetzFake extends "res://tests/fixtures/schiffe/liniennetz_api_fake.gd":
	var aufrufe: Array[Dictionary] = []
	var zeiten: Dictionary = {}
	var reservierungen: Array[Dictionary] = []
	var erfolge: int = 0
	var letzte_abfahrt: int = 0
	var takt_s: int = 43200

	func abfahrten_neu(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]:
		aufrufe.append({"linie": linie, "richtung": richtung, "n": n, "t": t_jetzt})
		var liste: Array[int] = []
		liste.assign(zeiten.get(richtung, []) as Array)
		return liste

	func abfahrt_erfolgt(_linie: int, _richtung: Linie.Richtung, _t_jetzt: int) -> void:
		erfolge += 1

	func abfahrt_reservieren(linie: int, richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
		reservierungen.append({"linie": linie, "richtung": richtung, "t_bereit": t_bereit})
		var r: Reservierung = Reservierung.new()
		r.t_abfahrt = letzte_abfahrt + takt_s
		return r


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var fracht: FrachtDouble = FrachtDouble.new()
	var engpass: EngpassDouble = EngpassDouble.new()
	var netz: NetzFake = NetzFake.new()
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


func _schiff(a: Aufbau, quelle: int, zustand: SchiffZustand.Wert, t_abfahrt: int, richtung: Linie.Richtung) -> Schiff:
	var s: Schiff = Schiff.new(quelle, SPIELER, KLASSE_K, 1, richtung)
	s.linie = L
	s.zustand = zustand
	s.t_abfahrt = t_abfahrt
	s.planungsnummer = 4
	a.haus.zustand().schiff_setzen(s)
	return s


func _ereignis(a: Aufbau, quelle: int, nummer: int = -1) -> Ereignis:
	for e: Ereignis in a.haus.geplante_ereignisse():
		if e.quelle == quelle and (nummer < 0 or e.nummer == nummer):
			return e
	return null


# AC-28: Stufe 1 auf 3; S2 wird vor S1 eingefügt, die Zuordnung folgt trotzdem `t_abfahrt`, dann `quelle`.
func test_ac28_taktwechsel_uebernimmt_zeiten_je_richtung_und_alte_ereignisse_tun_nichts() -> void:
	var a: Aufbau = _bauen()
	var s2: Schiff = _schiff(a, 2, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794186400, Linie.Richtung.HIN)
	var s3: Schiff = _schiff(a, 3, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794143200, Linie.Richtung.ZURUECK)
	var s1: Schiff = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794143200, Linie.Richtung.HIN)
	var alt_s1: Ereignis = _ereignis(a, 1)
	var alt_s2: Ereignis = _ereignis(a, 2)
	a.netz.zeiten = {Linie.Richtung.HIN: [1794121600, 1794143200], Linie.Richtung.ZURUECK: [1794121600]}
	a.register.zeit = 1794110000
	a.haus.api().takt_geaendert(L)
	assert_int(a.netz.aufrufe.size()).is_equal(2)
	var hin: Array[Dictionary] = a.netz.aufrufe.filter(func(x: Dictionary) -> bool: return x["richtung"] == Linie.Richtung.HIN)
	var zurueck: Array[Dictionary] = a.netz.aufrufe.filter(func(x: Dictionary) -> bool: return x["richtung"] == Linie.Richtung.ZURUECK)
	assert_int(hin.size()).is_equal(1)
	assert_int(hin[0]["n"] as int).is_equal(2)
	assert_int(hin[0]["t"] as int).is_equal(1794110000)
	assert_int(zurueck.size()).is_equal(1)
	assert_int(zurueck[0]["n"] as int).is_equal(1)
	assert_int(s1.t_abfahrt).is_equal(1794121600)
	assert_int(s2.t_abfahrt).is_equal(1794143200)
	assert_int(s3.t_abfahrt).is_equal(1794121600)
	for s: Schiff in [s1, s2, s3]:
		assert_int(s.planungsnummer).is_equal(5)
	# Bei 1794143200 legt nur S2 ab; das alte Ereignis von S1 (Nummer 4) tut nichts.
	a.register.zeit = 1794143200
	a.haus.ereignis_behandeln(alt_s1)
	assert_int(s1.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	a.haus.ereignis_behandeln(_ereignis(a, 2, 5))
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	# Bei 1794186400 geschieht nichts: das alte Ereignis von S2 ist veraltet.
	a.register.zeit = 1794186400
	a.haus.ereignis_behandeln(alt_s2)
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(a.e.wert).is_equal(0)


# Eine Lieferung falscher Länge wird nicht übernommen und als Fehler gemeldet.
func test_ac28_lieferung_falscher_laenge_aendert_nichts_und_meldet_fehler() -> void:
	var a: Aufbau = _bauen()
	var s1: Schiff = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794143200, Linie.Richtung.HIN)
	_schiff(a, 2, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794186400, Linie.Richtung.HIN)
	a.netz.zeiten = {Linie.Richtung.HIN: [1794121600]}
	a.haus.api().takt_geaendert(L)
	assert_int(s1.t_abfahrt).is_equal(1794143200)
	assert_int(s1.planungsnummer).is_equal(4)
	assert_int(a.e.wert).is_greater(0)


# Ohne Wartende einer Richtung gibt es keinen Aufruf `abfahrten_neu` für sie.
func test_takt_geaendert_ohne_wartende_ruft_abfahrten_neu_nicht() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, 1, SchiffZustand.Wert.FAEHRT, Linie.KEINE, Linie.Richtung.HIN)
	a.haus.api().takt_geaendert(L)
	assert_int(a.netz.aufrufe.size()).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


# Wartende anderer Linien bleiben unberührt.
func test_takt_geaendert_fasst_andere_linien_nicht_an() -> void:
	var a: Aufbau = _bauen()
	var fremd: Schiff = _schiff(a, 1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 1794143200, Linie.Richtung.HIN)
	fremd.linie = L + 1
	a.haus.api().takt_geaendert(L)
	assert_int(a.netz.aufrufe.size()).is_equal(0)
	assert_int(fremd.planungsnummer).is_equal(4)


# AC-29: Am Kai ist nicht wartend, bekommt keine neue Zeit; am Ende der Liegezeit gilt der neue Takt.
func test_ac29_am_kai_bleibt_unberuehrt_und_reserviert_nach_neuem_takt() -> void:
	var a: Aufbau = _bauen()
	var s1: Schiff = _schiff(a, 1, SchiffZustand.Wert.AM_KAI, T + 1000, Linie.Richtung.ZURUECK)
	a.engpass.kai_anfragen(1, 1)
	a.netz.letzte_abfahrt = T
	a.netz.takt_s = 21600
	a.register.zeit = T + 100
	a.haus.api().takt_geaendert(L)
	assert_int(a.netz.aufrufe.size()).is_equal(0)
	assert_int(s1.planungsnummer).is_equal(4)
	assert_int(s1.t_abfahrt).is_equal(T + 1000)
	a.netz.takt_s = 43200
	a.register.zeit = T + 1000
	a.haus.ereignis_behandeln(_ereignis(a, 1))
	assert_int(a.netz.reservierungen.size()).is_equal(1)
	assert_int(s1.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(s1.t_abfahrt).is_equal(T + 43200)
	assert_int(a.e.wert).is_equal(0)


# Ohne verdrahtetes Liniennetz geschieht nichts, auch kein Fehler (kein Absturz).
func test_takt_geaendert_ohne_verdrahtung_tut_nichts() -> void:
	var haus: SchiffeSystem = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	haus.api().takt_geaendert(L)
	assert_int(haus.zustand().schiffe().size()).is_equal(0)
