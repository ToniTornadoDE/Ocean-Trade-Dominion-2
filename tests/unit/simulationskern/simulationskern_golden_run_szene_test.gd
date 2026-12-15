## Prueft die Browser-Verdrahtung der Golden-Run-Szene (Story simulationskern/043): Startparameter,
## Umgebungsname aus dem User-Agent, Protokollzeile. Der Lauf im Browser ist Beleg in production/qa/evidence/.
extends GdUnitTestSuite

const Szene := preload("res://tests/web/golden_run_szene.gd")
const WebEinstieg := preload("res://tests/web/testgeruest_web.gd")
const SZENE_PFAD: String = "res://tests/web/golden_run_szene.tscn"
const UA_SAFARI_IPHONE: String = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"
const UA_CHROME_IPHONE: String = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/130.0 Mobile/15E148 Safari/604.1"
const UA_CHROME: String = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36"


func test_szene_ist_ueber_den_startparameter_erreichbar() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=golden")).is_equal(SZENE_PFAD)
	assert_bool(ResourceLoader.exists(SZENE_PFAD)).is_true()


func test_umgebung_chrome_und_safari_nach_user_agent() -> void:
	assert_str(str(Szene.umgebung_aus_user_agent(UA_CHROME))).is_equal("chrome")
	assert_str(str(Szene.umgebung_aus_user_agent(UA_SAFARI_IPHONE))).is_equal("safari")


func test_iphone_browser_zaehlt_als_webkit() -> void:
	assert_str(str(Szene.umgebung_aus_user_agent(UA_CHROME_IPHONE))).is_equal("safari")


func test_protokollzeile_traegt_gueltige_id_und_ergebnis() -> void:
	var ergebnis: Dictionary = {"umgebung": "safari", "sonden": {}, "laeufe": []}
	var zeile: Dictionary = Szene.protokollzeile(ergebnis, 1765800000)
	assert_str(str(zeile["versuch"])).is_equal("golden-safari-1765800000")
	assert_bool(RegEx.create_from_string("^[A-Za-z0-9_-]{1,80}$").search(str(zeile["versuch"])) != null).is_true()
	assert_dict(zeile["ergebnis"]).is_equal(ergebnis)


func test_zusammenfassung_nennt_summe_und_e_je_seed() -> void:
	var ergebnis: Dictionary = GoldenRun.ergebnis(&"headless")
	var text: String = Szene.zusammenfassung(ergebnis)
	for lauf: Dictionary in ergebnis["laeufe"]:
		assert_bool(text.contains(str(lauf["pruefsumme"]))).is_true()
