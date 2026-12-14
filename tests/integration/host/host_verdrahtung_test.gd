## Prüft die Verdrahtung von Kern, Ports und Einstellungen im Host (Host-Story 009; ADR-0003 §2).
## Der Fake-Kern erbt von [Kern] und schreibt die Parameter seines Konstruktors ins Aufruf-Protokoll.
## AC-B1 (Screenshot der Meldung) ist an das Einstieg-Epic übertragen; hier prüft der Test Befund
## und Wortlaut der Meldung als Daten.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const HOST_SZENE: String = "res://src/host/host.tscn"
const MELDUNG: String = "Spieldaten beschädigt. Dein Spielstand ist unberührt. Hilft neu laden nicht, behebt es ein Update."
const UHR_START_S: int = 1_700_000_000


## Kern, der die Parameter von `_init` in der Reihenfolge der Übergabe festhält.
class ProtokollKern extends Kern:
	var protokoll: Array = []

	func _init(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
			hausfarben: RefCounted, einstellungen: KernEinstellungen) -> void:
		protokoll = [uhr, scheiben, speicher, regeln, hausfarben, einstellungen]
		super._init(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)


var _tags: Dictionary = {}
var _kern_aufrufe: int = 0


func _tag(name: StringName) -> bool:
	return _tags.get(name, false)


func _kern_fabrik(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
	_kern_aufrufe += 1
	return ProtokollKern.new(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)


func _werte() -> HostScheiben.Werte:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _eingaben(regeldaten_roh: String = "") -> Host.Eingaben:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = regeldaten_roh if regeldaten_roh != "" else RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = _werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return UHR_START_S
	e.tag_quelle = _tag
	e.kern_fabrik = _kern_fabrik
	return e


func _host() -> Host:
	return auto_free(load(HOST_SZENE).instantiate())


func before_test() -> void:
	_tags = {}
	_kern_aufrufe = 0


func test_kern_erhaelt_die_sechs_parameter_in_der_reihenfolge() -> void:
	var e: Host.Eingaben = _eingaben()
	var ergebnis: Host.Ergebnis = _host().starten(e)
	assert_str(String(ergebnis.fehler)).is_empty()
	var kern: ProtokollKern = ergebnis.kern as ProtokollKern
	assert_int(kern.protokoll.size()).is_equal(6)
	assert_bool(kern.protokoll[0] == ergebnis.uhr).is_true()
	assert_bool(kern.protokoll[0] is HostUhr).is_true()
	assert_bool(kern.protokoll[1] == ergebnis.scheiben).is_true()
	assert_bool(kern.protokoll[1] is HostScheiben).is_true()
	assert_bool(kern.protokoll[2] == e.speicher).is_true()
	assert_bool(kern.protokoll[3] == ergebnis.befund.regeln).is_true()
	assert_bool(kern.protokoll[4] == ergebnis.darstellung.hausfarben()).is_true()
	assert_bool(kern.protokoll[5] == ergebnis.einstellungen).is_true()


func test_hausfarben_leser_nicht_die_darstellung() -> void:
	var kern: ProtokollKern = _host().starten(_eingaben()).kern as ProtokollKern
	assert_bool(kern.protokoll[4] is HausfarbenLeser).is_true()
	assert_bool(kern.protokoll[4] is Darstellung).is_false()


func test_kern_und_spielstand_halten_dieselbe_uhr() -> void:
	var ergebnis: Host.Ergebnis = _host().starten(_eingaben())
	var kern: ProtokollKern = ergebnis.kern as ProtokollKern
	assert_object(ergebnis.spielstand).is_not_null()
	assert_bool(kern.protokoll[0] == ergebnis.uhr).is_true()
	# Der Spielstand erhält die Uhr aus dem Ergebnis (Platzschreiber, Story 010): Sie liefert die Zeit der Quelle.
	var schreiber: PlatzSchreiber = ergebnis.spielstand.platz_schreiber_bauen(FakeAdapter.new(), ergebnis.uhr, 1000, 1, 0, 0)
	assert_object(schreiber).is_not_null()
	assert_int((kern.protokoll[0] as UhrPort).jetzt_s()).is_equal(UHR_START_S)


func test_testbau_ist_immer_false_und_messbau_ohne_tag_false() -> void:
	var einstellungen: KernEinstellungen = _host().starten(_eingaben()).einstellungen
	assert_bool(einstellungen.testbau).is_false()
	assert_bool(einstellungen.messbau).is_false()


func test_messbau_true_genau_mit_tag() -> void:
	_tags = {&"messbau": true}
	var einstellungen: KernEinstellungen = _host().starten(_eingaben()).einstellungen
	assert_bool(einstellungen.messbau).is_true()
	assert_bool(einstellungen.testbau).is_false()


func test_testbau_tag_allein_setzt_testbau_nicht() -> void:
	_tags = {&"testbau": true}
	var einstellungen: KernEinstellungen = _host().starten(_eingaben()).einstellungen
	assert_bool(einstellungen.testbau).is_false()
	assert_bool(einstellungen.messbau).is_false()


func test_beide_tags_zugleich_scheitern_der_start() -> void:
	_tags = {&"testbau": true, &"messbau": true}
	var ergebnis: Host.Ergebnis = _host().starten(_eingaben())
	assert_str(String(ergebnis.fehler)).is_equal(String(Host.FEHLER_TAGS))
	assert_object(ergebnis.kern).is_null()
	assert_int(_kern_aufrufe).is_equal(0)


func test_start_verdrahtet_die_hauptschleife() -> void:
	var host: Host = _host()
	var ergebnis: Host.Ergebnis = host.starten(_eingaben())
	host._process(0.016)
	assert_bool(ergebnis.scheiben.messen_us() > 0).is_true()
	assert_int(_kern_aufrufe).is_equal(1)


func test_verstoss_klasse_a_nennt_meldung_und_baut_keinen_kern() -> void:
	var speicher: FakeSpeicher = FakeSpeicher.new()
	var e: Host.Eingaben = _eingaben("kein json")
	e.speicher = speicher
	var host: Host = _host()
	var ergebnis: Host.Ergebnis = host.starten(e)
	assert_str(String(ergebnis.fehler)).is_equal(String(Host.FEHLER_DATEN))
	assert_str(ergebnis.meldung).is_equal(MELDUNG)
	assert_str(Host.MELDUNG_DATEN_BESCHAEDIGT).is_equal(MELDUNG)
	assert_str(host.startmeldung()).is_equal(MELDUNG)
	assert_object(ergebnis.verstoss).is_not_null()
	assert_str(String(ergebnis.verstoss.art)).is_equal(String(Verstoss.ART_FORMAT))
	assert_object(ergebnis.kern).is_null()
	assert_object(ergebnis.spielstand).is_null()
	assert_int(_kern_aufrufe).is_equal(0)


func test_verstoss_haelt_die_schleife_still() -> void:
	var host: Host = _host()
	host.starten(_eingaben("{}"))
	host._process(0.016)
	assert_int(_kern_aufrufe).is_equal(0)


func test_gueltige_daten_haben_keine_meldung() -> void:
	var host: Host = _host()
	var ergebnis: Host.Ergebnis = host.starten(_eingaben())
	assert_str(ergebnis.meldung).is_empty()
	assert_str(host.startmeldung()).is_empty()


func test_fehlende_scheibenwerte_scheitern_der_start() -> void:
	var e: Host.Eingaben = _eingaben()
	e.scheiben_werte = null
	var ergebnis: Host.Ergebnis = _host().starten(e)
	assert_str(String(ergebnis.fehler)).is_equal(String(Host.FEHLER_SCHEIBEN))
	assert_object(ergebnis.kern).is_null()
