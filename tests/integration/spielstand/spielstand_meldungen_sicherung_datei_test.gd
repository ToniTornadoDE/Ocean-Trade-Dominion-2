## Prüft die Werte-Dateien und die Route der Szene für die Meldungen zur Sicherung (Spielstand-Story 038). Liest
## Dateien, darum Integrationstest.
extends GdUnitTestSuite

const SZENE_PFAD: String = "res://tests/web/spielstand_meldungen_sicherung_test.tscn"
const WebEinstieg: GDScript = preload("res://tests/web/testgeruest_web.gd")


func test_die_banddatei_hat_die_texte_der_drei_neuen_baender() -> void:
	var w: HinweisbandWerte = HinweisbandWerte.aus_text(
			FileAccess.get_file_as_string("res://assets/data/darstellung/hinweisband.json"))

	assert_object(w).is_not_null()
	assert_str(w.text_fuer(&"nicht_gesichert")).is_equal("Nicht gesichert")
	assert_str(w.text_fuer(&"speicher_voll")).is_equal("Speicher voll · Exportieren")
	assert_str(w.text_fuer(&"speichern_nicht_moeglich")).is_equal("Speichern nicht möglich")


func test_die_meldungsdatei_ist_gueltig() -> void:
	var w: SpielstandMeldungenWerte = SpielstandMeldungenWerte.aus_text(
			FileAccess.get_file_as_string("res://assets/data/darstellung/spielstand_meldungen.json"))

	assert_object(w).is_not_null()
	assert_str(w.grund_text(&"ohne_speicher")).is_equal("In diesem Fenster wird nichts gesichert.")
	assert_float(w.gesperrt_deckkraft).is_equal(0.4)


func test_die_szene_ist_ueber_den_startparameter_erreichbar() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=spielstand_meldungen_sicherung&meldung=speicher_voll")) \
			.is_equal(SZENE_PFAD)
	assert_bool(ResourceLoader.exists(SZENE_PFAD)).is_true()


func test_der_testbau_nimmt_die_meldungsdatei_mit() -> void:
	var preset: String = FileAccess.get_file_as_string("res://export_presets.cfg")

	assert_bool(preset.contains("assets/data/darstellung/spielstand_meldungen.json")).is_true()


func test_die_szene_der_import_meldungen_ist_ueber_den_startparameter_erreichbar() -> void:
	var pfad: String = "res://tests/web/spielstand_meldungen_import_test.tscn"

	assert_str(WebEinstieg.waehle_szene("?szene=spielstand_meldungen_import&meldung=vergleich")).is_equal(pfad)
	assert_bool(ResourceLoader.exists(pfad)).is_true()


func test_die_texte_der_import_meldungen_sind_festgeschrieben() -> void:
	var w: SpielstandMeldungenWerte = SpielstandMeldungenWerte.aus_text(
			FileAccess.get_file_as_string("res://assets/data/darstellung/spielstand_meldungen.json"))

	assert_str(w.grund_text(&"datei_beschaedigt")).is_equal("Datei beschädigt.")
	assert_str(w.grund_text(&"bitte_aktualisieren")).is_equal("Bitte aktualisieren.")
	assert_str(w.grund_text(&"schon_geladen")).is_equal("Schon geladen. Dieser Stand ist schon da.")
	assert_str(w.sperre_titel(&"woanders_geoeffnet")).is_equal("Woanders geöffnet")
	assert_str(w.eintraege_fehlen_titel).is_equal("Einträge fehlen")
	assert_str(w.vergleich_text(&"zuerst_exportieren")).is_equal("Diese Welt zuerst exportieren")
	assert_str(w.vergleich_text(&"streifen_unumkehrbar")).is_equal("Nicht rückgängig zu machen.")
