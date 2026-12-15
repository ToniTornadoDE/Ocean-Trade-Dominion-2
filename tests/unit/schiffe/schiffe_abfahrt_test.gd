## Prüft das Ereignis `abfahrt` (Schiffe und Reisen Story 020, GDD Regeln 11 bis 13, AC-24 zweiter Teil, AC-27,
## AC-42): Reise beginnen, `ankunft` über `geplante_ereignisse`, `abfahrt_erfolgt` nur am Wendehafen, veraltete
## Nummer ohne Wirkung, erschöpfter Zähler und Zeit über 2^33 − 1 als Fehlaufruf. Aufbau wie in Story 019.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = 100
const T: int = 1794200000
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


## Liniennetz-Fake, der `abfahrt_erfolgt` aufzeichnet.
class ErfolgFake extends "res://tests/fixtures/schiffe/liniennetz_api_fake.gd":
	var erfolge: Array[Dictionary] = []

	func abfahrt_erfolgt(linie: int, richtung: Linie.Richtung, t_jetzt: int) -> void:
		erfolge.append({"linie": linie, "richtung": richtung, "t_jetzt": t_jetzt})


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var fracht: FrachtDouble = FrachtDouble.new()
	var engpass: EngpassDouble = EngpassDouble.new()
	var netz: ErfolgFake = ErfolgFake.new()
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var port: FehlerPort


func _bauen() -> Aufbau:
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
	a.haus.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	a.haus.nach_laden_ableiten(a.register)
	return a


# Schiff Wartet auf Abfahrt an `hafen` (Abschnitt `abschnitt`), Richtung `richtung`, Abfahrt `t`, Nummer 5.
func _wartet(a: Aufbau, hafen: int, abschnitt: int, richtung: Linie.Richtung, t: int) -> Schiff:
	var s: Schiff = Schiff.new(1000, SPIELER, KLASSE_K, hafen, richtung)
	s.linie = L
	s.abschnitt = abschnitt
	s.zustand = SchiffZustand.Wert.WARTET_AUF_ABFAHRT
	s.t_abfahrt = t
	s.planungsnummer = 5
	a.haus.zustand().schiff_setzen(s)
	return s


func _abfahrt(s: Schiff, zeit: int, nummer: int = -1) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.zeit = zeit
	e.art = SchiffeSystem.EREIGNIS_ABFAHRT
	e.quelle = s.quelle
	e.nummer = s.planungsnummer if nummer < 0 else nummer
	return e


func _reise_s(von: int, nach: int) -> int:
	return SchiffeFormeln.reise_s(SchiffeFixture.welt_leser().distanz(von, nach),
			SchiffeFixture.welt_leser().feld(WeltLeser.ART_KLASSE, 1, &"geschwindigkeit"),
			SchiffeFixture.regeldaten().zeit_faktor_pm, Fehlerzaehler.new())


# `geplante_ereignisse` plant für Wartet auf Abfahrt ein `abfahrt` zu `t_abfahrt` mit der `planungsnummer`.
func test_geplante_ereignisse_plant_abfahrt_fuer_wartende() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _wartet(a, 3, 2, Linie.Richtung.ZURUECK, T + 22800)
	var liste: Array[Ereignis] = a.haus.geplante_ereignisse()
	assert_int(liste.size()).is_equal(1)
	assert_str(String(liste[0].art)).is_equal("abfahrt")
	assert_int(liste[0].zeit).is_equal(T + 22800)
	assert_int(liste[0].quelle).is_equal(s.quelle)
	assert_int(liste[0].nummer).is_equal(5)


# AC-24 zweiter Teil: Ablegen bei T + 22800, `t_ankunft` T + 37800 (bei 15000 s Reise), genau ein `abfahrt_erfolgt`.
func test_ac24_ablegen_am_wendehafen_meldet_abfahrt_erfolgt() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _wartet(a, 1, 0, Linie.Richtung.HIN, T + 22800)
	s.reisezaehler = 3
	a.haus.ereignis_behandeln(_abfahrt(s, T + 22800))
	var reise: int = _reise_s(1, 2)
	assert_int(reise).is_equal(15000)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_start).is_equal(T + 22800)
	assert_int(s.t_ankunft).is_equal(T + 37800)
	assert_int(s.t_abfahrt).is_equal(Schiff.KEINE_ZEIT)
	assert_int(s.reisezaehler).is_equal(4)
	assert_int(a.netz.erfolge.size()).is_equal(1)
	assert_int(a.netz.erfolge[0]["linie"] as int).is_equal(L)
	assert_int(a.netz.erfolge[0]["richtung"] as int).is_equal(Linie.Richtung.HIN)
	assert_int(a.netz.erfolge[0]["t_jetzt"] as int).is_equal(T + 22800)
	var liste: Array[Ereignis] = a.haus.geplante_ereignisse()
	assert_int(liste.size()).is_equal(1)
	assert_str(String(liste[0].art)).is_equal("ankunft")
	assert_int(liste[0].zeit).is_equal(T + 37800)
	assert_int(liste[0].nummer).is_equal(3)
	assert_int(a.e.wert).is_equal(0)


# Am Zwischenhafen kein `abfahrt_erfolgt`; die Reise trägt trotzdem die Kennung (`quelle`, Zähler).
func test_zwischenhafen_ruft_kein_abfahrt_erfolgt() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _wartet(a, 2, 1, Linie.Richtung.HIN, T)
	a.haus.ereignis_behandeln(_abfahrt(s, T))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_ankunft).is_equal(T + _reise_s(2, 3))
	assert_int(s.reisezaehler).is_equal(1)
	assert_int(a.netz.erfolge.size()).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


# AC-27: veraltete Nummer: Zustand bleibt, keine Reise, kein `abfahrt_erfolgt`, E unverändert.
func test_ac27_veraltete_nummer_tut_nichts() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _wartet(a, 1, 0, Linie.Richtung.HIN, T)
	a.haus.ereignis_behandeln(_abfahrt(s, T, 4))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(s.reisezaehler).is_equal(0)
	assert_int(s.t_abfahrt).is_equal(T)
	assert_int(a.netz.erfolge.size()).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


# Ein Schiff, das nicht mehr wartet (etwa unzugeteilt), macht das alte Ereignis ebenfalls wirkungslos.
func test_schiff_wartet_nicht_mehr_tut_nichts() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _wartet(a, 1, 0, Linie.Richtung.HIN, T)
	s.zustand = SchiffZustand.Wert.UNZUGETEILT
	a.haus.ereignis_behandeln(_abfahrt(s, T))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(a.netz.erfolge.size()).is_equal(0)
	assert_int(a.e.wert).is_equal(0)


# AC-42 Teil 1: erschöpfter Reisezähler: keine Reise, E + 1, Zustand bleibt, kein `abfahrt_erfolgt`.
func test_ac42_erschoepfter_zaehler_ist_fehlaufruf() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _wartet(a, 1, 0, Linie.Richtung.HIN, T)
	s.reisezaehler = Kennungen.ZAEHLER_MAX + 1
	a.haus.ereignis_behandeln(_abfahrt(s, T))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(s.reisezaehler).is_equal(Kennungen.ZAEHLER_MAX + 1)
	assert_int(a.netz.erfolge.size()).is_equal(0)
	assert_int(a.e.wert).is_equal(1)


# Der letzte erlaubte Zähler (2^32 − 1) trägt noch eine Reise.
func test_letzter_zaehler_traegt_noch_eine_reise() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _wartet(a, 1, 0, Linie.Richtung.HIN, T)
	s.reisezaehler = Kennungen.ZAEHLER_MAX
	a.haus.ereignis_behandeln(_abfahrt(s, T))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.reisezaehler).is_equal(Kennungen.ZAEHLER_MAX + 1)
	assert_int(a.e.wert).is_equal(0)


# AC-42 Teil 2: `t_ankunft` genau 2^33 − 1 ist geplant; eine Sekunde später wird nichts geplant, E + 1.
func test_ac42_zeitgrenze_genau_und_darueber() -> void:
	var reise: int = _reise_s(1, 2)
	var a: Aufbau = _bauen()
	var s: Schiff = _wartet(a, 1, 0, Linie.Richtung.HIN, Spielzeit.MAX_S - reise)
	a.haus.ereignis_behandeln(_abfahrt(s, Spielzeit.MAX_S - reise))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_ankunft).is_equal(Spielzeit.MAX_S)
	assert_int(a.e.wert).is_equal(0)
	var b: Aufbau = _bauen()
	var s2: Schiff = _wartet(b, 1, 0, Linie.Richtung.HIN, Spielzeit.MAX_S - reise + 1)
	b.haus.ereignis_behandeln(_abfahrt(s2, Spielzeit.MAX_S - reise + 1))
	assert_int(s2.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(s2.reisezaehler).is_equal(0)
	assert_int(b.netz.erfolge.size()).is_equal(0)
	assert_int(b.e.wert).is_equal(1)
