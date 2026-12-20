## S5 Takt der KI-Prüfleiter (Story ki/010, AC-17; Formel „Last für einen dichteren Takt“, Regel 5 S5). Unit-Test ohne Kern und
## Dateizugriff: Lagebild von Hand, die wartenden TEU über den Seam `wartend_setzen` (Open Question 3).
extends GdUnitTestSuite

const Bau := preload("res://tests/support/ki/ki_leiter_bau.gd")
const Doubles := preload("res://tests/support/ki/ki_lese_doubles.gd")
const WartendSeam := preload("res://tests/support/ki/wartend_seam.gd")
const AufrufProtokoll := preload("res://tests/support/ki/aufruf_protokoll.gd")

const KI: int = 2
const LINIE_A: int = 20_971_520
const LINIE_B: int = 20_971_521


func _lage(teu_hin: int, teu_zurueck: int = 0) -> KiLage:
	var l: KiLage = Bau.lage(50_000_000)
	l.linien[0].wartend_hin = teu_hin
	l.linien[0].wartend_zurueck = teu_zurueck
	return l


func _lauf(l: KiLage, port: Bau.PortDouble = null) -> Kommando:
	return Bau.leiter(port if port != null else Bau.PortDouble.new()).laufen(l, 7200)


func test_formel_ki_last_teu_vier_faelle() -> void:
	assert_int(KiFormeln.ki_last_teu(120, 1500)).is_equal(180)
	assert_int(KiFormeln.ki_last_teu(300, 1500)).is_equal(450)
	assert_int(KiFormeln.ki_last_teu(120, 500)).is_equal(60)
	assert_int(KiFormeln.ki_last_teu(300, 2000)).is_equal(600)


func test_ac17_179_teu_greift_nicht() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	assert_object(_lauf(_lage(179), port)).is_null()
	assert_int(port.geprueft.size()).is_equal(0)


func test_ac17_180_teu_takt_setzen_stufe_1() -> void:
	var k: Kommando = _lauf(_lage(180))
	assert_object(k).is_not_null()
	assert_str(String(k.art)).is_equal(String(Liniennetz.ART_TAKT_SETZEN))
	assert_dict(k.nutzdaten).is_equal({Liniennetz.NUTZ_LINIE: LINIE_A, Liniennetz.NUTZ_STUFE: 1})
	assert_int(k.besitzer).is_equal(KI)
	assert_int(k.eingriff_id).is_equal(0)
	assert_int(k.zeitstempel).is_equal(7200)


func test_s5_ist_kein_kauf_ohne_vorpruefung() -> void:
	var protokoll: AufrufProtokoll = AufrufProtokoll.new()
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new())
	leiter.beobachter = func(name: StringName, argumente: Array) -> void: protokoll.eintragen(name, argumente)
	assert_object(leiter.laufen(_lage(180), 7200)).is_not_null()
	assert_int(protokoll.anzahl(&"kauf_vorpruefen")).is_equal(0)
	assert_int(protokoll.anzahl(&"kommando_pruefen")).is_equal(1)


func test_s5_richtung_zurueck_zaehlt() -> void:
	assert_object(_lauf(_lage(0, 180))).is_not_null()
	assert_object(_lauf(_lage(0, 179))).is_null()


func test_ac17_stufe_3_greift_nicht() -> void:
	var l: KiLage = _lage(600)
	l.linien[0].takt_stufe = 3
	assert_object(_lauf(l)).is_null()


func test_s5_stufe_2_geht_auf_3() -> void:
	var l: KiLage = _lage(600)
	l.linien[0].takt_stufe = 2
	assert_dict(_lauf(l).nutzdaten).is_equal({Liniennetz.NUTZ_LINIE: LINIE_A, Liniennetz.NUTZ_STUFE: 3})


func test_ac17_ausserhalb_im_takt_greift_nicht() -> void:
	for lage_wert: int in [1, 2, 3, 4]:
		var l: KiLage = _lage(600)
		l.linien[0].lage = lage_wert
		assert_object(_lauf(l)).is_null()


func _zwei_linien(teu_a: int, teu_b: int) -> KiLage:
	var l: KiLage = _lage(teu_a)
	var b: KiLage.LinieLage = Bau.linie(LINIE_B, [5, 7] as Array[int])
	b.wartend_hin = teu_b
	l.linien.append(b)
	var s: KiLage.SchiffLage = KiLage.SchiffLage.new()
	s.quelle = 20_971_601
	s.klasse = &"1"
	s.linie = LINIE_B
	l.schiffe.append(s)
	return l


func test_ac17_180_und_200_die_mit_200_gewinnt() -> void:
	var k: Kommando = _lauf(_zwei_linien(180, 200))
	assert_int(k.nutzdaten[Liniennetz.NUTZ_LINIE] as int).is_equal(LINIE_B)
	k = _lauf(_zwei_linien(200, 180))
	assert_int(k.nutzdaten[Liniennetz.NUTZ_LINIE] as int).is_equal(LINIE_A)


func test_ac17_gleichstand_kleinere_quelle() -> void:
	var k: Kommando = _lauf(_zwei_linien(200, 200))
	assert_int(k.nutzdaten[Liniennetz.NUTZ_LINIE] as int).is_equal(LINIE_A)


func _h_lage(teu: int) -> KiLage:
	# Linie [5, 10] ist 400 sm lang: Hochseefrachter, Schwelle 450.
	var l: KiLage = Bau.lage(50_000_000)
	l.linien.clear()
	var n: KiLage.LinieLage = Bau.linie(LINIE_B, [5, 10] as Array[int])
	n.wartend_hin = teu
	l.linien.append(n)
	l.schiffe[0].linie = LINIE_B
	l.schiffe[0].klasse = &"2"
	return l


func test_ac17_h_linie_449_nicht_450_schon() -> void:
	assert_object(_lauf(_h_lage(449))).is_null()
	var k: Kommando = _lauf(_h_lage(450))
	assert_int(k.nutzdaten[Liniennetz.NUTZ_LINIE] as int).is_equal(LINIE_B)


func test_s5_ki_last_pm_aus_regeldaten() -> void:
	# ki_last_pm 500: K-Schwelle 60.
	var rd: KiRegeldaten = Bau.regeldaten(500)
	var leiter: KiPruefleiter = Bau.leiter(Bau.PortDouble.new(), 4, rd)
	assert_object(leiter.laufen(_lage(59), 7200)).is_null()
	assert_object(leiter.laufen(_lage(60), 7200)).is_not_null()


func test_s5_ohne_dichtere_stufe_oder_unbekannte_stufe_ruhe() -> void:
	var l: KiLage = _lage(600)
	l.linien[0].takt_stufe = -1
	assert_object(_lauf(l)).is_null()
	l = _lage(600)
	l.linien[0].stufenzahl = 0
	assert_object(_lauf(l)).is_null()


func test_s5_port_lehnt_ab_ruhe() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	port.annehmen = false
	assert_object(_lauf(_lage(600), port)).is_null()
	assert_int(port.geprueft.size()).is_equal(1)


func test_s5_ohne_port_ruhe() -> void:
	var leiter: KiPruefleiter = KiPruefleiter.new(Bau.welt(), Bau.regeldaten(), null, null)
	assert_object(leiter.laufen(_lage(600), 7200)).is_null()


func test_s5_kapazitaet_fehlt_fehlaufruf_und_ruhe() -> void:
	var meldungen: Array[StringName] = []
	var welt_ohne: WeltLeser = WeltLeser.aus_abschnitt({
		"haefen": [{"id": "5", "region_id": "3", "name_key": "h.5"}, {"id": "6", "region_id": "3", "name_key": "h.6"}],
		"regionen": [{"id": "3", "name_key": "r.3"}],
		"distanzen": [{"hafen_a": "5", "hafen_b": "6", "distanz": "100"}],
		"schiffsklassen": [{"id": "1", "betriebskosten_tag": "800000", "name_key": "k.1"}]})
	var leiter: KiPruefleiter = KiPruefleiter.new(welt_ohne, Bau.regeldaten(), null, Bau.PortDouble.new())
	leiter.fehler = func(art: StringName, _s: int) -> void: meldungen.append(art)
	assert_object(leiter.laufen(_lage(600), 7200)).is_null()
	assert_array(meldungen).contains([KiPruefleiter.FEHLER_KAPAZITAET])


# --- Lagebild und Seam ---

func test_seam_wartend_setzen_fliesst_ins_lagebild() -> void:
	var seam: WartendSeam = WartendSeam.new()
	seam.wartend_setzen(LINIE_A, KiLage.RICHTUNG_HIN, 180, 5)
	seam.wartend_setzen(LINIE_A, KiLage.RICHTUNG_ZURUECK, 7, 6)
	var netz: Doubles.NetzSicht = Doubles.NetzSicht.new()
	var ls: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
	ls.quelle = LINIE_A
	ls.besitzer = KI
	ls.haefen = [5, 6] as Array[int]
	ls.lage = KiLage.LAGE_IM_TAKT
	ls.takt_stufe = 1
	ls.stufenzahl = 4
	netz.liste.append(ls)
	var r: Doubles.Register = Doubles.Register.new()
	r.sichten = {&"liniennetz": netz, &"fracht": seam.sicht}
	var l: KiLage = KiLage.bauen(r, KI)
	assert_int(l.linien[0].wartend_hin).is_equal(180)
	assert_int(l.linien[0].wartend_zurueck).is_equal(7)
	assert_int(l.linien[0].takt_stufe).is_equal(1)
	assert_int(l.linien[0].stufenzahl).is_equal(4)
