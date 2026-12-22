## Prüft Host-Knoten und Hauptschleife (Host-Story 008; ADR-0003 §2 und §4).
## Der Fake-Kern zählt `bild()`-Aufrufe; die Uhr der Scheiben ist ein Zähler, kein Systemtakt.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const HOST_SZENE: String = "res://src/host/host.tscn"
const PROJEKT_PFAD: String = "res://project.godot"
## Soll-Takt der Fixture; Standardabstand der Zähluhr.
const SOLL_US: int = 16667
## Abstand über Soll-Takt plus Reserve (Überzug).
const LANGSAM_US: int = 25000


## Kern, der nur zählt und das Budget der Scheibe im Aufruf festhält.
class FakeKern extends Kern:
	var aufrufe: int = 0
	var reihenfolge: Array[String] = []
	var scheiben: HostScheiben
	var budget_im_aufruf_us: int = -1
	var zustand_jetzt: StringName = KernZustand.LIVE

	func _init() -> void:
		super._init(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null, KernEinstellungen.new())

	func zustand() -> StringName:
		return zustand_jetzt

	func bild() -> void:
		aufrufe += 1
		reihenfolge.append("host")
		if scheiben != null:
			budget_im_aufruf_us = scheiben.budget_us()


## Test-Darstellungsknoten mit Standardpriorität.
class TestDarstellung extends Node:
	var reihenfolge: Array[String]

	func _process(_delta: float) -> void:
		reihenfolge.append("darstellung")


var _uhr_us: int = 0
var _schritt_us: int = SOLL_US


func _zaehl_uhr() -> int:
	_uhr_us += _schritt_us
	return _uhr_us


func _scheiben() -> HostScheiben:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.new(HostScheiben.Werte.aus_dictionary(d), _zaehl_uhr)


func _host(kern: FakeKern, scheiben: HostScheiben) -> Host:
	var host: Host = auto_free(load(HOST_SZENE).instantiate())
	kern.scheiben = scheiben
	host.verdrahten(kern, scheiben)
	return host


func before_test() -> void:
	_uhr_us = 0
	_schritt_us = SOLL_US


func test_bild_genau_n_mal_bei_n_process_aufrufen() -> void:
	var kern: FakeKern = FakeKern.new()
	var host: Host = _host(kern, _scheiben())
	for i: int in 7:
		host._process(0.016)
	assert_int(kern.aufrufe).is_equal(7)


func test_ohne_verdrahtung_ruft_der_host_nichts() -> void:
	var host: Host = auto_free(load(HOST_SZENE).instantiate())
	host._process(0.016)
	assert_object(host).is_not_null()


func test_process_priority_unter_der_der_darstellung() -> void:
	var host: Host = auto_free(load(HOST_SZENE).instantiate())
	var darstellung: TestDarstellung = auto_free(TestDarstellung.new())
	assert_int(host.process_priority).is_less(darstellung.process_priority)
	assert_int(host.process_priority).is_equal(Host.HOST_PRIORITAET)


func test_szenenlauf_host_scheibe_vor_darstellung() -> void:
	var kern: FakeKern = FakeKern.new()
	var darstellung: TestDarstellung = TestDarstellung.new()
	darstellung.reihenfolge = kern.reihenfolge
	var host: Host = _host(kern, _scheiben())
	# TestDarstellung zuerst im Baum: nur die Priorität darf die Reihenfolge bestimmen.
	add_child(darstellung)
	add_child(host)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_int(kern.reihenfolge.size()).is_greater_equal(4)
	assert_str(kern.reihenfolge[0]).is_equal("host")
	assert_str(kern.reihenfolge[1]).is_equal("darstellung")
	for i: int in range(0, kern.reihenfolge.size() - 1, 2):
		assert_str(kern.reihenfolge[i]).is_equal("host")
		assert_str(kern.reihenfolge[i + 1]).is_equal("darstellung")
	darstellung.queue_free()


func test_abstand_je_iteration_an_scheiben() -> void:
	var scheiben: HostScheiben = _scheiben()
	var host: Host = _host(FakeKern.new(), scheiben)
	for i: int in 3:
		host._process(0.016)
	# Drei Iterationen: zwei Abstände, beide SOLL_US (die Uhr wird einmal je Iteration gelesen).
	assert_int(scheiben.frame_us()).is_equal(SOLL_US)
	assert_int(scheiben.ueberzug_stufen()).is_equal(0)


func test_sechzig_abstaende_stossen_die_auswertung_an() -> void:
	_schritt_us = LANGSAM_US
	var scheiben: HostScheiben = _scheiben()
	var host: Host = _host(FakeKern.new(), scheiben)
	# 60 Abstände brauchen 61 Iterationen; LANGSAM_US liegt über Soll-Takt plus Reserve.
	for i: int in HostScheiben.UEBERZUG_FENSTER:
		host._process(0.016)
	assert_int(scheiben.ueberzug_stufen()).is_equal(0)
	host._process(0.016)
	assert_int(scheiben.ueberzug_stufen()).is_equal(1)


func test_bildkosten_greifen_im_naechsten_bild_und_nur_dort() -> void:
	var kern: FakeKern = FakeKern.new()
	var scheiben: HostScheiben = _scheiben()
	var host: Host = _host(kern, scheiben)
	host._process(0.016)
	var ohne_us: int = kern.budget_im_aufruf_us
	host.bildkosten_anmelden(1500)
	host._process(0.016)
	assert_int(kern.budget_im_aufruf_us).is_less(ohne_us)
	host._process(0.016)
	assert_int(kern.budget_im_aufruf_us).is_equal(ohne_us)


func test_zeichnen_angekuendigt_gilt_nur_fuer_das_naechste_bild() -> void:
	var kern: FakeKern = FakeKern.new()
	var scheiben: HostScheiben = _scheiben()
	var host: Host = _host(kern, scheiben)
	host._process(0.016)
	var zeichnend_us: int = kern.budget_im_aufruf_us
	host.zeichnen_angekuendigt(false)
	host._process(0.016)
	assert_int(kern.budget_im_aufruf_us).is_greater(zeichnend_us)
	host._process(0.016)
	assert_int(kern.budget_im_aufruf_us).is_equal(zeichnend_us)


# Simulationskern AC-85: Der Host meldet den Zustand vor der Scheibe; das Budget gilt im selben Bild.
func test_nur_im_nachholen_erhaelt_der_kern_einen_teil_der_bildzeit() -> void:
	_schritt_us = 300000
	var kern: FakeKern = FakeKern.new()
	var host: Host = _host(kern, _scheiben())
	host._process(0.016)
	host._process(0.016)
	var live_us: int = kern.budget_im_aufruf_us
	assert_int(live_us).is_less_equal(10000)
	kern.zustand_jetzt = KernZustand.NACHHOLEN
	host._process(0.016)
	assert_int(kern.budget_im_aufruf_us).is_equal(100000)
	kern.zustand_jetzt = KernZustand.PAUSIERT
	host._process(0.016)
	assert_int(kern.budget_im_aufruf_us).is_equal(live_us)
	kern.zustand_jetzt = KernZustand.LIVE
	host._process(0.016)
	assert_int(kern.budget_im_aufruf_us).is_equal(live_us)


func test_low_processor_mode_ist_in_project_godot_gesetzt() -> void:
	var projekt: ConfigFile = ConfigFile.new()
	assert_int(projekt.load(PROJEKT_PFAD)).is_equal(OK)
	assert_bool(projekt.get_value("application", "run/low_processor_mode", false)).is_true()


func test_hauptszene_ist_der_host() -> void:
	var projekt: ConfigFile = ConfigFile.new()
	assert_int(projekt.load(PROJEKT_PFAD)).is_equal(OK)
	assert_str(str(projekt.get_value("application", "run/main_scene", ""))).is_equal(HOST_SZENE)
