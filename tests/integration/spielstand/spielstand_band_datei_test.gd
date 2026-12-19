## Prüft die Werte-Datei des Hinweisbands und die Route der Band-Szene (Spielstand-Story 037). Liest Dateien, darum
## Integrationstest.
extends GdUnitTestSuite

const WERTE_PFAD: String = "res://assets/data/darstellung/hinweisband.json"
const SZENE_PFAD: String = "res://tests/web/spielstand_band_test.tscn"
const WebEinstieg: GDScript = preload("res://tests/web/testgeruest_web.gd")


func test_die_werte_datei_ergibt_gueltige_bandwerte() -> void:
	var w: HinweisbandWerte = HinweisbandWerte.aus_text(FileAccess.get_file_as_string(WERTE_PFAD))

	assert_object(w).is_not_null()
	assert_str(w.text_fuer(&"probe_im_browser")).is_equal("Probe im Browser")


func test_szene_ist_ueber_den_startparameter_erreichbar() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=spielstand_band")).is_equal(SZENE_PFAD)
	assert_bool(ResourceLoader.exists(SZENE_PFAD)).is_true()
