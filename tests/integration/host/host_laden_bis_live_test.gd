## Fährt die Hauptszene von einem geladenen Platz bis Live (Befund der Nachweis-Session zu messung/007 AC-26,
## 2026-12-22): Eine erste Sitzung gründet über den Produktweg und schließt; eine zweite Sitzung startet einen Tag später
## auf demselben Fake-Speicher, lädt (L1), holt nach und erreicht Live, ohne Uhr-Rückfrage.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
## Ein Tag Abwesenheit: weit unter `uhr_plausibel_s` der Klasse-B-Daten, also keine Rückfrage.
const EIN_TAG_S: int = 86_400
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 40
## Obergrenze der Frames für das Nachholen eines Tags in Scheiben.
const MAX_NACHHOL_FRAMES: int = 2000

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


func _vorruecken_bis(host: Host, ziel: StringName, schritte: int) -> void:
	for _i: int in schritte:
		if host.start_ergebnis().kern.zustand() == ziel:
			return
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame


func _gruenden_und_schliessen() -> void:
	var erster: Host = _hauptszene()
	erster.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(erster.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _vorruecken_bis(erster, KernZustand.LIVE, MAX_SCHRITTE)
	assert_str(String(erster.start_ergebnis().kern.zustand())).is_equal("live")
	remove_child(erster)
	erster.free()
	await get_tree().process_frame


func test_geladener_platz_einen_tag_spaeter_erreicht_live_ohne_uhr_rueckfrage() -> void:
	# Arrange: erste Sitzung gründet und schließt; die Uhr steht einen Tag später.
	await _gruenden_und_schliessen()
	_uhr_s = UHR_START_S + EIN_TAG_S

	# Act: zweite Sitzung lädt denselben Speicher und holt nach.
	var zweiter: Host = _hauptszene()
	var e: Host.Ergebnis = zweiter.start_ergebnis()
	await _vorruecken_bis(zweiter, KernZustand.LIVE, MAX_NACHHOL_FRAMES)

	# Assert
	assert_str(String(e.einstieg.wahl().code)).is_equal("L1")
	assert_str(String(e.kern.lade_grund())).is_empty()
	assert_bool(e.kern.uhr_rueckfrage_offen()).is_false()
	assert_str(String(e.kern.zustand())).is_equal("live")
	assert_int(e.kern.spielzeit_s()).is_equal(UHR_START_S + EIN_TAG_S)
