## Prüft die Werte-Datei der Spielstand-Meldungen (Spielstand-Story 038): Texte des Menü-Grunds, der Sperre, des
## Sheets „Speichern nicht möglich“ und der gesperrten Einträge, dazu die Maße. Fehlt ein Feld, gibt es keinen Ersatzwert.
extends GdUnitTestSuite

const GUELTIG: String = """{
"grund_texte": {"nicht_gesichert": "N", "speicher_voll": "V", "speichern_nicht_moeglich": "M", "ohne_speicher": "O",
"datei_beschaedigt": "DB", "bitte_aktualisieren": "BA", "schon_geladen": "SG"},
"sperren": {"sichern_haengt": {"titel": "T", "text": "X"}, "woanders_geoeffnet": {"titel": "WT", "text": "WX"}},
"eintraege_fehlen": {"titel": "ET", "text": "EX", "knopf": "EK"},
"vergleich": {"diese_welt": "D", "import": "I", "aelter": "ae", "unbekannt": "un", "zuerst_exportieren": "ZE",
"streifen_frage": "F", "streifen_folge": "FO", "streifen_unumkehrbar": "U", "abbrechen": "AB", "ersetzen": "ER",
"einheit_tag": "Tag", "einheit_tage": "Tage", "einheit_stunden": "h",
"import_titel": "IT", "import_hinweis": "IH", "import_datei": "ID", "import_text": "IX", "trenner": " · ", "pfeil": " ›"},
"sperre_aktionen": {"exportieren": "E", "neu_laden": "L"},
"sheet": {"titel": "ST", "text": "SX", "knopf": "K"},
"eintraege": {"exportieren": "E1", "importieren": "I1", "neue_welt": "N1", "import_link": "L1"},
"schrift": "#ECE4D4", "grund": "#184C58", "kante": "#648084", "scrim": "#0C3440D9", "hintergrund": "#0C3440",
"titel_groesse": 28, "text_groesse": 15, "knopf_hoehe": 48, "rand": 16, "radius": 16, "gesperrt_deckkraft": 0.4}"""


func _mit(feld: String, wert: Variant) -> String:
	var d: Dictionary = JSON.parse_string(GUELTIG)
	d[feld] = wert
	return JSON.stringify(d)


func test_gueltige_datei_wird_gelesen() -> void:
	var w: SpielstandMeldungenWerte = SpielstandMeldungenWerte.aus_text(GUELTIG)

	assert_object(w).is_not_null()
	assert_str(w.grund_text(&"ohne_speicher")).is_equal("O")
	assert_str(w.sperre_titel(&"sichern_haengt")).is_equal("T")
	assert_str(w.sperre_text(&"sichern_haengt")).is_equal("X")
	assert_str(w.aktion_text(&"neu_laden")).is_equal("L")
	assert_str(w.eintrag_text(&"import_link")).is_equal("L1")
	assert_str(w.sheet_titel).is_equal("ST")
	assert_str(w.sheet_knopf).is_equal("K")
	assert_int(w.titel_groesse).is_equal(28)
	assert_float(w.gesperrt_deckkraft).is_equal(0.4)


func test_unbekannte_kennung_liefert_leeren_text() -> void:
	var w: SpielstandMeldungenWerte = SpielstandMeldungenWerte.aus_text(GUELTIG)

	assert_str(w.grund_text(&"gibt_es_nicht")).is_equal("")
	assert_str(w.sperre_titel(&"gibt_es_nicht")).is_equal("")


func test_ungueltiges_json_ergibt_null() -> void:
	assert_object(SpielstandMeldungenWerte.aus_text("")).is_null()
	assert_object(SpielstandMeldungenWerte.aus_text("[1]")).is_null()


func test_fehlender_grundtext_ergibt_null() -> void:
	var d: Dictionary = JSON.parse_string(GUELTIG)
	(d["grund_texte"] as Dictionary).erase("speicher_voll")

	assert_object(SpielstandMeldungenWerte.aus_text(JSON.stringify(d))).is_null()


func test_leerer_text_ergibt_null() -> void:
	var d: Dictionary = JSON.parse_string(GUELTIG)
	(d["sheet"] as Dictionary)["titel"] = ""

	assert_object(SpielstandMeldungenWerte.aus_text(JSON.stringify(d))).is_null()


func test_fehlende_sperre_oder_aktion_ergibt_null() -> void:
	assert_object(SpielstandMeldungenWerte.aus_text(_mit("sperren", {}))).is_null()
	assert_object(SpielstandMeldungenWerte.aus_text(_mit("sperre_aktionen", {"exportieren": "E"}))).is_null()


func test_fehlender_eintrag_ergibt_null() -> void:
	assert_object(SpielstandMeldungenWerte.aus_text(_mit("eintraege", {"exportieren": "E"}))).is_null()


func test_ungueltige_farbe_ergibt_null() -> void:
	assert_object(SpielstandMeldungenWerte.aus_text(_mit("scrim", "kein_hex"))).is_null()


func test_ungueltiges_mass_ergibt_null() -> void:
	assert_object(SpielstandMeldungenWerte.aus_text(_mit("titel_groesse", 0))).is_null()
	assert_object(SpielstandMeldungenWerte.aus_text(_mit("knopf_hoehe", "x"))).is_null()
	assert_object(SpielstandMeldungenWerte.aus_text(_mit("gesperrt_deckkraft", 1.5))).is_null()
	assert_object(SpielstandMeldungenWerte.aus_text(_mit("rand", 2.5))).is_null()


func test_import_grundtexte_sperre_und_sheet_eintraege_fehlen_werden_gelesen() -> void:
	var w: SpielstandMeldungenWerte = SpielstandMeldungenWerte.aus_text(GUELTIG)

	assert_str(w.grund_text(&"datei_beschaedigt")).is_equal("DB")
	assert_str(w.grund_text(&"bitte_aktualisieren")).is_equal("BA")
	assert_str(w.grund_text(&"schon_geladen")).is_equal("SG")
	assert_str(w.sperre_titel(&"woanders_geoeffnet")).is_equal("WT")
	assert_str(w.sperre_text(&"woanders_geoeffnet")).is_equal("WX")
	assert_str(w.eintraege_fehlen_titel).is_equal("ET")
	assert_str(w.eintraege_fehlen_text).is_equal("EX")
	assert_str(w.eintraege_fehlen_knopf).is_equal("EK")
	assert_str(w.vergleich_text(&"zuerst_exportieren")).is_equal("ZE")
	assert_str(w.vergleich_text(&"unbekannt")).is_equal("un")
	assert_str(w.vergleich_text(&"import_hinweis")).is_equal("IH")


func test_fehlende_vergleichs_oder_eintraege_fehlen_texte_ergeben_null() -> void:
	var d: Dictionary = JSON.parse_string(GUELTIG)
	(d["vergleich"] as Dictionary).erase("aelter")
	assert_object(SpielstandMeldungenWerte.aus_text(JSON.stringify(d))).is_null()
	assert_object(SpielstandMeldungenWerte.aus_text(_mit("eintraege_fehlen", {"titel": "x"}))).is_null()
	var d2: Dictionary = JSON.parse_string(GUELTIG)
	(d2["sperren"] as Dictionary).erase("woanders_geoeffnet")
	assert_object(SpielstandMeldungenWerte.aus_text(JSON.stringify(d2))).is_null()


func test_spielzeit_text_zeigt_tage_und_stunden() -> void:
	var w: SpielstandMeldungenWerte = SpielstandMeldungenWerte.aus_text(GUELTIG)

	assert_str(w.spielzeit_text(3 * 86400 + 4 * 3600 + 59)).is_equal("3 Tage 4 h")
	assert_str(w.spielzeit_text(86400 + 2 * 3600)).is_equal("1 Tag 2 h")
	assert_str(w.spielzeit_text(0)).is_equal("0 Tage 0 h")
	assert_str(w.spielzeit_text(-5)).is_equal("0 Tage 0 h")
