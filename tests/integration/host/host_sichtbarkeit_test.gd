## Prüft Sichtbarkeit, Callbacks und Sicherungsanstoß über den Kern (Host-Story 013; ADR-0003 §6).
## Das Signal wird über [method HostSichtbarkeit.einspeisen] eingespeist; der Kern ist ein Double.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const HOST_DATEIEN: Array[String] = ["res://src/host/host.gd", "res://src/host/host_sichtbarkeit.gd"]


## Kern-Double: schreibt jeden Aufruf in ein Protokoll.
class SichtKern extends FakeHostKern:
	var protokoll: Array[String] = []

	func sichtbarkeit_setzen(sichtbar: bool) -> void:
		protokoll.append("sichtbar:%s" % sichtbar)

	func bild() -> void:
		protokoll.append("bild")


var _kern: SichtKern
var _host: Host
var _sicht: HostSichtbarkeit
var _zeilen: Array[String] = []


func _zeile(zeile: String) -> void:
	_zeilen.append(zeile)


func _scheiben() -> HostScheiben:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.new(HostScheiben.Werte.aus_dictionary(d), func() -> int: return 0)


func before_test() -> void:
	_zeilen = []
	_kern = SichtKern.new()
	_kern.scheiben = _scheiben()
	_host = auto_free(Host.new())
	_host.verdrahten(_kern, _kern.scheiben)
	_sicht = HostSichtbarkeit.new(_host.sichtbarkeit_gewechselt, _zeile)


func test_versteckt_ruft_sichtbarkeit_setzen_false_genau_einmal_ohne_iteration() -> void:
	# AC-1
	_sicht.einspeisen(false)
	assert_array(_kern.protokoll).is_equal(["sichtbar:false"])


func test_doppeltes_versteckt_signal_meldet_nur_den_wechsel() -> void:
	# Implementation Notes: visibilitychange und pagehide kurz hintereinander
	_sicht.einspeisen(false)
	_sicht.einspeisen(false)
	assert_array(_kern.protokoll).is_equal(["sichtbar:false"])


func test_scan_host_ruft_keine_speicherport_methode() -> void:
	# AC-2: kein Aufruf einer SpeicherPort-Methode in den Host-Dateien dieser Story und host.gd
	var verboten: Array[String] = ["platz_schreiben(", "journal_anhaengen(", "journal_kuerzen(",
			"klein_schreiben(", "welt_anlegen(", ".laden_starten(regeln"]
	for pfad: String in HOST_DATEIEN:
		var text: String = FileAccess.get_file_as_string(pfad)
		for muster: String in verboten:
			assert_bool(text.contains(muster)).override_failure_message("%s enthält %s" % [pfad, muster]).is_false()


func test_sichtbar_ruft_sichtbarkeit_setzen_true_und_ist_sichtbar_folgt() -> void:
	# AC-3
	assert_bool(_host.ist_sichtbar()).is_true()
	_sicht.einspeisen(false)
	assert_bool(_host.ist_sichtbar()).is_false()
	_sicht.einspeisen(true)
	assert_bool(_host.ist_sichtbar()).is_true()
	assert_array(_kern.protokoll).is_equal(["sichtbar:false", "sichtbar:true"])


func test_callbacks_haben_genau_einen_array_parameter() -> void:
	# AC-4
	var gefunden: int = 0
	for m: Dictionary in HostSichtbarkeit.new(_host.sichtbarkeit_gewechselt).get_method_list():
		if m["name"] in ["_bei_sichtbarkeit", "_bei_pagehide"]:
			gefunden += 1
			var args: Array = m["args"]
			assert_int(args.size()).is_equal(1)
			assert_int(args[0]["type"]).is_equal(TYPE_ARRAY)
	assert_int(gefunden).is_equal(2)


func test_callbacks_liegen_in_feldern() -> void:
	# AC-4
	var namen: Array[String] = []
	for p: Dictionary in _sicht.get_property_list():
		namen.append(p["name"])
	assert_bool(namen.has("_cb_sichtbarkeit") and namen.has("_cb_pagehide")).is_true()


func test_headless_meldet_nicht_angemeldet_in_einer_logzeile() -> void:
	# AC-5
	assert_bool(_sicht.anmelden(false)).is_false()
	assert_array(_zeilen).is_equal([HostSichtbarkeit.LOG_NICHT_ANGEMELDET])


func test_web_tag_ohne_bridge_meldet_nicht_angemeldet() -> void:
	# AC-5: Web-Tag auf dem Desktop, die Bridge liefert kein `document`.
	assert_bool(_sicht.anmelden(true)).is_equal(OS.has_feature("web"))
	assert_int(_zeilen.size()).is_equal(1)


func test_fehlende_anmeldung_ist_kein_startfehler() -> void:
	# V1: kein Ergebnis.fehler, keine Senke, E bleibt 0, Logzeile über die Callable
	var meldungen: Array[StringName] = []
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = _scheiben_werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return 1_700_000_000.0
	e.tag_quelle = func(_n: StringName) -> bool: return false
	e.fehler_senke = func(art: StringName) -> void: meldungen.append(art)
	e.sichtbarkeit_log = _zeile
	var erg: Host.Ergebnis = (auto_free(Host.new()) as Host).starten(e)
	assert_str(String(erg.fehler)).is_equal("")
	assert_array(meldungen).is_empty()
	assert_int(erg.kern.fehler_wert()).is_equal(0)
	assert_bool(erg.sichtbarkeit.ist_angemeldet()).is_false()
	assert_array(_zeilen).is_equal([HostSichtbarkeit.LOG_NICHT_ANGEMELDET])


func _scheiben_werte() -> HostScheiben.Werte:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)
