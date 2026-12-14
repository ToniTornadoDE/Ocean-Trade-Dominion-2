## Prüft die Host-Dienste für die Darstellung (Host-Story 011; ADR-0003 §4 und Key Interfaces).
## Der Host wird ohne Szenenbaum gebaut; Kern und Scheiben sind Fakes mit Zähluhr.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
## Budget eines Bildes mit Zeichnen in der Fixture: 16 667 - 6 000 - 2 000.
const BUDGET_ZEICHNEN_US: int = 8667
## Budget eines Bildes ohne Zeichnen: 16 667 - 1 000 - 2 000, gedeckelt auf budget_max_us.
const BUDGET_LEER_US: int = 10000
const BUDGET_MIN_US: int = 2000


## Kern, der nur das Budget der Scheibe je Bild festhält.
class FakeKern extends Kern:
	var scheiben: HostScheiben
	var budgets_us: Array[int] = []

	func _init() -> void:
		super._init(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null, KernEinstellungen.new())

	func bild() -> void:
		budgets_us.append(scheiben.budget_us())


var _kern: FakeKern
var _host: Host
var _uhr_us: int = 0


## Zähluhr: jedes Bild dauert genau den Soll-Takt der Fixture.
func _zaehl_uhr() -> int:
	_uhr_us += 16667
	return _uhr_us


func _scheiben() -> HostScheiben:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.new(HostScheiben.Werte.aus_dictionary(d), _zaehl_uhr)


func before_test() -> void:
	_uhr_us = 0
	_kern = FakeKern.new()
	_kern.scheiben = _scheiben()
	# Kein Szenenbaum: Host.new() genügt, _process wird von Hand gerufen.
	_host = auto_free(Host.new())
	_host.verdrahten(_kern, _kern.scheiben)


func test_bildkosten_senken_das_budget_des_naechsten_bildes_und_sind_danach_zurueck() -> void:
	# AC-1
	_host.bildkosten_anmelden(1000)
	_host.bildkosten_anmelden(500)
	_host._process(0.016)
	_host._process(0.016)
	assert_int(_kern.budgets_us[0]).is_equal(BUDGET_ZEICHNEN_US - 1500)
	assert_int(_kern.budgets_us[1]).is_equal(BUDGET_ZEICHNEN_US)


func test_bildkosten_sinken_nie_unter_budget_min() -> void:
	# AC-1
	_host.bildkosten_anmelden(1000000)
	_host._process(0.016)
	assert_int(_kern.budgets_us[0]).is_equal(BUDGET_MIN_US)


func test_negative_bildkosten_werden_abgelehnt_ohne_wirkung() -> void:
	# AC-1 (Annahme der Story): abgelehnt heißt ignoriert, das Budget steigt nie.
	_host.bildkosten_anmelden(-5000)
	_host._process(0.016)
	assert_int(_kern.budgets_us[0]).is_equal(BUDGET_ZEICHNEN_US)


func test_zeichnen_angekuendigt_gilt_fuer_ein_bild_ohne_anmeldung_gilt_leer() -> void:
	# AC-2: Bild N meldet true, Bild N+1 nutzt render_us; ohne Anmeldung gilt render_leer_us.
	_host.zeichnen_angekuendigt(false)
	_host._process(0.016)
	_host.zeichnen_angekuendigt(true)
	_host._process(0.016)
	assert_int(_kern.budgets_us[0]).is_equal(BUDGET_LEER_US)
	assert_int(_kern.budgets_us[1]).is_equal(BUDGET_ZEICHNEN_US)


func test_ohne_verdrahtung_gehen_meldungen_still_verloren() -> void:
	# AC-1, AC-2 (Randfall): kein Fehler vor verdrahten().
	var leer: Host = auto_free(Host.new())
	leer.bildkosten_anmelden(100)
	leer.zeichnen_angekuendigt(false)
	assert_bool(leer.ist_sichtbar()).is_true()


func test_ist_sichtbar_ist_vor_der_ersten_meldung_true() -> void:
	# AC-3
	assert_bool(_host.ist_sichtbar()).is_true()


func test_ist_sichtbar_folgt_der_meldung() -> void:
	# AC-3
	_host.sichtbarkeit_melden(false)
	assert_bool(_host.ist_sichtbar()).is_false()
	_host.sichtbarkeit_melden(true)
	assert_bool(_host.ist_sichtbar()).is_true()
