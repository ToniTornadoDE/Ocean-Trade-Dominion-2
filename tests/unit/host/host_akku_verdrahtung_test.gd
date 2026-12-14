## Verdrahtung aus Host-Story 014 (AC-B1 bis AC-B3): Akku an Drosselung, Klasse-B-Werte der Pause,
## Ereignisplan `fracht` vor `Kern.starten`. Der Kern ist ein Double mit Aufrufprotokoll.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"


## Kern, der `ereignisplan_anmelden` und den Stand `gestartet` festhält.
class PlanKern extends Kern:
	var plaene: Array[StringName] = []
	var beim_anmelden_gestartet: Array[bool] = []

	func ereignisplan_anmelden(schluessel: StringName) -> void:
		plaene.append(schluessel)
		beim_anmelden_gestartet.append(_gestartet)
		super.ereignisplan_anmelden(schluessel)


func _werte() -> HostScheiben.Werte:
	var b: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _kern_fabrik(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
	return PlanKern.new(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)


func _eingaben() -> Host.Eingaben:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = _werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return 1_700_000_000.0
	e.tag_quelle = func(_n: StringName) -> bool: return false
	e.kern_fabrik = _kern_fabrik
	e.host_werte_roh = FileAccess.get_file_as_string(HostWerte.PFAD)
	return e


func _starten() -> Host.Ergebnis:
	var erg: Host.Ergebnis = (auto_free(Host.new()) as Host).starten(_eingaben())
	assert_str(String(erg.fehler)).is_empty()
	return erg


func test_acb1_akku_unter_grenze_ohne_laden_drosselt_ueber_den_host() -> void:
	var erg: Host.Ergebnis = _starten()
	assert_object(erg.akku).is_not_null()
	erg.akku.einspeisen(0.199, false)
	assert_bool(erg.drosselung.gedrosselt()).is_true()
	erg.akku.einspeisen(0.2, false)
	assert_bool(erg.drosselung.gedrosselt()).is_false()
	erg.akku.einspeisen(0.1, true)
	assert_bool(erg.drosselung.gedrosselt()).is_false()


func test_acb1_fehlende_battery_api_hebt_den_akku_weg_auf() -> void:
	var erg: Host.Ergebnis = _starten()
	erg.akku.einspeisen(0.05, false)
	assert_bool(erg.drosselung.gedrosselt()).is_true()
	erg.akku.nicht_vorhanden()
	assert_bool(erg.drosselung.gedrosselt()).is_false()


func test_acb1_ohne_drosselung_kein_akku() -> void:
	var e: Host.Eingaben = _eingaben()
	e.host_werte_roh = ""
	var erg: Host.Ergebnis = (auto_free(Host.new()) as Host).starten(e)
	assert_object(erg.drosselung).is_null()
	assert_object(erg.akku).is_null()


func test_acb2_datei_traegt_pause_und_akku_grenze() -> void:
	var w: HostWerte = HostWerte.laden()
	assert_object(w).is_not_null()
	assert_int(w.drossel.pause_s).is_equal(120)
	assert_int(w.drossel.akku_min_pm).is_equal(200)


func test_acb2_ungueltige_neue_werte_lehnt_hostwerte_ab() -> void:
	var b: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(HostWerte.PFAD)) as Dictionary)["klasse_b"]
	for fall: Array in [["drossel_pause_s", "0"], ["akku_min_pm", "1001"], ["akku_min_pm", "x"]]:
		var kopie: Dictionary = b.duplicate()
		kopie[fall[0]] = fall[1]
		assert_object(HostWerte.aus_text(JSON.stringify({"klasse_b": kopie}))).is_null()


func test_acb3_host_meldet_den_ereignisplan_fracht_vor_dem_start() -> void:
	var erg: Host.Ergebnis = _starten()
	var kern: PlanKern = erg.kern as PlanKern
	assert_array(kern.plaene).is_equal([&"fracht"])
	assert_array(kern.beim_anmelden_gestartet).is_equal([false])
	assert_str(kern.startfehler()).is_empty()
