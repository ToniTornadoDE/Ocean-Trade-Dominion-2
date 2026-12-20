## Nachweis Story 017: Rücknahme erkennen und ihre Satzbausteine (GDD nachweis.md Edge Cases, UI Requirements „Sonderbausteine“;
## AC-39, AC-40). Die Texte kommen als Zeichenkette (`NwTexteFixture`), nie aus einer Datei. Zahlen prüft Story 015.
extends GdUnitTestSuite

const TABELLE_JSON: String = NwTexteFixture.TABELLE_JSON
const H: int = 3_600

var _s: NachweisSatz


func before_test() -> void:
	_s = NachweisSatz.aus_text(TABELLE_JSON)


func _eintrag(art: StringName, ziel: int, alt: int, neu: int, t_i: int, log_index: int = 0) -> NachweisEintrag:
	var e: NachweisEintrag = NachweisEintrag.new()
	e.kommando_art = art
	e.ziel = ziel
	e.alter_wert = alt
	e.neuer_wert = neu
	e.t_i = t_i
	e.log_index = log_index
	return e


func _e1() -> NachweisEintrag:
	return _eintrag(NachweisSatz.ART_TAKT, 1, 24 * H, 12 * H, 0)


# --- Erkennung -----------------------------------------------------------------------------------------------------

func test_erkennung_ac1_zurueck_auf_den_alten_wert_ist_ruecknahme() -> void:
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_TAKT, 1, 12 * H, 24 * H, 1_800)
	assert_bool(NachweisSatz.ist_ruecknahme(_e1(), e2)).is_true()


func test_erkennung_ac2_anderer_neuer_wert_ist_keine_ruecknahme() -> void:
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_TAKT, 1, 12 * H, 8 * H, 1_800)
	assert_bool(NachweisSatz.ist_ruecknahme(_e1(), e2)).is_false()


func test_erkennung_ac2_andere_linie_ist_keine_ruecknahme() -> void:
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_TAKT, 2, 12 * H, 24 * H, 1_800)
	assert_bool(NachweisSatz.ist_ruecknahme(_e1(), e2)).is_false()


func test_erkennung_anderer_parameter_ist_keine_ruecknahme() -> void:
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_SCHIFFSZAHL, 1, 12, 24 * H, 1_800)
	assert_bool(NachweisSatz.ist_ruecknahme(_e1(), e2)).is_false()


func test_erkennung_frueherer_eingriff_kann_nicht_ruecknehmen() -> void:
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_TAKT, 1, 12 * H, 24 * H, 1_800)
	assert_bool(NachweisSatz.ist_ruecknahme(e2, _e1())).is_false()


func test_erkennung_gleicher_zeitpunkt_entscheidet_der_log_index() -> void:
	var e1: NachweisEintrag = _eintrag(NachweisSatz.ART_TAKT, 1, 24 * H, 12 * H, 500, 3)
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_TAKT, 1, 12 * H, 24 * H, 500, 4)
	assert_bool(NachweisSatz.ist_ruecknahme(e1, e2)).is_true()
	assert_bool(NachweisSatz.ist_ruecknahme(e2, e1)).is_false()


func test_erkennung_kaeufe_und_aufloesung_sind_nie_ruecknahme() -> void:
	var e1: NachweisEintrag = _eintrag(NachweisSatz.ART_LINIE_KAUFEN, 1, 0, 0, 0)
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_LINIE_KAUFEN, 1, 0, 0, 100)
	assert_bool(NachweisSatz.ist_ruecknahme(e1, e2)).is_false()


func test_erkennung_grundsatz_zurueck_ist_ruecknahme() -> void:
	var e1: NachweisEintrag = _eintrag(NachweisSatz.ART_GRUNDSATZ, 7, 1, 2, 0)
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_GRUNDSATZ, 7, 2, 1, 60)
	assert_bool(NachweisSatz.ist_ruecknahme(e1, e2)).is_true()


func test_erkennung_aendert_die_eintraege_nicht() -> void:
	var e1: NachweisEintrag = _e1()
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_TAKT, 1, 12 * H, 24 * H, 1_800)
	e1.ergebnis = 10_000
	e2.ergebnis = -200_000
	var vorher: String = e1.zu_text() + e2.zu_text()
	NachweisSatz.ist_ruecknahme(e1, e2)
	assert_str(e1.zu_text() + e2.zu_text()).is_equal(vorher)
	assert_int(e1.ergebnis).is_equal(10_000)
	assert_int(e2.ergebnis).is_equal(-200_000)


# --- Sätze ---------------------------------------------------------------------------------------------------------

func test_satz_erster_galt_nur_dreissig_minuten() -> void:
	var was: String = _s.was(_e1(), "A")
	assert_str(_s.ruecknahme_erster(was, 1_800)).is_equal("Takt A von 24 h auf 12 h: galt nur 30 min, dann zurückgenommen.")


func test_satz_erster_dauer_ab_einer_stunde_in_stunden() -> void:
	assert_str(_s.ruecknahme_erster("X", 8 * H)).is_equal("X: galt nur 8 h, dann zurückgenommen.")


func test_satz_zweiter_teu_negativ_wuerde_mehr_abgeliefert() -> void:
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_TAKT, 1, 12 * H, 24 * H, 1_800)
	assert_str(_s.ruecknahme_zweiter(_s.was(e2, "A"), NachweisErklaerwert.URSACHE_TEU, -120)).is_equal(
			"Takt A von 12 h auf 24 h, Rücknahme. Ohne sie wären 120 TEU mehr abgeliefert worden.")


func test_satz_zweiter_teu_positiv_wuerde_weniger_abgeliefert() -> void:
	assert_str(_s.ruecknahme_zweiter("W", NachweisErklaerwert.URSACHE_TEU, 5)).is_equal(
			"W, Rücknahme. Ohne sie wären 5 TEU weniger abgeliefert worden.")


func test_satz_zweiter_wartezeit_beide_richtungen() -> void:
	assert_str(_s.ruecknahme_zweiter("W", NachweisErklaerwert.URSACHE_WARTEZEIT, 2 * H)).is_equal(
			"W, Rücknahme. Ohne sie hätten Schiffe 2 h kürzer am Kai gewartet.")
	assert_str(_s.ruecknahme_zweiter("W", NachweisErklaerwert.URSACHE_WARTEZEIT, -1_800)).is_equal(
			"W, Rücknahme. Ohne sie hätten Schiffe 30 min länger am Kai gewartet.")


func test_satz_zweiter_wartend_beide_richtungen() -> void:
	assert_str(_s.ruecknahme_zweiter("W", NachweisErklaerwert.URSACHE_WARTEND, 40)).is_equal(
			"W, Rücknahme. Ohne sie hätten am Ende 40 TEU weniger gewartet.")
	assert_str(_s.ruecknahme_zweiter("W", NachweisErklaerwert.URSACHE_WARTEND, -40)).is_equal(
			"W, Rücknahme. Ohne sie hätten am Ende 40 TEU mehr gewartet.")


func test_satz_zweiter_ohne_ursache_nur_was_und_ruecknahme() -> void:
	assert_str(_s.ruecknahme_zweiter("W", 0, 0)).is_equal("W, Rücknahme.")


func test_satz_rest_hob_den_ersten_eingriff_auf() -> void:
	assert_str(_s.ruecknahme_rest()).is_equal("Die Rücknahme hob den ersten Eingriff auf.")


func test_satz_platzhalter_im_namen_wird_nicht_erneut_ersetzt() -> void:
	assert_str(_s.ruecknahme_erster("Takt {dauer}", 60)).is_equal("Takt {dauer}: galt nur 1 min, dann zurückgenommen.")


func test_satz_zweiter_wert_null_nimmt_die_variante_ohne_warum() -> void:
	assert_str(_s.ruecknahme_zweiter("W", NachweisErklaerwert.URSACHE_TEU, 0)).is_equal("W, Rücknahme.")
	assert_str(_s.ruecknahme_zweiter("W", NachweisErklaerwert.URSACHE_WARTEZEIT, 0)).is_equal("W, Rücknahme.")


func test_satz_normaler_satz_bleibt_ohne_ruecknahme_wortlaut() -> void:
	var e2: NachweisEintrag = _eintrag(NachweisSatz.ART_TAKT, 1, 12 * H, 8 * H, 1_800)
	var text: String = _s.satz(_s.was(e2, "A"), _s.warum(NachweisErklaerwert.URSACHE_TEU, 5))
	assert_str(text).is_equal("Takt A von 12 h auf 8 h: 5 TEU mehr abgeliefert.")
	assert_str(_s.rest_satz(0, 0)).is_equal(
			"Was nach den einzelnen Eingriffen übrig bleibt: Markt, KI-Reederei und das Zusammenwirken.")


func test_texte_fehlender_ruecknahme_schluessel_gibt_null() -> void:
	var tabelle: Dictionary = (JSON.parse_string(TABELLE_JSON) as Dictionary).duplicate()
	tabelle.erase("nachweis.ruecknahme_rest")
	assert_str(NachweisSatz.pruefen(JSON.stringify(tabelle)).fehler).is_equal("fehlt:nachweis.ruecknahme_rest")
