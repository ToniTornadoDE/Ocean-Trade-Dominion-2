## Prüft headless die Befundfunktionen und die Verdrahtung des Web-Testbaus des Spielstands
## (Spielstand-Story 029, AC-38 Teil ohne Kern). Der Lauf gegen IndexedDB läuft im Browser
## (tests/web/spielstand_web_test.gd, Beleg production/qa/evidence/spielstand-web-testbau.md).
extends GdUnitTestSuite

const WebTest := preload("res://tests/web/spielstand_web_test.gd")
const WebEinstieg := preload("res://tests/web/testgeruest_web.gd")
const SZENE_PFAD: String = "res://tests/web/spielstand_web_test.tscn"
const SKRIPT_PFAD: String = "res://tests/web/spielstand_web_test.gd"
const EINE_TRANSAKTION: Array = [{"stores": ["plaetze"], "mode": "readwrite"}]


func test_szene_ist_ueber_den_startparameter_erreichbar() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=spielstand")).is_equal(SZENE_PFAD)
	assert_bool(ResourceLoader.exists(SZENE_PFAD)).is_true()


func test_jede_pruefung_hat_einen_melde_aufruf() -> void:
	var text: String = FileAccess.get_file_as_string(SKRIPT_PFAD)
	for name: String in WebTest.PRUEFUNGEN:
		assert_bool(text.contains("_melde(\"%s\"" % name)).override_failure_message(name).is_true()


func test_ac16_bestaetigt_besteht_bei_oncomplete_und_einer_transaktion() -> void:
	assert_str(WebTest.befund_bestaetigt("ok", 0, true, [0], false, false, EINE_TRANSAKTION)).is_empty()


func test_ac16_bestaetigt_scheitert_bei_vorzeitiger_bestaetigung_und_falschem_protokoll() -> void:
	assert_str(WebTest.befund_bestaetigt("ok", 1, true, [0], false, false, EINE_TRANSAKTION)).is_not_empty()
	assert_str(WebTest.befund_bestaetigt("ok", 0, true, [0], true, false, EINE_TRANSAKTION)).is_not_empty()
	assert_str(WebTest.befund_bestaetigt("gescheitert", 0, true, [0], false, false, EINE_TRANSAKTION)).is_not_empty()
	var zwei: Array = EINE_TRANSAKTION + EINE_TRANSAKTION
	assert_str(WebTest.befund_bestaetigt("ok", 0, true, [0], false, false, zwei)).is_not_empty()
	var zwei_stores: Array = [{"stores": ["plaetze", "journal"], "mode": "readwrite"}]
	assert_str(WebTest.befund_bestaetigt("ok", 0, true, [0], false, false, zwei_stores)).is_not_empty()


func test_ac16_gestoert_besteht_nur_bei_gescheitert_ohne_bestaetigung() -> void:
	assert_str(WebTest.befund_gestoert("gescheitert", 0, true, EINE_TRANSAKTION)).is_empty()
	assert_str(WebTest.befund_gestoert("ok", 0, true, EINE_TRANSAKTION)).is_not_empty()
	assert_str(WebTest.befund_gestoert("gescheitert", 1, true, EINE_TRANSAKTION)).is_not_empty()
	assert_str(WebTest.befund_gestoert("gescheitert", 0, false, EINE_TRANSAKTION)).is_not_empty()


func test_block_st_gleicht_platz_st_bin_byteweise() -> void:
	var gebaut: PlatzFormat.Ergebnis = StFixture.bauen()
	var golden: PackedByteArray = FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD)
	assert_str(WebTest.befund_block(gebaut.ok, gebaut.bytes, golden, golden)).is_empty()


func test_block_befund_meldet_ein_geaendertes_byte_und_den_halben_block() -> void:
	var golden: PackedByteArray = FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD)
	var anders: PackedByteArray = golden.duplicate()
	anders[anders.size() - 1] = anders[anders.size() - 1] ^ 1
	assert_str(WebTest.befund_block(true, anders, golden, golden)).is_not_empty()
	assert_str(WebTest.befund_block(true, golden, golden, golden.slice(0, golden.size() / 2))).is_not_empty()
	assert_str(WebTest.befund_block(true, golden, PackedByteArray(), golden)).is_not_empty()


func test_int64_2_hoch_62_plus_1_kommt_bitgleich_zurueck() -> void:
	var soll: int = WebTest.ZAHL_2_62_PLUS_1
	var antwort: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(AdapterFormat.antwort_bauen(
			{"Z": AdapterFormat.int_zu_bytes(soll)}, []))
	assert_str(WebTest.befund_int64(antwort, soll)).is_empty()
	assert_str(WebTest.befund_int64(antwort, soll - 1)).is_not_empty()
	assert_str(WebTest.befund_int64(null, soll)).is_not_empty()


func test_datenbank_ist_nicht_userfs() -> void:
	assert_str(WebTest.DB_NAME).is_not_equal(WebTest.DB_USERFS)
	var stores: PackedStringArray = ["klein", "journal", "plaetze"]
	assert_str(WebTest.befund_datenbank(WebTest.DB_NAME, ["/userfs", WebTest.DB_NAME], stores)).is_empty()
	assert_str(WebTest.befund_datenbank(WebTest.DB_USERFS, ["/userfs"], stores)).is_not_empty()
	assert_str(WebTest.befund_datenbank(WebTest.DB_NAME, ["/userfs"], stores)).is_not_empty()
	assert_str(WebTest.befund_datenbank(WebTest.DB_NAME, [WebTest.DB_NAME], ["klein"])).is_not_empty()


func test_datenbankname_gleicht_dem_der_bruecke() -> void:
	var js: String = FileAccess.get_file_as_string("res://src/spielstand/adapter/idb_bruecke.js")
	assert_bool(js.contains("DB_NAME = \"%s\"" % WebTest.DB_NAME)).is_true()


func test_golden_kopie_im_testbau_gleicht_der_goldenen_datei() -> void:
	var kopie: PackedByteArray = FileAccess.get_file_as_bytes(WebTest.GOLDEN_KOPIE_PFAD)
	assert_int(kopie.size()).is_greater(0)
	assert_array(Array(kopie)).is_equal(Array(FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD)))
