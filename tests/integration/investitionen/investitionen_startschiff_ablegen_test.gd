## Das Startschiff legt beim Gründen sofort ab (Investitionen und Netzstile Regel 15, Schiffe und Reisen Regeln 5 und 11,
## Entscheidung des Nutzers 2026-12-22): Die erste Liegezeit entfällt nur für das Startschiff bei der Gründung, für jeden
## Besitzer. Alle späteren Liegezeiten und jedes gekaufte Schiff bleiben, wie sie sind. Echter Kern mit den Systemen des
## Hosts und den Regeldaten des Spiels.
extends GdUnitTestSuite

const LINIE_1: int = 12_582_912
const SCHIFF_1: int = 12_582_913
const LINIE_KI: int = 20_971_520
const SCHIFF_KI: int = 20_971_521
## Sekunden je Aufruf beim Vorrücken.
const SCHRITT_S: int = 50
## Obergrenze der Suche nach einem Zustandswechsel: zwei Takte der Stufe 0.
const SUCHE_MAX_S: int = 172_800


func _gegruendet() -> EchterKernAufbau:
	# `IN0`: ohne Startladung; beladen prüft es investitionen_startladung_test.
	var e: EchterKernAufbau = EchterKernAufbau.bauen(EchterKernAufbau.UHR_START_S, 0)
	assert_bool(e.gruenden()).is_true()
	assert_array(e.startfehler).is_empty()
	return e


func _schiff(e: EchterKernAufbau, quelle: int) -> Schiff:
	return (e.system(&"schiffe") as SchiffeSystem).zustand().schiff(quelle)


func _linie(e: EchterKernAufbau, quelle: int) -> Linie:
	return (e.system(&"liniennetz") as Liniennetz).zustand().linie(quelle)


## Reisezeit des Startschiffs auf der Startlinie aus Weltdaten und Regeldaten.
func _reise_s(e: EchterKernAufbau, linie: Linie, schiff: Schiff) -> int:
	var welt: WeltLeser = e.befund.regeln.welt
	return SchiffeFormeln.reise_s(welt.distanz(linie.haefen[0], linie.haefen[1]),
			welt.feld(WeltLeser.ART_KLASSE, int(String(schiff.klasse)), &"geschwindigkeit"),
			e.befund.schiffe_regeldaten.zeit_faktor_pm, Fehlerzaehler.new())


## Rückt live vor, bis das Schiff im Zustand [param zustand] ist; true, wenn es ihn erreicht.
func _bis_zustand(e: EchterKernAufbau, quelle: int, zustand: SchiffZustand.Wert) -> bool:
	for _i: int in SUCHE_MAX_S / SCHRITT_S:
		if _schiff(e, quelle).zustand == zustand:
			return true
		e.live(SCHRITT_S, SCHRITT_S)
	return false


func test_startschiffe_beider_besitzer_fahren_ab_der_gruendungssekunde() -> void:
	var e: EchterKernAufbau = _gegruendet()
	var t: int = e.kern.gruendungszeit_s()
	for paar: Array in [[SCHIFF_1, LINIE_1], [SCHIFF_KI, LINIE_KI]]:
		var s: Schiff = _schiff(e, paar[0] as int)
		var l: Linie = _linie(e, paar[1] as int)
		assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
		assert_int(s.linie).is_equal(l.quelle)
		assert_int(s.hafen).is_equal(l.haefen[0])
		assert_int(s.abschnitt).is_equal(0)
		assert_int(s.richtung).is_equal(Linie.Richtung.HIN)
		assert_int(s.t_start).is_equal(t)
		assert_int(s.t_ankunft).is_equal(t + _reise_s(e, l, s))
		assert_int(s.reisezaehler).is_equal(1)
		assert_array(s.posten).is_empty()
	assert_int(e.kern.fehler_wert()).is_equal(0)


func test_die_erste_abfahrt_zaehlt_im_takt_der_startlinie() -> void:
	var e: EchterKernAufbau = _gegruendet()
	var t: int = e.kern.gruendungszeit_s()
	for quelle: int in [LINIE_1, LINIE_KI]:
		var hin: Object = _linie(e, quelle).richtung(Linie.Richtung.HIN)
		var zurueck: Object = _linie(e, quelle).richtung(Linie.Richtung.ZURUECK)
		assert_int(hin.get(&"letzte_abfahrt")).is_equal(t)
		assert_int(hin.get(&"letzte_gefahren")).is_equal(t)
		assert_int(zurueck.get(&"letzte_abfahrt")).is_equal(Linie.KEINE)
		assert_int(zurueck.get(&"letzte_gefahren")).is_equal(Linie.KEINE)


func test_der_heimatkai_ist_frei_und_nur_die_ankunft_ist_geplant() -> void:
	var e: EchterKernAufbau = _gegruendet()
	var arten: Array[StringName] = []
	for ereignis: Ereignis in e.kern.warteschlange().eintraege_kopieren():
		if ereignis.quelle == SCHIFF_1 or ereignis.quelle == SCHIFF_KI:
			arten.append(ereignis.art)
			assert_int(ereignis.zeit).is_equal(_schiff(e, ereignis.quelle).t_ankunft)
	assert_array(arten).is_equal([SchiffeSystem.EREIGNIS_ANKUNFT, SchiffeSystem.EREIGNIS_ANKUNFT])
	var api: EngpassApi = (e.system(&"engpass") as Engpass).api()
	assert_int(api.kai_anfragen(SCHIFF_1, _schiff(e, SCHIFF_1).hafen)).is_equal(EngpassApi.Antwort.AM_KAI)


func test_spaetere_liegezeiten_und_der_takt_bleiben() -> void:
	var e: EchterKernAufbau = _gegruendet()
	var t: int = e.kern.gruendungszeit_s()
	var grund_s: int = e.befund.schiffe_regeldaten.grund_s
	var ankunft_1: int = _schiff(e, SCHIFF_1).t_ankunft

	assert_bool(_bis_zustand(e, SCHIFF_1, SchiffZustand.Wert.AM_KAI)).is_true()
	assert_int(_schiff(e, SCHIFF_1).hafen).is_equal(_linie(e, LINIE_1).haefen[1])
	assert_int(_schiff(e, SCHIFF_1).t_abfahrt).is_greater_equal(ankunft_1 + grund_s)

	assert_bool(_bis_zustand(e, SCHIFF_1, SchiffZustand.Wert.FAEHRT)).is_true()
	var ankunft_2: int = _schiff(e, SCHIFF_1).t_ankunft
	assert_int(_schiff(e, SCHIFF_1).t_start).is_greater_equal(ankunft_1 + grund_s)

	assert_bool(_bis_zustand(e, SCHIFF_1, SchiffZustand.Wert.AM_KAI)).is_true()
	assert_int(_schiff(e, SCHIFF_1).hafen).is_equal(_linie(e, LINIE_1).haefen[0])
	assert_int(_schiff(e, SCHIFF_1).t_abfahrt).is_greater_equal(ankunft_2 + grund_s)

	assert_bool(_bis_zustand(e, SCHIFF_1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT)).is_true()
	var takt_s: int = (e.kern._lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht).linie(LINIE_1).takt_s
	assert_int(_schiff(e, SCHIFF_1).t_abfahrt).is_equal(t + takt_s)
	assert_int(e.kern.fehler_wert()).is_equal(0)


func test_ein_nach_der_gruendung_zugeteiltes_schiff_hat_die_volle_liegezeit() -> void:
	var e: EchterKernAufbau = _gegruendet()
	var haus: SchiffeSystem = e.system(&"schiffe") as SchiffeSystem
	var neu: int = SCHIFF_1 + 1
	haus.api().schiff_anlegen(neu, 1, _linie(e, LINIE_1).haefen[0], EchterKernAufbau.KLASSE_K)

	haus.schiffszahl_teilwirkung(1, LINIE_1, 2)

	var s: Schiff = _schiff(e, neu)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s.t_abfahrt).is_greater_equal(e.kern.spielzeit_s() + e.befund.schiffe_regeldaten.grund_s)
