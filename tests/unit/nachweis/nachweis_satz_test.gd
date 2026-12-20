## Nachweis Story 016: Satz mit Was und Warum, Gründe „nicht ermittelt“, Zusätze und Zahlenformat (GDD nachweis.md Regeln 9 und
## 12, 14, UI Requirements; AC-34, AC-42, AC-46, AC-47). Die Texte kommen als Zeichenkette in den Test, nie aus einer Datei.
## Die Tabelle steht in `NwTexteFixture` (gleich der Datei `assets/data/darstellung/nachweis_texte.json`, geprüft im Integrationstest).
extends GdUnitTestSuite

const SCHMAL: String = "\u202f"
const TABELLE_JSON: String = NwTexteFixture.TABELLE_JSON

var _s: NachweisSatz


func before_test() -> void:
	_s = NachweisSatz.aus_text(TABELLE_JSON)


func _eintrag(art: StringName, alt: int = 0, neu: int = 0, betrag: int = 0, t_i: int = 0) -> NachweisEintrag:
	var e: NachweisEintrag = NachweisEintrag.new()
	e.kommando_art = art
	e.alter_wert = alt
	e.neuer_wert = neu
	e.betrag = betrag
	e.t_i = t_i
	return e


# --- Laden ---------------------------------------------------------------------------------------------------------

func test_texte_laden_gueltige_tabelle() -> void:
	assert_object(_s).is_not_null()


func test_texte_laden_kein_json_gibt_null_und_grund() -> void:
	var p: NachweisSatz.TextPruefung = NachweisSatz.pruefen("{kaputt")
	assert_object(p.satz).is_null()
	assert_str(p.fehler).is_equal("kein_json")


func test_texte_laden_kein_text_gibt_null_und_grund() -> void:
	var p: NachweisSatz.TextPruefung = NachweisSatz.pruefen('{"nachweis.satz": 5}')
	assert_object(p.satz).is_null()
	assert_str(p.fehler).is_equal("kein_text")


func test_texte_laden_fehlender_schluessel_gibt_null_und_nennt_ihn() -> void:
	var tabelle: Dictionary = (JSON.parse_string(TABELLE_JSON) as Dictionary).duplicate()
	tabelle.erase("nachweis.zusatz_aufgeloest")
	var p: NachweisSatz.TextPruefung = NachweisSatz.pruefen(JSON.stringify(tabelle))
	assert_object(p.satz).is_null()
	assert_str(p.fehler).is_equal("fehlt:nachweis.zusatz_aufgeloest")


func test_texte_laden_leerer_text_gilt_als_fehlend() -> void:
	var tabelle: Dictionary = (JSON.parse_string(TABELLE_JSON) as Dictionary).duplicate()
	tabelle["nachweis.satz"] = "  "
	assert_str(NachweisSatz.pruefen(JSON.stringify(tabelle)).fehler).is_equal("fehlt:nachweis.satz")


# --- Dauer und Geld ------------------------------------------------------------------------------------------------

func test_dauer_unter_einer_stunde_minuten_abgerundet() -> void:
	assert_str(_s.dauer(2_400)).is_equal("40 min")
	assert_str(_s.dauer(3_599)).is_equal("59 min")
	assert_str(_s.dauer(0)).is_equal("0 min")
	assert_str(_s.dauer(-5)).is_equal("0 min")


func test_dauer_ab_einer_stunde_ganze_stunden_gerundet() -> void:
	assert_str(_s.dauer(3_600)).is_equal("1 h")
	assert_str(_s.dauer(5_399)).is_equal("1 h")
	assert_str(_s.dauer(5_400)).is_equal("2 h")
	assert_str(_s.dauer(28_800)).is_equal("8 h")
	assert_str(_s.dauer(172_800)).is_equal("48 h")


func test_geld_mit_vorzeichen_tausendertrenner_und_dezimalkomma() -> void:
	assert_str(_s.geld(630_000, 100, true)).is_equal("+6" + SCHMAL + "300,00 Geld")
	assert_str(_s.geld(-630_000, 100, true)).is_equal("\u22126" + SCHMAL + "300,00 Geld")


func test_geld_ohne_vorzeichen() -> void:
	assert_str(_s.geld(2_000_000, 100, false)).is_equal("20" + SCHMAL + "000,00 Geld")


func test_geld_millionen_zwei_trenner() -> void:
	assert_str(_s.geld(123_456_789_000, 100, false)).is_equal("1" + SCHMAL + "234" + SCHMAL + "567" + SCHMAL + "890,00 Geld")


func test_geld_rundet_auf_cent_halbe_von_null_weg() -> void:
	assert_str(_s.geld(1_250, 1_000, true)).is_equal("+1,25 Geld")
	assert_str(_s.geld(1_255, 1_000, true)).is_equal("+1,26 Geld")
	assert_str(_s.geld(-1_255, 1_000, true)).is_equal("\u22121,26 Geld")


func test_geld_rundung_uebertraegt_in_die_ganzen() -> void:
	assert_str(_s.geld(9_996, 1_000, false)).is_equal("10,00 Geld")


func test_geld_null_traegt_kein_vorzeichen() -> void:
	assert_str(_s.geld(0, 100, true)).is_equal("0,00 Geld")
	assert_str(_s.geld(-1, 1_000, true)).is_equal("0,00 Geld")


func test_geld_ohne_skala_ist_leer() -> void:
	assert_str(_s.geld(100, 0, true)).is_empty()


func test_geld_gesaettigter_betrag_laeuft_nicht_ueber() -> void:
	assert_str(_s.geld(Festkomma.GRENZE, 100, false)).is_not_empty()


func test_betrag_zeile_nennt_dauer() -> void:
	assert_str(_s.betrag_zeile(630_000, 100, 28_800)).is_equal("+6" + SCHMAL + "300,00 Geld in 8 h")


# --- Was, Warum, Satz (AC-1) ---------------------------------------------------------------------------------------

func test_was_takt() -> void:
	assert_str(_s.was(_eintrag(&"takt_setzen", 86_400, 43_200), "A")).is_equal("Takt A von 24 h auf 12 h")


func test_was_schiffszahl() -> void:
	assert_str(_s.was(_eintrag(&"schiffszahl_setzen", 3, 5), "B")).is_equal("Schiffe auf B von 3 auf 5")


func test_was_grundsatz_nimmt_namen_vom_aufrufer() -> void:
	assert_str(_s.was(_eintrag(&"grundsatz_setzen", 0, 1), "Fracht", "Gleichmäßig", "Schwerpunkt")) \
			.is_equal("Grundsatz Fracht von Gleichmäßig auf Schwerpunkt")


func test_was_linie_kaufen_kai_und_aufloesen() -> void:
	assert_str(_s.was(_eintrag(&"linie_kaufen"), "C")).is_equal("Neue Linie C")
	assert_str(_s.was(_eintrag(&"kai_kaufen"), "Hamburg")).is_equal("Neuer Kai in Hamburg")
	assert_str(_s.was(_eintrag(&"linie_aufloesen"), "A")).is_equal("Linie A aufgelöst")


func test_was_unbekannte_art_ist_leer() -> void:
	assert_str(_s.was(_eintrag(&"region_erschliessen"), "X")).is_empty()


func test_ac1_satz_e1_takt_a_mit_teu() -> void:
	var was: String = _s.was(_eintrag(&"takt_setzen", 86_400, 43_200), "A")
	assert_str(_s.satz(was, _s.warum(NachweisErklaerwert.URSACHE_TEU, 120))) \
			.is_equal("Takt A von 24 h auf 12 h: 120 TEU mehr abgeliefert.")


func test_ac1_ursache_null_nennt_nur_das_was() -> void:
	var was: String = _s.was(_eintrag(&"takt_setzen", 86_400, 43_200), "A")
	assert_str(_s.warum(NachweisErklaerwert.URSACHE_KEINE, 120)).is_empty()
	assert_str(_s.satz(was, _s.warum(NachweisErklaerwert.URSACHE_KEINE, 120))).is_equal("Takt A von 24 h auf 12 h.")


func test_warum_richtung_folgt_dem_vorzeichen_des_erklaerwerts() -> void:
	assert_str(_s.warum(1, -30)).is_equal("30 TEU weniger abgeliefert")
	assert_str(_s.warum(2, -2_400)).is_equal("Schiffe warteten 40 min kürzer am Kai")
	assert_str(_s.warum(2, 28_800)).is_equal("Schiffe warteten 8 h länger am Kai")
	assert_str(_s.warum(3, -15)).is_equal("Am Ende warteten 15 TEU weniger auf Abholung")
	assert_str(_s.warum(3, 15)).is_equal("Am Ende warteten 15 TEU mehr auf Abholung")


func test_warum_unbekannte_ursache_ist_leer() -> void:
	assert_str(_s.warum(7, 5)).is_empty()


func test_rest_satz_ohne_und_mit_warum() -> void:
	var fest: String = "Was nach den einzelnen Eingriffen übrig bleibt: Markt, KI-Reederei und das Zusammenwirken."
	assert_str(_s.rest_satz(0, 0)).is_equal(fest)
	assert_str(_s.rest_satz(1, -30)).is_equal(fest + " Dabei 30 TEU weniger abgeliefert.")


func test_stufe_wort() -> void:
	assert_str(_s.stufe_wort(0)).is_equal("kaum Wirkung")
	assert_str(_s.stufe_wort(2)).is_equal("Plus · mittel")
	assert_str(_s.stufe_wort(-1)).is_equal("Minus · klein")
	assert_str(_s.stufe_wort(-3)).is_equal("Minus · groß")


func test_zusammen_zeile() -> void:
	assert_str(_s.zusammen_zeile(1, 630_000, 100)).is_equal("zusammen: Plus · klein +6" + SCHMAL + "300,00 Geld")
	assert_str(_s.zusammen_zeile(0, 0, 100)).is_equal("zusammen: kaum Wirkung 0,00 Geld")


# --- Nicht ermittelt -----------------------------------------------------------------------------------------------

func _grund(e: NachweisEintrag) -> String:
	return _s.grund(e, 2, 1, 21)


func _mit_grund(art: StringName, grund: StringName, k: int = 0) -> NachweisEintrag:
	var e: NachweisEintrag = _eintrag(art)
	e.grund = grund
	e.k = k
	return e


func test_grund_grenze_massnahme_mit_rest_bei_k_ab_zwei() -> void:
	assert_str(_grund(_mit_grund(&"takt_setzen", NachweisEintrag.GRUND_GRENZE_ERREICHT, 3))) \
			.is_equal("In diesem Fenster hatten schon 2 Maßnahmen einen Nachweis. Die Wirkung steckt in Zusammenspiel/Markt.")


func test_grund_grenze_investition_bei_k_eins_ohne_namen() -> void:
	assert_str(_grund(_mit_grund(&"linie_kaufen", NachweisEintrag.GRUND_GRENZE_ERREICHT, 1))) \
			.is_equal("In diesem Fenster hatten schon 1 Investitionen einen Nachweis. Ihre Wirkung bleibt ohne Namen.")


func test_grund_grenze_kai_und_aufloesen_zaehlen_als_investition() -> void:
	for art: StringName in [&"kai_kaufen", &"linie_aufloesen"]:
		assert_str(_grund(_mit_grund(art, NachweisEintrag.GRUND_GRENZE_ERREICHT, 2))).contains("Investitionen")


func test_grund_grenze_ohne_gesetztes_k_nennt_keinen_zusatz() -> void:
	assert_str(_grund(_mit_grund(&"takt_setzen", NachweisEintrag.GRUND_GRENZE_ERREICHT, 0))) \
			.is_equal("In diesem Fenster hatten schon 2 Maßnahmen einen Nachweis.")


func test_grund_die_vier_weiteren_gruende() -> void:
	assert_str(_grund(_mit_grund(&"takt_setzen", NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT))) \
			.is_equal("Der Ausgangsstand für den Vergleich fehlt.")
	assert_str(_grund(_mit_grund(&"takt_setzen", NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT))) \
			.is_equal("Die Vergleichsrechnung brach 21-mal ab.")
	assert_str(_grund(_mit_grund(&"takt_setzen", NachweisEintrag.GRUND_REGELDATEN_GEAENDERT))) \
			.is_equal("Die Spielregeln wurden während der Rechnung geändert.")
	assert_str(_grund(_mit_grund(&"takt_setzen", NachweisEintrag.GRUND_WERT_UNGUELTIG))) \
			.is_equal("Ein Wert lag außerhalb des Rechenbereichs.")


func test_grund_ohne_grund_ist_leer() -> void:
	assert_str(_grund(_eintrag(&"takt_setzen"))).is_empty()


func test_nicht_ermittelt_satz_ohne_schlusspunkt_des_satzes() -> void:
	var e: NachweisEintrag = _mit_grund(&"takt_setzen", NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	e.alter_wert = 86_400
	e.neuer_wert = 43_200
	assert_str(_s.satz_nicht_ermittelt(_s.was(e, "A"), _grund(e))) \
			.is_equal("Takt A von 24 h auf 12 h: Der Ausgangsstand für den Vergleich fehlt.")


# --- Zusätze (AC-2, AC-3, AC-4) ------------------------------------------------------------------------------------

func test_ac2_kurzes_fenster_nennt_x_von_y() -> void:
	var e: NachweisEintrag = _eintrag(&"takt_setzen", 86_400, 43_200, 0, 0)
	assert_str(_s.kurzes_fenster(e, 10_800, 43_200)) \
			.is_equal("Das Fenster war kürzer als ein Umlauf (3 h von 12 h); spätere Wirkung fehlt.")


func test_ac2_x_ist_ende_minus_t_i() -> void:
	var e: NachweisEintrag = _eintrag(&"takt_setzen", 86_400, 43_200, 0, 7_200)
	assert_str(_s.kurzes_fenster(e, 10_800, 43_200)).contains("(1 h von 12 h)")


func test_ac2_voller_umlauf_ohne_hinweis() -> void:
	var e: NachweisEintrag = _eintrag(&"takt_setzen", 86_400, 43_200, 0, 0)
	assert_str(_s.kurzes_fenster(e, 43_200, 43_200)).is_empty()
	assert_str(_s.kurzes_fenster(e, 50_000, 43_200)).is_empty()


func test_ac2_grundsatz_und_kaikauf_ohne_hinweis() -> void:
	assert_str(_s.kurzes_fenster(_eintrag(&"grundsatz_setzen"), 10_800, 43_200)).is_empty()
	assert_str(_s.kurzes_fenster(_eintrag(&"kai_kaufen"), 10_800, 43_200)).is_empty()


func test_ac2_ohne_umlauf_ohne_hinweis() -> void:
	assert_str(_s.kurzes_fenster(_eintrag(&"takt_setzen"), 10_800, 0)).is_empty()
	assert_str(_s.kurzes_fenster(_eintrag(&"linie_kaufen"), 10_800, -1)).is_empty()


func test_ac2_aufgeloeste_linie_nimmt_umlauf_zur_aufloesung_vom_aufrufer() -> void:
	assert_str(_s.kurzes_fenster(_eintrag(&"takt_setzen"), 3_600, 7_200)).contains("(1 h von 2 h)")


func test_fenster_am_hoechstwert() -> void:
	assert_str(_s.fenster_hoechst(172_800, 172_800)).is_equal("Fenster 48 h")
	assert_str(_s.fenster_hoechst(172_801, 172_800)).is_equal("Fenster 48 h")
	assert_str(_s.fenster_hoechst(172_799, 172_800)).is_empty()
	assert_str(_s.fenster_hoechst(100, 0)).is_empty()


func test_ac3_einmalig_gezahlt_bei_linienkauf() -> void:
	var e: NachweisEintrag = _eintrag(&"linie_kaufen", 0, 0, 2_000_000)
	assert_str(_s.einmalig_gezahlt(e, 100)).is_equal("Einmalig gezahlt: 20" + SCHMAL + "000,00 Geld")


func test_ac3_einmalig_gezahlt_bei_kaikauf_nicht_bei_massnahmen() -> void:
	assert_str(_s.einmalig_gezahlt(_eintrag(&"kai_kaufen", 0, 0, 500_000), 100)).is_equal("Einmalig gezahlt: 5" + SCHMAL + "000,00 Geld")
	assert_str(_s.einmalig_gezahlt(_eintrag(&"takt_setzen", 1, 2, 500_000), 100)).is_empty()
	assert_str(_s.einmalig_gezahlt(_eintrag(&"linie_aufloesen", 0, 0, 0), 100)).is_empty()


func test_ac3_noch_kein_schiff_zugeteilt() -> void:
	assert_str(_s.ohne_schiff()).is_equal("noch kein Schiff zugeteilt")


func test_ac4_aufgeloest() -> void:
	assert_str(_s.aufgeloest()).is_equal("aufgelöst")


# --- Platzhalter, Richtung, Kombination ----------------------------------------------------------------------------

func test_namen_mit_platzhalter_erscheinen_woertlich() -> void:
	var e: NachweisEintrag = _eintrag(&"takt_setzen", 86_400, 43_200)
	assert_str(_s.was(e, "{warum}")).is_equal("Takt {warum} von 24 h auf 12 h")
	assert_str(_s.was(e, "{neu}")).is_equal("Takt {neu} von 24 h auf 12 h")
	assert_str(_s.was(_eintrag(&"grundsatz_setzen"), "G", "{neu}", "{alt}")).is_equal("Grundsatz G von {neu} auf {alt}")
	assert_str(_s.satz(_s.was(e, "{warum}"), _s.warum(1, 120))) \
			.is_equal("Takt {warum} von 24 h auf 12 h: 120 TEU mehr abgeliefert.")


func test_richtung_folgt_delta_nicht_dem_beitrag() -> void:
	# GDD erklaerwert_rang: c_wz = −sign(Δws)·…; positives Ergebnis braucht positives c, also negatives Δws = „kürzer“.
	assert_str(_s.warum(NachweisErklaerwert.URSACHE_WARTEZEIT, -3_600)).contains("kürzer")
	assert_str(_s.warum(NachweisErklaerwert.URSACHE_WARTEND, -10)).contains("weniger")


func test_satz_mit_zusatz_kurzes_fenster() -> void:
	var e: NachweisEintrag = _eintrag(&"takt_setzen", 86_400, 43_200, 0, 0)
	var text: String = _s.satz(_s.was(e, "A"), _s.warum(1, 120)) + " " + _s.kurzes_fenster(e, 10_800, 43_200)
	assert_str(text).is_equal("Takt A von 24 h auf 12 h: 120 TEU mehr abgeliefert. Das Fenster war kürzer als ein Umlauf (3 h von 12 h); spätere Wirkung fehlt.")
