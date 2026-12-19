## Prüft host/027 (Befund B18, Entscheidung S20-A3): Die Messszenen liegen unter `src/host/messbau/`, der
## Messbau-Start wählt sie über `?szene=klasse_b`, und die Szene bewertet den Host-Start im Messbau. Der Lauf
## aus dem Web-Export (AC-3) ist kein Headless-Test.
extends GdUnitTestSuite

const START: GDScript = preload("res://src/host/messbau/messbau_start.gd")
const SZENE: GDScript = preload("res://src/host/messbau/messbau_klasse_b_szene.gd")
const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"


func _werte() -> HostScheiben.Werte:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SCHEIBEN))
	var d: Dictionary = {}
	for schluessel: String in roh["klasse_b"]:
		d[StringName(schluessel)] = Ganzzahl.lesen(roh["klasse_b"][schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _ergebnis(messbau: bool, klasse_b_roh: String = "<laden>") -> Host.Ergebnis:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = _werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return 1_700_000_000
	e.tag_quelle = func(name: StringName) -> bool: return messbau and name == &"messbau"
	e.fehler_senke = func(_art: StringName) -> void: pass
	e.kern_klasse_b_roh = HostKlasseB.laden() if klasse_b_roh == "<laden>" else klasse_b_roh
	var host: Host = auto_free(load(HOST_SZENE).instantiate())
	return host.starten(e)


func test_start_waehlt_klasse_b_szene_nur_bei_parameter() -> void:
	assert_str(START.waehle_szene("?szene=klasse_b")).is_equal(START.KLASSE_B_SZENE)
	assert_str(START.waehle_szene("?x=1&szene=klasse_b")).is_equal(START.KLASSE_B_SZENE)
	assert_str(START.waehle_szene("")).is_equal(START.HOST_SZENE)
	assert_str(START.waehle_szene("?szene=anderes")).is_equal(START.HOST_SZENE)


func test_messszenen_liegen_unter_src_host_messbau() -> void:
	assert_bool(START.KLASSE_B_SZENE.begins_with("res://src/host/messbau/")).is_true()
	assert_bool(ResourceLoader.exists(START.KLASSE_B_SZENE)).is_true()
	assert_bool(ResourceLoader.exists(START.START_SZENE)).is_true()


func test_messbau_hauptszene_ist_der_start_und_spieler_bleibt_host() -> void:
	var projekt: ConfigFile = ConfigFile.new()
	assert_int(projekt.load("res://project.godot")).is_equal(OK)
	assert_str(str(projekt.get_value("application", "run/main_scene.messbau", ""))).is_equal(START.START_SZENE)
	assert_str(str(projekt.get_value("application", "run/main_scene", ""))).is_equal(HOST_SZENE)


func test_bericht_im_messbau_ist_ok() -> void:
	var b: Dictionary = SZENE.bericht(_ergebnis(true), true, true, false)
	assert_bool(b["sonde"]).is_true()
	assert_bool(b["einreihen_messung"]).is_true()
	assert_bool(SZENE.ist_ok(b)).is_true()
	assert_str(SZENE.zeile(b)).starts_with("MESSBAU_KLASSE_B ")


func test_bericht_ohne_messbau_ist_nicht_ok() -> void:
	var b: Dictionary = SZENE.bericht(_ergebnis(false), false, true, false)
	assert_bool(b["sonde"]).is_false()
	assert_bool(SZENE.ist_ok(b)).is_false()


func test_bericht_mit_tests_im_export_ist_nicht_ok() -> void:
	var b: Dictionary = SZENE.bericht(_ergebnis(true), true, true, true)
	assert_bool(SZENE.ist_ok(b)).is_false()


func test_bericht_ohne_datei_ist_nicht_ok() -> void:
	var b: Dictionary = SZENE.bericht(_ergebnis(true), true, false, false)
	assert_bool(SZENE.ist_ok(b)).is_false()


func test_bericht_ohne_ergebnis_ist_nicht_ok() -> void:
	var b: Dictionary = SZENE.bericht(null, true, true, false)
	assert_bool(SZENE.ist_ok(b)).is_false()


# AC-1 im Bericht: Scheitert der Start an der Klasse-B-Datei, nennt die Berichtszeile den Grund.
func test_bericht_nennt_den_grund_eines_startfehlers() -> void:
	# Arrange
	var e: Host.Ergebnis = _ergebnis(true, "{kein json")
	# Act
	var b: Dictionary = SZENE.bericht(e, true, true, false)
	# Assert
	assert_str(b["startfehler"]).is_not_empty()
	assert_str(b["fehler_grund"]).is_equal(e.fehler_grund)
	assert_str(b["fehler_grund"]).is_not_empty()
	assert_bool(SZENE.ist_ok(b)).is_false()
	assert_str(SZENE.zeile(b)).contains("fehler_grund")
