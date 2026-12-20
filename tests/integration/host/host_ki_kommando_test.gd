## KI Story 006: Der Host bindet den Kommando-Port des Hauptverlaufs an die KI-Reederei (GDD ki-reederei Regel 3 bis 5). Der Start ist der echte Produktionsstart der Hauptszene. Nur Uhr,
## Scheibe und Speicher des Kerns sind Fakes (Haken `kern_fabrik`), damit der Test die Spielzeit selbst treibt und die
## Gründung ohne Datenbank sichert. Welt und Linie legt [EchterKernAufbau] auf dem Kern des Hosts an.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const SPIELER: int = 1
const VORLAUF_S: int = 86_400
const SCHRITT_S: int = 3_600
const ABLAGE_ID: int = 4711

var _max_fps_vorher: int = 0
var _uhr_us: int = 0
var _nachweis: Nachweis = null
var _fake_uhr: FakeUhr = null


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0
	_nachweis = Nachweis.new()
	_fake_uhr = FakeUhr.new(EchterKernAufbau.UHR_START_S)


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _start() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return EchterKernAufbau.UHR_START_S
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return FakeAdapter.ohne_datenbank()
		e.nachweis = _nachweis
		e.kern_fabrik = func(_uhr: UhrPort, _scheiben: ScheibenPort, _speicher: SpeicherPort, regeln: Regeldaten,
				hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
			var kern: Kern = Kern.new(_fake_uhr, FakeScheibe.new(), FakeSpeicher.new(), regeln, hausfarben, einstellungen)
			kern.ereignisse_je_sekunde_setzen(EchterKernAufbau.EREIGNISSE_JE_SEKUNDE)
			return kern
	add_child(host)
	return auto_free(host)


# Aufbau über dem Kern des Hosts: gründet die Welt und legt Linie und Schiffe an (wie nachweis/025).
func _aufbau(e: Host.Ergebnis) -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.new()
	a.kern = e.kern
	a.uhr = _fake_uhr
	a.befund = e.befund
	a.ergebnis = e
	assert_bool(a.gruenden()).is_true()
	a.bestuecken()
	var schiffe: SchiffeSystem = a.system(&"schiffe") as SchiffeSystem
	for nr: int in range(2, 6):
		schiffe.api().schiff_anlegen(SPIELER * 8388608 + nr, SPIELER, EchterKernAufbau.HEIMATHAFEN, EchterKernAufbau.KLASSE_K)
	schiffe.schiffszahl_teilwirkung(SPIELER, EchterKernAufbau.LINIE, 5)
	a.abarbeiten()
	return a


func _vorruecken(a: EchterKernAufbau, sekunden: int) -> void:
	a.uhr.vorwaerts(sekunden)
	a.kern.zeit_pruefen()
	a.kern.auf_zielzeit_vorruecken()
	a.abarbeiten()


func test_ki_erschliesst_im_echten_spiel_beim_ersten_zug_eine_region() -> void:
	var host: Host = _start()
	var a: EchterKernAufbau = _aufbau(host.start_ergebnis())
	var investitionen: Investitionen = a.system(&"investitionen") as Investitionen
	_vorruecken(a, SCHRITT_S)
	assert_array(investitionen.regionen(2)).is_equal([3, 4])
	assert_int((a.system(&"ki") as KiReederei).fehlerzaehler()).is_equal(0)


# Der Kern baut seinen Kommandodienst bei einer neuen Gründung neu; die KI sendet danach weiter.
func test_ki_sendet_nach_neuer_gruendung_weiter() -> void:
	var host: Host = _start()
	var a: EchterKernAufbau = _aufbau(host.start_ergebnis())
	var investitionen: Investitionen = a.system(&"investitionen") as Investitionen
	_vorruecken(a, SCHRITT_S)
	assert_array(investitionen.regionen(2)).is_equal([3, 4])
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	investitionen = a.system(&"investitionen") as Investitionen
	assert_array(investitionen.regionen(2)).is_equal([3])
	_vorruecken(a, 2 * SCHRITT_S)
	assert_array(investitionen.regionen(2)).is_equal([3, 4])
	assert_int((a.system(&"ki") as KiReederei).fehlerzaehler()).is_equal(0)
