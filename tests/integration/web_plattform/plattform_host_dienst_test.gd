## Prüft den Host-Dienst `Host.plattform()` (web-plattform/001, AC-4) und den Architektur-Scan der Darstellung.
extends GdUnitTestSuite

const FestePlattformKlasse: GDScript = preload("res://tests/support/fakes/feste_plattform.gd")
const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const HOST_SZENE: String = "res://src/host/host.tscn"
const ANZEIGE: String = "res://src/anzeige"
const SCAN_VERSTOSS: String = "res://tests/fixtures/web_plattform/scan_verstoss"


func _werte() -> HostScheiben.Werte:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _eingaben() -> Host.Eingaben:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = _werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return 1_700_000_000.0
	e.tag_quelle = func(_n: StringName) -> bool: return false
	return e


func _host() -> Host:
	return auto_free(load(HOST_SZENE).instantiate())


func test_eingaben_plattform_ist_standardmaessig_null() -> void:
	assert_object(Host.Eingaben.new().plattform).is_null()


func test_host_liefert_den_injizierten_port() -> void:
	var port: PlattformPort = FestePlattformKlasse.new()
	var e: Host.Eingaben = _eingaben()
	e.plattform = port
	var host: Host = _host()
	host.starten(e)
	assert_bool(host.plattform() == port).is_true()


func test_ohne_injektion_setzt_der_host_eine_desktop_plattform_ein() -> void:
	var e: Host.Eingaben = _eingaben()
	var host: Host = _host()
	host.starten(e)
	assert_bool(host.plattform() is DesktopPlattform).is_true()
	assert_bool(e.plattform == host.plattform()).is_true()


func test_plattform_ist_waehrend_der_laufzeit_dieselbe_instanz() -> void:
	var host: Host = _host()
	host.starten(_eingaben())
	var erste: PlattformPort = host.plattform()
	assert_bool(host.plattform() == erste).is_true()


func test_dienst_vor_dem_start_ist_eine_desktop_plattform_und_bleibt_gleich() -> void:
	var host: Host = _host()
	var vor: PlattformPort = host.plattform()
	assert_bool(vor is DesktopPlattform).is_true()
	host.starten(_eingaben())
	assert_bool(host.plattform() == vor).is_true()


func test_anderer_port_nach_dienstaufruf_scheitert_und_die_instanz_bleibt() -> void:
	var host: Host = _host()
	var erste: PlattformPort = host.plattform()
	var e: Host.Ergebnis = host.starten(_eingaben_mit(FestePlattformKlasse.new()))
	assert_that(e.fehler).is_equal(Host.FEHLER_PLATTFORM)
	assert_bool(host.plattform() == erste).is_true()


func test_zweiter_start_mit_anderem_port_scheitert_gleicher_port_geht() -> void:
	var host: Host = _host()
	var port: PlattformPort = FestePlattformKlasse.new()
	assert_that(host.starten(_eingaben_mit(port)).fehler).is_not_equal(Host.FEHLER_PLATTFORM)
	assert_that(host.starten(_eingaben_mit(FestePlattformKlasse.new())).fehler).is_equal(Host.FEHLER_PLATTFORM)
	assert_bool(host.plattform() == port).is_true()


# Architektur-Scan: die Darstellung nennt JavaScriptBridge nie (ADR-0009 §2).
func test_scan_keine_datei_unter_anzeige_nennt_javascriptbridge() -> void:
	assert_int(_gd_dateien(ANZEIGE).size()).is_greater(0)
	assert_array(_scan(ANZEIGE)).is_empty()


# Gegenprobe: dieselbe Scan-Funktion findet den Verstoß in einem Fixture-Verzeichnis genau einmal.
func test_scan_gegenprobe_findet_genau_einen_verstoss_im_fixture() -> void:
	var treffer: Array[String] = _scan(SCAN_VERSTOSS)
	assert_int(treffer.size()).is_equal(1)
	assert_str(treffer[0]).ends_with("verstoss.gd.txt")


func _eingaben_mit(port: PlattformPort) -> Host.Eingaben:
	var e: Host.Eingaben = _eingaben()
	e.plattform = port
	return e


## Pfade aller Dateien unter [param wurzel], die `JavaScriptBridge` nennen (`.gd` und `.gd.txt`).
func _scan(wurzel: String) -> Array[String]:
	var treffer: Array[String] = []
	for pfad: String in _gd_dateien(wurzel):
		if FileAccess.get_file_as_string(pfad).contains("JavaScriptBridge"):
			treffer.append(pfad)
	return treffer


func _gd_dateien(pfad: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd") or datei.ends_with(".gd.txt"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_gd_dateien(pfad.path_join(ordner)))
	return ergebnis
