## Prüft [EinstiegZiele] und [ZieleWerte] (einstieg/025, AC-1 bis AC-4; GDD Einstieg Regeln 15 und 17, `ziel_fortschritt`,
## AC-33, AC-34, AC-35, AC-38). Reine Rechnung über feste Sichten; die echten Lesesichten prüft
## `tests/integration/einstieg/einstieg_ziele_lesesicht_test.gd`.
extends GdUnitTestSuite

const SPIELER: int = 1
const FREMD: int = 2
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const NEW_YORK: int = 3
const SAVANNAH: int = 4
const EUROPA: int = 1
const NORDAMERIKA: int = 2
const JETZT: int = 1_000_000
const STUNDE: int = 3600
const STUFEN_H: Array[int] = [24, 12, 8, 6]
const STARTLINIE: int = 10
const FERNLINIE: int = 20
const PREIS_REGION: int = 6_000_000
const PREIS_REGION_ZWEI: int = 10_800_000
const PREIS_LINIE: int = 2_000_000
const PREIS_SCHIFF: int = 7_200_000
const SUMME: int = PREIS_REGION + PREIS_LINIE + PREIS_SCHIFF
const TEU: int = 120


func _werte(reihenfolge: Array[StringName] = [EinstiegZiele.Z1, EinstiegZiele.Z2, EinstiegZiele.Z3] as Array[StringName]) -> ZieleWerte:
	return ZieleWerte.aus_text(JSON.stringify({"ziel_reihenfolge": reihenfolge, "ziel_fernhafen": NEW_YORK}))


func _eingang(kasse: int = 0) -> EinstiegZiele.Eingang:
	var e: EinstiegZiele.Eingang = EinstiegZiele.Eingang.new()
	e.besitzer = SPIELER
	e.jetzt_s = JETZT
	e.schwelle_s = 24 * STUNDE
	for h: int in STUFEN_H:
		e.takt_stufen_s.append(h * STUNDE)
	e.heimathafen = HAMBURG
	e.heimatregion = EUROPA
	e.hafen_region = {HAMBURG: EUROPA, ROTTERDAM: EUROPA, NEW_YORK: NORDAMERIKA, SAVANNAH: NORDAMERIKA}
	e.preis_region_erste = PREIS_REGION
	e.teu_je_punkt = TEU
	e.investitionen = InvestitionenLesesicht.BesitzerSicht.new()
	e.investitionen.besitzer = SPIELER
	e.investitionen.regionen = [EUROPA] as Array[int]
	e.investitionen.preis_naechste_region = PREIS_REGION
	e.investitionen.preis_linie = PREIS_LINIE
	e.investitionen.preis_schiff = {1: PREIS_SCHIFF, 2: PREIS_SCHIFF * 3}
	_kasse(e, kasse)
	return e


func _kasse(e: EinstiegZiele.Eingang, kasse: int) -> void:
	var i: InvestitionenLesesicht.BesitzerSicht = e.investitionen
	i.kasse_bekannt = true
	i.kasse = kasse
	i.gedeckt_region = kasse >= i.preis_naechste_region
	i.gedeckt_linie = kasse >= i.preis_linie
	for klasse: int in i.preis_schiff:
		i.gedeckt_schiff[klasse] = kasse >= i.preis_schiff[klasse]


func _region_kaufen(e: EinstiegZiele.Eingang, region: int = NORDAMERIKA) -> void:
	e.investitionen.regionen.append(region)
	e.investitionen.preis_naechste_region = PREIS_REGION_ZWEI


func _linie(e: EinstiegZiele.Eingang, quelle: int, takt_h: int, schiffe: int, haefen: Array[int] = [HAMBURG, ROTTERDAM],
		besitzer: int = SPIELER) -> LiniennetzLesesicht.LinienSicht:
	var l: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
	l.quelle = quelle
	l.besitzer = besitzer
	l.haefen = haefen
	l.takt_h = takt_h
	l.takt_s = takt_h * STUNDE
	l.takt_stufe = STUFEN_H.find(takt_h)
	l.schiffe_bedarf = 1
	l.frei_ab_hin = JETZT
	e.linien.append(l)
	for i: int in schiffe:
		_schiff(e, quelle, besitzer)
	return l


func _schiff(e: EinstiegZiele.Eingang, linie: int, besitzer: int = SPIELER) -> SchiffeLesesicht.SchiffSicht:
	var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	s.quelle = 100 + e.schiffe.size()
	s.besitzer = besitzer
	s.linie = linie
	s.hafen = HAMBURG
	s.zustand = SchiffeLesesicht.ZUSTAND_UNZUGETEILT if linie == 0 else SchiffeLesesicht.ZUSTAND_FAEHRT
	e.schiffe.append(s)
	return s


func _gefuellt(w: EinstiegZiele.Wahl) -> int:
	return w.segmente.count(true)


# AC-1: Tabelle in GDD AC-33
func test_ac1_tabelle_ergibt_ziel_stufe_und_segmente() -> void:
	# Takt (0: keine eigene Linie), Schiffe, teil2_fertig, Fernlinie mit Schiff, Ziel, Stufe, gefüllte Segmente
	var zeilen: Array[Array] = [
		[24, 1, false, false, EinstiegZiele.Z1, EinstiegZiele.STUFE_A, 1],
		[24, 1, true, false, EinstiegZiele.Z1, EinstiegZiele.STUFE_A, 2],
		[0, 0, false, false, EinstiegZiele.Z1, EinstiegZiele.STUFE_B, 1],
		[12, 0, false, false, EinstiegZiele.Z1, EinstiegZiele.STUFE_C, 1],
		[12, 1, false, false, EinstiegZiele.Z2, EinstiegZiele.STUFE_RUHIG, 2],
		[6, 1, false, false, EinstiegZiele.Z2, EinstiegZiele.STUFE_RUHIG, 2],
		[12, 1, true, false, EinstiegZiele.Z3, EinstiegZiele.STUFE_A, 3],
		[24, 1, true, true, EinstiegZiele.Z1, EinstiegZiele.STUFE_A, 3],
		[12, 1, true, true, EinstiegZiele.KEINES, &"", 4],
	]
	for z: Array in zeilen:
		var e: EinstiegZiele.Eingang = _eingang()
		if z[0] > 0:
			_linie(e, STARTLINIE, z[0], z[1])
		if z[3]:
			_region_kaufen(e)
			_linie(e, FERNLINIE, 24, 1, [HAMBURG, NEW_YORK] as Array[int])
		e.teil2_fertig = z[2]

		var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

		assert_str(w.ziel).override_failure_message("Ziel in %s: %s" % [z, w.ziel]).is_equal(z[4])
		assert_str(w.stufe).override_failure_message("Stufe in %s: %s" % [z, w.stufe]).is_equal(z[5])
		assert_int(w.segmente.size()).is_equal(4)
		assert_int(_gefuellt(w)).override_failure_message("Segmente in %s" % [z]).is_equal(z[6])


func test_ac1_andere_reihenfolge_in_den_daten_aendert_das_ziel() -> void:
	var e: EinstiegZiele.Eingang = _eingang()
	_linie(e, STARTLINIE, 24, 1)
	e.teil2_fertig = true

	var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte([EinstiegZiele.Z3, EinstiegZiele.Z2, EinstiegZiele.Z1] as Array[StringName]))

	assert_str(w.ziel).is_equal(EinstiegZiele.Z3)
	# Die Segmente folgen der Reihenfolge: erste Fahrt, Z3, Z2, Z1.
	assert_array(w.segmente).is_equal([true, false, true, false])


func test_ac1_nur_eigene_aktive_linien_mit_bekanntem_takt_zaehlen() -> void:
	var faelle: Dictionary = {
		"fremde Linie": func(e: EinstiegZiele.Eingang) -> void: _linie(e, 5, 12, 1, [HAMBURG, ROTTERDAM] as Array[int], FREMD),
		"aufgelöst": func(e: EinstiegZiele.Eingang) -> void: _linie(e, 5, 12, 1).status = LiniennetzApi.Status.AUFGELOEST,
		"Takt unbekannt": func(e: EinstiegZiele.Eingang) -> void: _linie(e, 5, 12, 1).takt_h = LiniennetzLesesicht.KEINE,
		"Schiff scheidet aus": func(e: EinstiegZiele.Eingang) -> void:
			_linie(e, 5, 12, 0)
			_schiff(e, 5).ausscheidend = true,
	}
	for name: String in faelle:
		var e: EinstiegZiele.Eingang = _eingang()
		_linie(e, STARTLINIE, 24, 1)
		(faelle[name] as Callable).call(e)
		assert_str(EinstiegZiele.waehlen(e, _werte()).ziel).override_failure_message(name).is_equal(EinstiegZiele.Z1)


func test_z1_a_nennt_die_wartezeit_nur_wenn_ein_schiff_laenger_als_zwei_stunden_wartet() -> void:
	# [Zustand, Sekunden bis t_abfahrt, Text, Stunden]
	var wartet: int = SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT
	var zeilen: Array[Array] = [
		[wartet, 17 * STUNDE + 1800, EinstiegZiele.TEXT_TAKT_WARTET, 17],
		[wartet, 17 * STUNDE, EinstiegZiele.TEXT_TAKT_WARTET, 16],
		[wartet, 2 * STUNDE + 1, EinstiegZiele.TEXT_TAKT_WARTET, 2],
		[wartet, 2 * STUNDE, EinstiegZiele.TEXT_TAKT_ABFAHRT, EinstiegZiele.KEIN_WERT],
		[SchiffeLesesicht.ZUSTAND_AM_KAI, 17 * STUNDE, EinstiegZiele.TEXT_TAKT_ABFAHRT, EinstiegZiele.KEIN_WERT],
	]
	for z: Array in zeilen:
		var e: EinstiegZiele.Eingang = _eingang()
		_linie(e, STARTLINIE, 24, 1).frei_ab_hin = JETZT + 5 * STUNDE
		e.schiffe[0].zustand = z[0]
		e.schiffe[0].hafen = ROTTERDAM
		e.schiffe[0].t_abfahrt = JETZT + z[1]

		var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

		assert_str(w.text).override_failure_message(str(z)).is_equal(z[2])
		assert_int(w.stunden).is_equal(z[3])
		assert_int(w.hafen).is_equal(ROTTERDAM if z[2] == EinstiegZiele.TEXT_TAKT_WARTET else HAMBURG)
		assert_int(w.abfahrt_s).is_equal(EinstiegZiele.KEIN_WERT if z[2] == EinstiegZiele.TEXT_TAKT_WARTET else JETZT + 5 * STUNDE)
		assert_int(w.takt_alt_h).is_equal(24)
		assert_int(w.takt_neu_h).is_equal(12)
		assert_int(w.linie).is_equal(STARTLINIE)
		assert_int(w.fortschritt_pm).is_equal(EinstiegZiele.KEIN_WERT)


func test_z1_a_ohne_abfahrt_in_der_zukunft_nennt_keine_zeit() -> void:
	for frei_ab: int in [JETZT, LiniennetzLesesicht.KEINE]:
		var e: EinstiegZiele.Eingang = _eingang()
		_linie(e, STARTLINIE, 24, 1).frei_ab_hin = frei_ab

		var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

		assert_str(w.text).is_equal(EinstiegZiele.TEXT_TAKT_OHNE_ZEIT)
		assert_int(w.stunden).is_equal(EinstiegZiele.KEIN_WERT)
		assert_int(w.abfahrt_s).is_equal(EinstiegZiele.KEIN_WERT)


func test_z1_a_ohne_schiff_auf_der_startlinie_gilt_die_naechste_eigene_linie() -> void:
	var e: EinstiegZiele.Eingang = _eingang()
	_linie(e, STARTLINIE + 2, 24, 1)
	_linie(e, STARTLINIE + 1, 24, 1)
	_linie(e, STARTLINIE, 24, 0)

	assert_int(EinstiegZiele.waehlen(e, _werte()).linie).is_equal(STARTLINIE + 1)


func test_z1_b_nennt_den_preis_und_ob_die_kasse_ihn_deckt() -> void:
	for kasse: int in [PREIS_LINIE - 1, PREIS_LINIE]:
		var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(_eingang(kasse), _werte())

		assert_str(w.text).is_equal(EinstiegZiele.TEXT_TAKT_KEINE_LINIE)
		assert_int(w.preis_linie).is_equal(PREIS_LINIE)
		assert_bool(w.kauf_gedeckt).is_equal(kasse == PREIS_LINIE)
		assert_int(w.linie).is_equal(EinstiegZiele.KEIN_WERT)


func test_z1_c_nennt_die_eigene_linie_mit_der_kleinsten_quelle() -> void:
	var e: EinstiegZiele.Eingang = _eingang()
	_linie(e, STARTLINIE + 1, 12, 0)
	_linie(e, STARTLINIE, 12, 0)

	var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

	assert_str(w.text).is_equal(EinstiegZiele.TEXT_TAKT_OHNE_SCHIFF)
	assert_int(w.linie).is_equal(STARTLINIE)


# Der Erfüllt-Text zu Z1 (UX-Spec, „Texte der Ziele“): „doppelt so oft“ nur bei der halben Stufe derselben Linie.
func test_z1_erfuellt_nennt_den_gewaehlten_takt_und_den_bedarf() -> void:
	# [neuer Takt, Bedarf, Text]
	var zeilen: Array[Array] = [
		[12, 1, EinstiegZiele.TEXT_TAKT_ERFUELLT_DOPPELT],
		[8, 1, EinstiegZiele.TEXT_TAKT_ERFUELLT],
		[6, 2, EinstiegZiele.TEXT_TAKT_ERFUELLT_BEDARF],
		[12, LiniennetzLesesicht.KEINE, EinstiegZiele.TEXT_TAKT_ERFUELLT],
	]
	for z: Array in zeilen:
		var e: EinstiegZiele.Eingang = _eingang()
		var l: LiniennetzLesesicht.LinienSicht = _linie(e, STARTLINIE, 24, 1)
		var vorher: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())
		assert_object(EinstiegZiele.erfuellt(vorher, e, _werte())).is_null()
		l.takt_h = z[0]
		l.schiffe_bedarf = z[1]

		var w: EinstiegZiele.Wahl = EinstiegZiele.erfuellt(vorher, e, _werte())

		assert_str(w.ziel).is_equal(EinstiegZiele.Z1)
		assert_str(w.stufe).is_equal(EinstiegZiele.STUFE_ERFUELLT)
		assert_str(w.text).override_failure_message(str(z)).is_equal(z[2])
		assert_int(w.takt_neu_h).is_equal(z[0])
		assert_int(w.schiffe).is_equal(1)
		assert_int(w.bedarf).is_equal(z[1])
		assert_int(_gefuellt(w)).is_equal(2)


func test_z1_erfuellt_durch_eine_andere_linie_sagt_nicht_doppelt_so_oft() -> void:
	var e: EinstiegZiele.Eingang = _eingang()
	_linie(e, STARTLINIE, 24, 1)
	var vorher: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())
	_linie(e, STARTLINIE + 1, 12, 1)

	var w: EinstiegZiele.Wahl = EinstiegZiele.erfuellt(vorher, e, _werte())

	assert_str(w.text).is_equal(EinstiegZiele.TEXT_TAKT_ERFUELLT)
	assert_int(w.linie).is_equal(STARTLINIE + 1)


func test_z2_und_z3_haben_keinen_eigenen_erfuellt_text() -> void:
	var e: EinstiegZiele.Eingang = _eingang()
	_linie(e, STARTLINIE, 12, 1)
	var z2: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())
	e.teil2_fertig = true
	assert_object(EinstiegZiele.erfuellt(z2, e, _werte())).is_null()
	var z3: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())
	_region_kaufen(e)
	_linie(e, FERNLINIE, 24, 1, [HAMBURG, NEW_YORK] as Array[int])
	assert_object(EinstiegZiele.erfuellt(z3, e, _werte())).is_null()
	assert_str(EinstiegZiele.waehlen(e, _werte()).text).is_equal(EinstiegZiele.TEXT_ALLE_ERFUELLT)


func _z3(kasse: int) -> EinstiegZiele.Eingang:
	var e: EinstiegZiele.Eingang = _eingang(kasse)
	_linie(e, STARTLINIE, 12, 1)
	e.teil2_fertig = true
	return e


# AC-2: GDD AC-34, Stufe (a)
func test_ac2_fortschritt_in_stufe_a() -> void:
	var zeilen: Dictionary = {-500_000: 0, 0: 0, 3_800_000: 250, 10_630_000: 699, 15_200_000: 1000, 20_000_000: 1000}
	for kasse: int in zeilen:
		var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(_z3(kasse), _werte())

		assert_str(w.stufe).is_equal(EinstiegZiele.STUFE_A)
		assert_int(w.fortschritt_pm).override_failure_message("Kasse %d: %d" % [kasse, w.fortschritt_pm]) \
				.is_equal(zeilen[kasse])
		assert_int(w.summe).is_equal(SUMME)
		assert_int(w.gespart).is_equal(clampi(kasse, 0, SUMME))
		assert_bool(w.kauf_gedeckt).is_equal(kasse >= PREIS_REGION)
		assert_str(w.text).is_equal(EinstiegZiele.TEXT_FERN_REGION if kasse >= PREIS_REGION else EinstiegZiele.TEXT_FERN_SPAREN)
		assert_int(w.hafen).is_equal(HAMBURG)
		assert_int(w.fernhafen).is_equal(NEW_YORK)
		assert_int(w.preis_region).is_equal(PREIS_REGION)


func test_ac2_kauf_von_region_linie_und_schiff_haelt_den_fortschritt() -> void:
	var e: EinstiegZiele.Eingang = _z3(SUMME)
	assert_int(EinstiegZiele.waehlen(e, _werte()).fortschritt_pm).is_equal(1000)

	_region_kaufen(e)
	_kasse(e, SUMME - PREIS_REGION)
	var b: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())
	_linie(e, FERNLINIE, 24, 0, [HAMBURG, NEW_YORK] as Array[int])
	_kasse(e, PREIS_SCHIFF)
	var c: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())
	_schiff(e, 0)
	_kasse(e, 0)
	var d: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

	assert_array([b.stufe, c.stufe, d.stufe]).is_equal([EinstiegZiele.STUFE_B, EinstiegZiele.STUFE_C, EinstiegZiele.STUFE_D])
	assert_array([b.fortschritt_pm, c.fortschritt_pm, d.fortschritt_pm]).is_equal([1000, 1000, 1000])
	assert_array([b.text, c.text, d.text]).is_equal(
			[EinstiegZiele.TEXT_FERN_LINIE_UND_SCHIFF, EinstiegZiele.TEXT_FERN_SCHIFF, EinstiegZiele.TEXT_FERN_ZUTEILEN])
	assert_array([b.kauf_gedeckt, c.kauf_gedeckt]).is_equal([true, true])
	assert_int(b.region).is_equal(NORDAMERIKA)
	assert_int(b.fernhafen).is_equal(EinstiegZiele.KEIN_WERT)
	assert_int(c.preis_schiff).is_equal(PREIS_SCHIFF)
	assert_int(d.linie).is_equal(FERNLINIE)


# Der Preis der ersten zugekauften Region gilt weiter, auch wenn die nächste mehr kostet (GDD Formulas, Example).
func test_ac2_nach_dem_kauf_der_region_bleibt_ein_teilweiser_fortschritt() -> void:
	var e: EinstiegZiele.Eingang = _z3(10_630_000)
	assert_int(EinstiegZiele.waehlen(e, _werte()).fortschritt_pm).is_equal(699)

	_region_kaufen(e)
	_kasse(e, 10_630_000 - PREIS_REGION)

	var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())
	assert_int(w.fortschritt_pm).is_equal(699)
	assert_int(w.summe).is_equal(SUMME)


func test_ac2_ein_freies_schiff_zaehlt_als_bezahlt() -> void:
	var e: EinstiegZiele.Eingang = _z3(3_800_000)
	_schiff(e, 0)
	assert_int(EinstiegZiele.waehlen(e, _werte()).fortschritt_pm).is_equal(724)

	_region_kaufen(e)
	assert_str(EinstiegZiele.waehlen(e, _werte()).text).is_equal(EinstiegZiele.TEXT_FERN_LINIE)


func test_ac2_fremde_und_ausscheidende_schiffe_sind_nicht_frei() -> void:
	var e: EinstiegZiele.Eingang = _z3(3_800_000)
	_schiff(e, 0, FREMD)
	_schiff(e, 0).ausscheidend = true
	assert_int(EinstiegZiele.waehlen(e, _werte()).fortschritt_pm).is_equal(250)


func test_ac2_offene_erloese_aendern_nur_die_anzeige_offen() -> void:
	var e: EinstiegZiele.Eingang = _z3(3_800_000)
	assert_int(EinstiegZiele.waehlen(e, _werte()).offen).is_equal(EinstiegZiele.KEIN_WERT)
	e.erloese_offen = 20_000_000

	var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

	assert_int(w.offen).is_equal(20_000_000)
	assert_int(w.fortschritt_pm).is_equal(250)
	assert_int(w.gespart).is_equal(3_800_000)
	assert_bool(w.kauf_gedeckt).is_false()


func test_ac2_fehlende_preise_oder_kasse_ergeben_keinen_wert() -> void:
	var ohne_kasse: EinstiegZiele.Eingang = _z3(3_800_000)
	ohne_kasse.investitionen.kasse_bekannt = false
	var ohne_sicht: EinstiegZiele.Eingang = _z3(3_800_000)
	ohne_sicht.investitionen = null
	for e: EinstiegZiele.Eingang in [ohne_kasse, ohne_sicht]:
		var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())
		assert_str(w.ziel).is_equal(EinstiegZiele.Z3)
		assert_int(w.fortschritt_pm).is_equal(EinstiegZiele.KEIN_WERT)
		assert_int(w.gespart).is_equal(EinstiegZiele.KEIN_WERT)
	assert_int(EinstiegZiele.waehlen(ohne_sicht, _werte()).summe).is_equal(EinstiegZiele.KEIN_WERT)


func test_z3_stufe_b_nennt_die_weitere_region_mit_der_kleinsten_kennung() -> void:
	var e: EinstiegZiele.Eingang = _z3(0)
	_region_kaufen(e, 5)
	_region_kaufen(e, 4)
	assert_int(EinstiegZiele.waehlen(e, _werte()).region).is_equal(4)


func test_z3_eine_linie_in_einer_fremden_region_allein_ist_keine_fernlinie() -> void:
	var e: EinstiegZiele.Eingang = _z3(0)
	_region_kaufen(e)
	_linie(e, FERNLINIE, 24, 1, [NEW_YORK, SAVANNAH] as Array[int])
	assert_str(EinstiegZiele.waehlen(e, _werte()).stufe).is_equal(EinstiegZiele.STUFE_B)


# AC-3: kein vorgetäuschter Engpass
func test_ac3_leere_liste_nennt_weder_ort_noch_zeit_noch_fortschritt() -> void:
	var e: EinstiegZiele.Eingang = _eingang()
	_linie(e, STARTLINIE, 12, 1).frei_ab_hin = JETZT + 5 * STUNDE

	var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

	assert_str(w.text).is_equal(EinstiegZiele.TEXT_BRENNPUNKT_RUHIG)
	assert_int(w.teu_je_punkt).is_equal(TEU)
	for wert: int in [w.hafen, w.fernhafen, w.region, w.linie, w.stunden, w.abfahrt_s, w.fortschritt_pm, w.summe]:
		assert_int(wert).is_equal(EinstiegZiele.KEIN_WERT)


func test_ac3_brennpunkt_in_der_liste_ergibt_die_stufe_ansehen() -> void:
	var e: EinstiegZiele.Eingang = _eingang()
	_linie(e, STARTLINIE, 12, 1)
	e.brennpunkte = 1

	var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

	assert_str(w.stufe).is_equal(EinstiegZiele.STUFE_ANSEHEN)
	assert_str(w.text).is_equal(EinstiegZiele.TEXT_BRENNPUNKT_ANSEHEN)
	assert_int(w.fortschritt_pm).is_equal(EinstiegZiele.KEIN_WERT)


# AC-4: Ohne Speicher steht die Ersatzkarte, gleich wie die Welt aussieht
func test_ac4_ohne_speicher_steht_die_ersatzkarte() -> void:
	for e: EinstiegZiele.Eingang in [_eingang(), _z3(SUMME)]:
		e.ohne_speicher = true

		var w: EinstiegZiele.Wahl = EinstiegZiele.waehlen(e, _werte())

		assert_str(w.ziel).is_equal(EinstiegZiele.OHNE_SPEICHER)
		assert_str(w.text).is_equal(EinstiegZiele.TEXT_OHNE_SPEICHER)
		assert_array(w.segmente).is_empty()
		assert_int(w.fortschritt_pm).is_equal(EinstiegZiele.KEIN_WERT)
		assert_bool(w.kauf_gedeckt).is_false()


func test_werte_datei_ist_gueltig_und_traegt_die_startwerte() -> void:
	var w: ZieleWerte = ZieleWerte.aus_text(FileAccess.get_file_as_string(ZieleWerte.DATEI))
	assert_array(w.reihenfolge).is_equal([EinstiegZiele.Z1, EinstiegZiele.Z2, EinstiegZiele.Z3])
	assert_int(w.fernhafen).is_equal(NEW_YORK)


func test_werte_ungueltige_daten_ergeben_null() -> void:
	for roh: String in ["", "[]", "{}", '{"ziel_reihenfolge": ["Z1", "Z2"], "ziel_fernhafen": 3}',
			'{"ziel_reihenfolge": ["Z1", "Z2", "Z2"], "ziel_fernhafen": 3}',
			'{"ziel_reihenfolge": ["Z1", "Z2", "Z4"], "ziel_fernhafen": 3}',
			'{"ziel_reihenfolge": ["Z1", "Z2", 3], "ziel_fernhafen": 3}',
			'{"ziel_reihenfolge": ["Z1", "Z2", "Z3"]}', '{"ziel_reihenfolge": ["Z1", "Z2", "Z3"], "ziel_fernhafen": 0}',
			'{"ziel_reihenfolge": ["Z1", "Z2", "Z3"], "ziel_fernhafen": 2.5}']:
		assert_object(ZieleWerte.aus_text(roh)).override_failure_message(roh).is_null()
