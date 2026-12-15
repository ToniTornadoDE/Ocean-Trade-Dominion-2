## Prüft den Grundsatz `kurz_laden` im Zusammenspiel mit dem echten [Engpass], dem echten [Fracht] und dem echten
## [SchiffeSystem] (Engpass Story 028; GDD Regel 7 Bei Stau, Formel `kurz_teu`, AC-20, TR-engpass-004).
## Linie L = 1 über die Häfen 1, 2, 3 von Besitzer 1, ein Kai an Hafen 2. Ein Blocker hält den Kai; die Schiffe
## kommen über das Ereignis `ankunft` an und fragen den Kai selbst an. Der Kai geht über `kai_freigeben` oder
## `kais_setzen` an die Wartenden; Engpass ruft `kai_zugewiesen`, Schiffe löscht und lädt über [FrachtApi], Fracht
## fragt `lade_regeln` an der [EngpassApi]. Der Kern ist nicht beteiligt.
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const T: int = 1794200000
const T_ANKUNFT: int = T + 22500
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const L: int = 1
const BESITZER: int = 1
const HAFEN: int = 2
const KLASSE_K: StringName = &"1"
## Quellen: Y (K mit 100 TEU für Hafen 2), S9 (wartet mit leerem Laderaum) und der Blocker, der den Kai hält.
const Y: int = 1 * 8388608 + 1
const S9: int = 1 * 8388608 + 9
const BLOCKER: int = 1 * 8388608 + 5
## Liegezeit nach AC-20: grund_s 1200 + je_teu_s 6 · (100 gelöscht + geladen).
const GRUND_S: int = 1200
const JE_TEU_S: int = 6


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit der Liniennetz-Sicht und veränderlicher Laufzeit.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null
	var zeit: int = T

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return zeit


class Aufbau extends RefCounted:
	var register: Register = Register.new()
	var fracht: Fracht
	var engpass: Engpass
	var schiffe: SchiffeSystem
	var stub: ZwStub = ZwStub.new()
	var fehler_e: Fehlerzaehler = Fehlerzaehler.new()
	var fehler_s: Fehlerzaehler = Fehlerzaehler.new()
	var port_e: FehlerPort
	var port_s: FehlerPort


func _bauen(grundsatz: String = "kurz_laden") -> Aufbau:
	var a: Aufbau = Aufbau.new()
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2, 3]
	netz.zustand().setzen(Linie.new(L, BESITZER, haefen, 1))
	a.register.liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T)
	a.fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	a.fracht.zufall_setzen(a.stub.zufall_wert)
	a.fracht.welt_setzen(WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	a.fracht.startzustand_anlegen(Gruendung.new(), a.register)
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(7200, 600, 60, 1200, 6, 300, 120).regeldaten
	a.engpass = Engpass.new(KernEinstellungen.new(), regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	a.engpass.kais_max_setzen(4)
	a.engpass.lesesichten_setzen(a.register)
	a.schiffe = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.port_e = FehlerPort.new(a.fehler_e)
	a.port_s = FehlerPort.new(a.fehler_s)
	a.engpass.fehler_port_setzen(a.port_e)
	a.schiffe.fehler_port_setzen(a.port_s)
	a.fracht.engpass_setzen(a.engpass.api())
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): LiniennetzFake.new(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): a.fracht.api(),
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): a.engpass.api(),
	}
	a.schiffe.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	a.schiffe.nach_laden_ableiten(a.register)
	var fuer_engpass: Dictionary = {
		ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): a.schiffe.api(),
	}
	a.engpass.apis_verdrahten(ApiRegister.new(&"engpass", fuer_engpass))
	a.fracht.api().linie_bedient(L, true)
	a.fracht.abschluss_nach_aufruf()
	if grundsatz != "voll_laden":
		var k: Kommando = Kommando.new()
		k.art = &"grundsatz_setzen"
		k.besitzer = BESITZER
		k.nutzdaten = {"fach": "bei_stau", "wahl": grundsatz}
		a.engpass.kommando_anwenden(k)
	return a


# Ein Schiff K, unterwegs von Hafen 1 nach Hafen 2 (Abschnitt 0, hin), mit den gegebenen Posten.
func _faehrt(a: Aufbau, quelle: int, posten: Array[Posten]) -> Schiff:
	var s: Schiff = Schiff.new(quelle, BESITZER, KLASSE_K, 1)
	s.linie = L
	s.richtung = Linie.Richtung.HIN
	s.abschnitt = 0
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.t_start = T
	s.t_ankunft = T_ANKUNFT
	s.posten = posten
	s.reise_vergeben()
	a.schiffe.zustand().schiff_setzen(s)
	return s


# Lässt [param s] zur Sekunde [param zeit] am Hafen 2 ankommen; es fragt den Kai selbst an.
func _kommt_an(a: Aufbau, s: Schiff, zeit: int) -> void:
	a.register.zeit = zeit
	var e: Ereignis = Ereignis.new()
	e.zeit = zeit
	e.art = SchiffeSystem.EREIGNIS_ANKUNFT
	e.quelle = s.quelle
	e.nummer = s.reisezaehler - 1
	a.schiffe.ereignis_behandeln(e)


# Y mit 100 TEU für Hafen 2 und `menge` TEU ladbarer Fracht von Hafen 2 nach Hafen 3.
func _lage(a: Aufbau, menge: int) -> Schiff:
	a.fracht.zustand().ladung_anlegen(2, 3, menge, 0, HAFEN, T)
	assert_int(a.engpass.api().kai_anfragen(BLOCKER, HAFEN)).is_equal(EngpassApi.Antwort.AM_KAI)
	var posten: Array[Posten] = [Posten.neu(1, 100, HAFEN)]
	var y: Schiff = _faehrt(a, Y, posten)
	_kommt_an(a, y, T_ANKUNFT)
	assert_int(y.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	return y


func _wartender(a: Aufbau) -> Schiff:
	var s: Schiff = _faehrt(a, S9, [] as Array[Posten])
	_kommt_an(a, s, T_ANKUNFT + 10)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	return s


# Der Blocker gibt den Kai zur Sekunde `zeit` frei.
func _freigeben(a: Aufbau, zeit: int) -> void:
	a.register.zeit = zeit
	a.engpass.api().kai_freigeben(BLOCKER, HAFEN)


func _liegezeit(s: Schiff, zeit: int) -> int:
	return s.t_abfahrt - zeit


func _fehlerfrei(a: Aufbau) -> void:
	assert_int(a.fehler_e.wert).is_equal(0)
	assert_int(a.fehler_s.wert).is_equal(0)


# AC-20: S9 wartet, `lade_regeln(1, 2)` liefert 60, Y lädt 60 TEU und liegt 2160 s.
func test_ac20_mit_wartendem_lade_regeln_60_laedt_60_liegt_2160() -> void:
	var a: Aufbau = _bauen()
	var y: Schiff = _lage(a, 200)
	var s9: Schiff = _wartender(a)
	assert_int(a.engpass.api().lade_regeln(BESITZER, HAFEN).hoechstmenge_teu).is_equal(60)
	var zeit: int = T_ANKUNFT + 500
	_freigeben(a, zeit)
	assert_int(y.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(y.ladung_teu()).is_equal(60)
	assert_int(_liegezeit(y, zeit)).is_equal(GRUND_S + JE_TEU_S * (100 + 60))
	assert_int(_liegezeit(y, zeit)).is_equal(2160)
	assert_int(s9.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	_fehlerfrei(a)


# AC-20 (ohne Wartenden): Y lädt 120 TEU und liegt 2520 s.
func test_ac20_ohne_wartenden_laedt_120_liegt_2520() -> void:
	var a: Aufbau = _bauen()
	var y: Schiff = _lage(a, 200)
	var zeit: int = T_ANKUNFT + 500
	_freigeben(a, zeit)
	assert_int(y.ladung_teu()).is_equal(120)
	assert_int(_liegezeit(y, zeit)).is_equal(2520)
	_fehlerfrei(a)


# AC-20 (ohne Wartenden), nur 40 TEU Fracht: Y lädt 40 TEU und liegt 2040 s; die Höchstmenge greift nicht.
func test_ac20_ohne_wartenden_bei_40_teu_fracht_laedt_40_liegt_2040() -> void:
	var a: Aufbau = _bauen()
	var y: Schiff = _lage(a, 40)
	var zeit: int = T_ANKUNFT + 500
	_freigeben(a, zeit)
	assert_int(y.ladung_teu()).is_equal(40)
	assert_int(_liegezeit(y, zeit)).is_equal(2040)
	_fehlerfrei(a)


# AC-20 (`voll_laden`): `lade_regeln` liefert `KEINE` trotz Wartendem; Y lädt 120 TEU und liegt 2520 s.
func test_ac20_voll_laden_liefert_keine_hoechstmenge_und_laedt_120() -> void:
	var a: Aufbau = _bauen("voll_laden")
	var y: Schiff = _lage(a, 200)
	_wartender(a)
	assert_int(a.engpass.api().lade_regeln(BESITZER, HAFEN).hoechstmenge_teu).is_equal(LadeRegeln.KEINE)
	var zeit: int = T_ANKUNFT + 500
	_freigeben(a, zeit)
	assert_int(y.ladung_teu()).is_equal(120)
	assert_int(_liegezeit(y, zeit)).is_equal(2520)
	_fehlerfrei(a)


# AC-20 (Erhöhung): `kais_setzen` auf 3 mit zwei Wartenden; Y, zuerst zugewiesen, sieht S9 noch (60 TEU),
# S9 sieht danach keinen Wartenden mehr und lädt den Rest bis zur Kapazität (120 TEU).
func test_ac20_kais_erhoehung_erstes_schiff_sieht_den_zweiten_wartenden() -> void:
	var a: Aufbau = _bauen()
	var y: Schiff = _lage(a, 200)
	var s9: Schiff = _wartender(a)
	var zeit: int = T_ANKUNFT + 500
	a.register.zeit = zeit
	a.engpass.api().kais_setzen(BESITZER, HAFEN, 3)
	assert_int(y.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s9.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(y.ladung_teu()).is_equal(60)
	assert_int(_liegezeit(y, zeit)).is_equal(2160)
	assert_int(s9.ladung_teu()).is_equal(120)
	_fehlerfrei(a)
