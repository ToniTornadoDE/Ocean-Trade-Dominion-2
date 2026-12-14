## Prüft Lücken-Erkennung und den Zähler sichtbarer Zeit (Host-Story 014; ADR-0003 §6, Nachtrag V7).
## Die Uhr ist eine künstliche Taktfolge in ms; Kern und Spielstand sind Doubles mit Protokoll.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const LUECKE_MS: int = 1000


## Kern-Double: protokolliert Sichtbarkeit, Zeitstand und Bild in der Reihenfolge der Aufrufe.
class FristKern extends FakeHostKern:
	var protokoll: Array[String] = []

	func sichtbarkeit_setzen(sichtbar: bool) -> void:
		protokoll.append("sichtbar:%s" % sichtbar)

	func sichtbare_zeit_setzen(ms: int) -> void:
		protokoll.append("kern_zeit:%d" % ms)

	func bild() -> void:
		protokoll.append("bild")


## Spielstand-Double: schreibt in das Protokoll des Kerns.
class FristSpielstand extends Spielstand:
	var ziel: Array[String] = []

	func sichtbare_zeit_setzen(ms: int) -> void:
		ziel.append("spiel_zeit:%d" % ms)


var _kern: FristKern
var _spiel: FristSpielstand
var _host: Host
var _jetzt_ms: int = 0


func _uhr() -> int:
	return _jetzt_ms


func _scheiben() -> HostScheiben:
	var b: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.new(HostScheiben.Werte.aus_dictionary(d), func() -> int: return 0)


func before_test() -> void:
	_jetzt_ms = 5000
	_kern = FristKern.new()
	_kern.scheiben = _scheiben()
	_spiel = FristSpielstand.new()
	_spiel.ziel = _kern.protokoll
	_host = auto_free(Host.new())
	_host.verdrahten(_kern, _kern.scheiben)
	_host.fristen_setzen(HostSichtbareZeit.new(LUECKE_MS, _uhr), _spiel)


## Eine Iteration nach [param schritt_ms] Abstand zur vorigen.
func _iteration(schritt_ms: int) -> void:
	_jetzt_ms += schritt_ms
	_host._process(0.016)


func test_luecke_von_1000_ms_ist_keine_luecke() -> void:
	# AC-1 Grenzwert
	_iteration(0)
	_iteration(LUECKE_MS)
	assert_array(_kern.protokoll.filter(func(z: String) -> bool: return z.begins_with("sichtbar:"))).is_empty()


func test_luecke_von_1001_ms_meldet_versteckt_dann_sichtbar() -> void:
	# AC-1 Grenzwert
	_iteration(0)
	_iteration(LUECKE_MS + 1)
	var sicht: Array = _kern.protokoll.filter(func(z: String) -> bool: return z.begins_with("sichtbar:"))
	assert_array(sicht).is_equal(["sichtbar:false", "sichtbar:true"])
	assert_bool(_host.ist_sichtbar()).is_true()


func test_luecke_zaehlt_nicht_zur_sichtbaren_zeit() -> void:
	# AC-2
	_iteration(0)
	_iteration(16)
	_iteration(LUECKE_MS + 1)
	_iteration(16)
	# Die Iteration nach der Lücke setzt nur die neue Messmarke (höchstens eine Iteration grob).
	assert_int(_host.sichtbare_zeit_ms()).is_equal(16)
	_iteration(16)
	assert_int(_host.sichtbare_zeit_ms()).is_equal(32)


func test_versteckt_zaehlt_nicht_zur_sichtbaren_zeit() -> void:
	# AC-2
	_iteration(0)
	_iteration(16)
	_host.sichtbarkeit_gewechselt(false)
	_iteration(16)
	_iteration(500)
	assert_int(_host.sichtbare_zeit_ms()).is_equal(16)
	_host.sichtbarkeit_gewechselt(true)
	_iteration(16)
	_iteration(16)
	assert_int(_host.sichtbare_zeit_ms()).is_equal(32)


func test_gemeldetes_versteckt_loest_keine_zweite_luecken_meldung_aus() -> void:
	# AC-3
	_iteration(0)
	_host.sichtbarkeit_gewechselt(false)
	_kern.protokoll.clear()
	_iteration(LUECKE_MS * 5)
	var sicht: Array = _kern.protokoll.filter(func(z: String) -> bool: return z.begins_with("sichtbar:"))
	assert_array(sicht).is_empty()
	assert_bool(_host.ist_sichtbar()).is_false()


func test_rueckkehr_aus_versteckt_gilt_nicht_als_luecke() -> void:
	# AC-3: die erste Iteration nach der Rückkehr misst gegen eine Iteration im Versteckt.
	_iteration(0)
	_host.sichtbarkeit_gewechselt(false)
	_iteration(16)
	_jetzt_ms += 60000
	_host.sichtbarkeit_gewechselt(true)
	_kern.protokoll.clear()
	_iteration(16)
	var sicht: Array = _kern.protokoll.filter(func(z: String) -> bool: return z.begins_with("sichtbar:"))
	assert_array(sicht).is_empty()


func test_stand_geht_je_iteration_vor_der_scheibe_zuerst_an_spielstand_dann_an_kern() -> void:
	# Implementation Notes
	_iteration(0)
	_kern.protokoll.clear()
	_iteration(16)
	assert_array(_kern.protokoll).is_equal(["spiel_zeit:16", "kern_zeit:16", "bild"])


func test_zaehler_beginnt_bei_null_und_ist_ganzzahl() -> void:
	assert_int(_host.sichtbare_zeit_ms()).is_equal(0)
	_iteration(0)
	assert_int(_host.sichtbare_zeit_ms()).is_equal(0)


func test_ohne_zaehler_meldet_der_host_keine_zeit() -> void:
	var leer: Host = auto_free(Host.new())
	leer.verdrahten(_kern, _kern.scheiben)
	_kern.protokoll.clear()
	leer._process(0.016)
	assert_array(_kern.protokoll).is_equal(["bild"])


func test_luecke_und_fristwert_kommen_aus_der_klasse_b_datei() -> void:
	# AC-4: `sichtbar_luecke_ms` steht in host_werte.json; die Fristwerte vergleichen Kern und Spielstand selbst.
	var w: HostWerte = HostWerte.laden()
	assert_int(w.sichtbar_luecke_ms).is_equal(LUECKE_MS)
	var b: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(HostWerte.PFAD)) as Dictionary)["klasse_b"]
	b["sichtbar_luecke_ms"] = "499"
	assert_object(HostWerte.aus_text(JSON.stringify({"klasse_b": b}))).is_null()
	b["sichtbar_luecke_ms"] = "5001"
	assert_object(HostWerte.aus_text(JSON.stringify({"klasse_b": b}))).is_null()


func test_starten_baut_den_zaehler_aus_den_host_werten_und_der_uhr_quelle() -> void:
	# AC-4
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = _scheiben_werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return 1_700_000_000.0
	e.tag_quelle = func(_n: StringName) -> bool: return false
	e.host_werte_roh = FileAccess.get_file_as_string(HostWerte.PFAD)
	e.sichtbar_uhr_ms = _uhr
	var erg: Host.Ergebnis = (auto_free(Host.new()) as Host).starten(e)
	assert_str(String(erg.fehler)).is_empty()
	assert_object(erg.sichtbare_zeit).is_not_null()
	assert_int(erg.sichtbare_zeit.luecke_ms()).is_equal(LUECKE_MS)


func _scheiben_werte() -> HostScheiben.Werte:
	var b: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)
