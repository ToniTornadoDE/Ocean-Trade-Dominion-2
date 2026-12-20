## Konto im Dispo (Story ki/011, AC-24 Dispo-Teil, GDD Regel 10 und Zustand „Im Dispo“). Unit-Test ohne Kern und Dateizugriff:
## Im Dispo greifen nur S1, S2 und S5; Kauf (S3, S4, S6, S7) und Kredit (S8) sind gesperrt, `kauf_vorpruefen` fällt nie.
extends GdUnitTestSuite

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Bau := preload("res://tests/support/ki/ki_leiter_bau.gd")
const AufrufProtokoll := preload("res://tests/support/ki/aufruf_protokoll.gd")

const KI: int = 2


# AC-24: Kai-Engpass an 5 (kais 1), Bei Stau schon auf `kurz_laden`, `ki_reserve_tage` 0 (die Reserve fällt weg).
func _lage_kai(kasse: int) -> KiLage:
	var l: KiLage = Bau.lage(kasse)
	Bau.engpass(l, 5, [KiLage.GRUND_KAI] as Array[int], 500, 1)
	l.grundsatz_bei_stau = &"kurz_laden"
	l.im_dispo = kasse < 0
	return l


func _regeldaten_ohne_reserve() -> KiRegeldaten:
	var a: Dictionary = {"ki_takt_s": "3600", "ki_reserve_tage": "0", "ki_hochsee_sm": "400",
		"ki_schwelle_teu": "120", "ki_last_pm": "1500", "ki_ruhe_s": "86400", "ki_heimathafen_ersatz": "1",
		"ki_heimathaefen": [{"besitzer": "2", "hafen": "5"}]}
	var regionen: Dictionary = {}
	for h: int in range(1, KiWeltKlasse.HAEFEN + 1):
		regionen[h] = KiWeltKlasse.region_von(h)
	var p: KiRegeldaten.Pruefung = KiRegeldaten.aus_abschnitt(a, KiWeltKlasse.DECKEL_TEU, KiWeltKlasse.KAPAZITAET_H,
			KiWeltKlasse.STAU_DAUER_S, regionen)
	assert_bool(p.ok()).is_true()
	return p.regeldaten




func _leiter(port: Bau.PortDouble, protokoll: AufrufProtokoll) -> KiPruefleiter:
	var leiter: KiPruefleiter = Bau.leiter(port, 4, _regeldaten_ohne_reserve())
	leiter.beobachter = func(name: StringName, argumente: Array) -> void: protokoll.eintragen(name, argumente)
	return leiter


func test_ac24_kasse_minus_1_ruhe_ohne_vorpruefung_und_ohne_kredit() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var protokoll: AufrufProtokoll = AufrufProtokoll.new()
	var l: KiLage = _lage_kai(-1)
	assert_object(_leiter(port, protokoll).laufen(l, 3600)).is_null()
	assert_int(protokoll.anzahl(&"kauf_vorpruefen")).is_equal(0)
	assert_int(port.geprueft.size()).is_equal(0)


func test_ac24_kasse_0_nimmt_kredit_3_000_000() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var protokoll: AufrufProtokoll = AufrufProtokoll.new()
	var k: Kommando = _leiter(port, protokoll).laufen(_lage_kai(0), 3600)
	assert_object(k).is_not_null()
	assert_str(String(k.art)).is_equal("kredit_aufnehmen")
	assert_dict(k.nutzdaten).is_equal({KiPruefleiter.NUTZ_BETRAG: 3_000_000})
	assert_int(protokoll.anzahl(&"kauf_vorpruefen")).is_equal(0)


# Der Zustand „Im Dispo“ gilt auch bei kasse >= 0 (Lesesicht): trotz reicher Kasse kein Kauf und kein Kredit.
func test_zustand_im_dispo_sperrt_kauf_auch_bei_positiver_kasse() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var protokoll: AufrufProtokoll = AufrufProtokoll.new()
	var l: KiLage = _lage_kai(50_000_000)
	l.im_dispo = true
	assert_object(_leiter(port, protokoll).laufen(l, 3600)).is_null()
	assert_int(protokoll.anzahl(&"kauf_vorpruefen")).is_equal(0)
	assert_int(port.geprueft.size()).is_equal(0)


func test_gedeckt_kauft_weiter() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var k: Kommando = _leiter(port, AufrufProtokoll.new()).laufen(_lage_kai(50_000_000), 3600)
	assert_str(String(k.art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))


# S5 greift im Dispo, S1 und S2 ebenso.
func test_im_dispo_greift_s5_takt() -> void:
	var l: KiLage = Bau.lage(-100)
	l.im_dispo = true
	l.linien[0].wartend_hin = 180
	var k: Kommando = _leiter(Bau.PortDouble.new(), AufrufProtokoll.new()).laufen(l, 7200)
	assert_str(String(k.art)).is_equal(String(Liniennetz.ART_TAKT_SETZEN))


func test_im_dispo_greift_s1_zuteilen() -> void:
	var l: KiLage = Bau.lage(-100)
	l.im_dispo = true
	l.linien[0].schiffe_bedarf = 2
	var s: KiLage.SchiffLage = KiLage.SchiffLage.new()
	s.quelle = 20_971_601
	s.klasse = &"1"
	s.linie = 0
	l.schiffe.append(s)
	var k: Kommando = _leiter(Bau.PortDouble.new(), AufrufProtokoll.new()).laufen(l, 7200)
	assert_object(k).is_not_null()
	assert_str(String(k.art)).is_equal(String(KiPruefleiter.ART_SCHIFFSZAHL_SETZEN))


func test_im_dispo_greift_s2_grundsatz() -> void:
	var l: KiLage = _lage_kai(-1)
	l.grundsatz_bei_stau = &"voll_laden"
	var k: Kommando = _leiter(Bau.PortDouble.new(), AufrufProtokoll.new()).laufen(l, 3600)
	assert_object(k).is_not_null()
	assert_str(String(k.art)).is_equal(String(KiPruefleiter.ART_GRUNDSATZ_SETZEN))


# S4: Fehlbestand ohne freies Schiff und reiche Kasse: im Dispo kein `schiff_kaufen`.
func test_im_dispo_kein_schiffkauf_s4() -> void:
	var l: KiLage = Bau.lage(50_000_000)
	l.linien[0].schiffe_bedarf = 3
	l.im_dispo = true
	var protokoll: AufrufProtokoll = AufrufProtokoll.new()
	assert_object(_leiter(Bau.PortDouble.new(), protokoll).laufen(l, 3600)).is_null()
	assert_int(protokoll.anzahl(&"kauf_vorpruefen")).is_equal(0)
