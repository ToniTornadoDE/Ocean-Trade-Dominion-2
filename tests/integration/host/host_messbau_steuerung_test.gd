## Prüft Erzeugung und Weiterreichen der MessbauSteuerung im Host (Host-Story 018; ADR-0003 §1, ADR-0008 §6).
## `KarteSeams` gibt es noch nicht (Epic Karte); [FakeKarteSeams] hat dieselbe Schnittstelle und meldet
## jeden anderen Aufruf als Fehler.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const HOST_SZENE: String = "res://src/host/host.tscn"
const UHR_START_S: int = 1_700_000_000
const SEAM: String = "zeichnen_erzwingen"
## Einzige Dateien in `src/`, die den Seam nennen dürfen (ADR-0008 §6; `KarteSeams` kommt mit dem Epic Karte).
const SCAN_ERLAUBT: Array[String] = ["res://src/host/messbau_steuerung.gd", "res://src/anzeige/karte/karte_seams.gd"]


## Fake mit der Schnittstelle von `KarteSeams`; jeder Aufruf außer `zeichnen_erzwingen` ist ein Fehler.
class FakeKarteSeams extends RefCounted:
	var aufrufe: Array[bool] = []
	var fremde_aufrufe: Array[StringName] = []

	func zeichnen_erzwingen(an: bool) -> void:
		aufrufe.append(an)

	## Testbau-Seams der Karte und anderer Systeme: Die Steuerung darf keinen aufrufen.
	func seam_testbau_setzen(_wert: Variant) -> void:
		fremde_aufrufe.append(&"seam_testbau_setzen")

	func ereignisse_setzen(_k: Variant) -> void:
		fremde_aufrufe.append(&"ereignisse_setzen")

	func kasse_setzen(_besitzer: Variant, _betrag: Variant) -> void:
		fremde_aufrufe.append(&"kasse_setzen")

	func _get(property: StringName) -> Variant:
		fremde_aufrufe.append(property)
		return null


var _tags: Dictionary = {}


func before_test() -> void:
	_tags = {}


func _tag(name: StringName) -> bool:
	return _tags.get(name, false)


func _werte() -> HostScheiben.Werte:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _eingaben(seams: RefCounted) -> Host.Eingaben:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = _werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return UHR_START_S
	e.tag_quelle = _tag
	e.karte_seams = seams
	return e


func _host() -> Host:
	return auto_free(load(HOST_SZENE).instantiate())


func test_ac1_mit_tag_genau_eine_steuerung() -> void:
	_tags[&"messbau"] = true
	var e: Host.Ergebnis = _host().starten(_eingaben(FakeKarteSeams.new()))
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.messbau_steuerung).is_not_null()
	assert_bool(e.einstellungen.messbau).is_true()
	assert_bool(e.einstellungen.testbau).is_false()


func test_ac1_ohne_tag_keine_steuerung() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben(FakeKarteSeams.new()))
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.messbau_steuerung).is_null()


func test_ac1_zwei_starts_zwei_verschiedene_steuerungen_je_start_eine() -> void:
	_tags[&"messbau"] = true
	var e1: Host.Ergebnis = _host().starten(_eingaben(FakeKarteSeams.new()))
	var e2: Host.Ergebnis = _host().starten(_eingaben(FakeKarteSeams.new()))
	assert_bool(e1.messbau_steuerung != e2.messbau_steuerung).is_true()


func test_tag_ohne_seams_keine_steuerung() -> void:
	_tags[&"messbau"] = true
	var e: Host.Ergebnis = _host().starten(_eingaben(null))
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.messbau_steuerung).is_null()


func test_beide_tags_scheitern_ohne_steuerung() -> void:
	_tags = {&"messbau": true, &"testbau": true}
	var e: Host.Ergebnis = _host().starten(_eingaben(FakeKarteSeams.new()))
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_TAGS))
	assert_object(e.messbau_steuerung).is_null()


func test_ac2_zeichnen_erzwingen_wird_weitergereicht() -> void:
	var seams: FakeKarteSeams = FakeKarteSeams.new()
	var steuerung: MessbauSteuerung = MessbauSteuerung.new(seams)
	steuerung.zeichnen_erzwingen(true)
	steuerung.zeichnen_erzwingen(false)
	assert_array(seams.aufrufe).is_equal([true, false])


func test_ac2_ueber_den_host_erzeugte_steuerung_erreicht_die_seams() -> void:
	_tags[&"messbau"] = true
	var seams: FakeKarteSeams = FakeKarteSeams.new()
	var e: Host.Ergebnis = _host().starten(_eingaben(seams))
	e.messbau_steuerung.zeichnen_erzwingen(true)
	assert_array(seams.aufrufe).is_equal([true])


func test_ac3_scan_kein_aufruf_ausserhalb_der_erlaubten_dateien() -> void:
	var treffer: Array[String] = []
	for datei: String in _gd_dateien("res://src"):
		if SCAN_ERLAUBT.has(datei):
			continue
		if FileAccess.get_file_as_string(datei).contains(SEAM):
			treffer.append(datei)
	assert_array(treffer).is_empty()


func test_ac3_scan_findet_die_erlaubte_datei() -> void:
	## Schutz gegen einen leeren Scan: die Ausnahme-Datei nennt den Seam tatsächlich.
	var gefunden: bool = FileAccess.get_file_as_string("res://src/host/messbau_steuerung.gd").contains(SEAM)
	assert_bool(gefunden).is_true()
	assert_int(_gd_dateien("res://src").size()).is_greater(50)


func test_ac4_steuerung_ruft_keine_testbau_seams() -> void:
	var seams: FakeKarteSeams = FakeKarteSeams.new()
	var steuerung: MessbauSteuerung = MessbauSteuerung.new(seams)
	steuerung.zeichnen_erzwingen(true)
	assert_array(seams.fremde_aufrufe).is_empty()
	assert_array(seams.aufrufe).has_size(1)
	## Der Quelltext der Steuerung nennt nur den einen Seam-Aufruf.
	var quelle: String = FileAccess.get_file_as_string("res://src/host/messbau_steuerung.gd")
	assert_int(quelle.count("_karte_seams.")).is_equal(1)


func _gd_dateien(pfad: String) -> Array[String]:
	var liste: Array[String] = []
	for name: String in DirAccess.get_files_at(pfad):
		if name.ends_with(".gd"):
			liste.append(pfad.path_join(name))
	for unter: String in DirAccess.get_directories_at(pfad):
		liste.append_array(_gd_dateien(pfad.path_join(unter)))
	return liste
