## Story karte/023, Messbau Weg (c): Die Messszene der Karte liegt unter `src/host/messbau/`, der Messbau-Start wählt sie
## über `?szene=karte`, und ihre Auswertung meldet Beobachtungen (Bilder, langsame Intervalle, Median der Draw-Calls).
## Der Lauf im Messbau-Export ist kein Headless-Test.
extends GdUnitTestSuite

const START: GDScript = preload("res://src/host/messbau/messbau_start.gd")
const SZENE: GDScript = preload("res://src/host/messbau/messbau_karte_szene.gd")


func test_start_waehlt_die_karten_szene_nur_bei_parameter() -> void:
	assert_str(START.waehle_szene("?szene=karte&fall=ac62")).is_equal(START.KARTE_SZENE)
	assert_str(START.waehle_szene("?fall=ac62&szene=karte")).is_equal(START.KARTE_SZENE)
	assert_str(START.waehle_szene("?szene=klasse_b")).is_equal(START.KLASSE_B_SZENE)
	assert_str(START.waehle_szene("?szene=karten")).is_equal(START.HOST_SZENE)


func test_karten_szene_liegt_unter_src_host_messbau() -> void:
	assert_bool(START.KARTE_SZENE.begins_with("res://src/host/messbau/")).is_true()
	assert_bool(ResourceLoader.exists(START.KARTE_SZENE)).is_true()


func test_karten_szene_nutzt_nichts_aus_tests() -> void:
	var quelle: String = FileAccess.get_file_as_string("res://src/host/messbau/messbau_karte_szene.gd")
	assert_bool(quelle.contains("res://tests/")).is_false()
	assert_bool(quelle.contains("KarteFakes")).is_false()


func test_parameter_und_zahl_lesen_die_startsuche() -> void:
	assert_str(SZENE.parameter("?szene=karte&fall=ac62&dauer=10", "fall")).is_equal("ac62")
	assert_str(SZENE.parameter("?szene=karte", "fall")).is_equal("")
	assert_int(SZENE.zahl("?dauer=10", "dauer", 60)).is_equal(10)
	assert_int(SZENE.zahl("?dauer=x", "dauer", 60)).is_equal(60)
	assert_int(SZENE.zahl("?dauer=0", "dauer", 60)).is_equal(60)


func test_lauf_bericht_zaehlt_langsame_intervalle_ab_33_ms_und_den_median() -> void:
	var intervalle: Array[float] = [16.0, 33.0, 40.0, 16.7]
	var calls: Array[int] = [285, 284, 290, 285]
	var b: Dictionary = SZENE.lauf_bericht(intervalle, calls)
	assert_int(b["bilder"]).is_equal(4)
	assert_int(b["langsam"]).is_equal(2)
	assert_float(b["draw_calls_median"]).is_equal(285.0)
	assert_dict(b).not_contains_keys(["urteil"])
