## Zeitraffer Regel 18a, AC-38 im echten Host: Nach einem kurzen Nachholen sichert der Kern im selben Bild, in dem das
## Laden endet. Die Besuchsgrenze darf dabei nicht den Snapshot aus der Ladephase (leere Welt, Spielzeit 0) nehmen.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 60
## Unter `besuch_pause_s`: Das Laden setzt denselben Besuch fort, ohne Öffnen.
const ABWESEND_KURZ_S: int = 3
## Über `besuch_pause_s`, aber ohne Lauf: Das Laden ist ein Öffnen.
const ABWESEND_NEUER_BESUCH_S: int = 1000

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
		e.sichtbar_uhr_ms = func() -> int: return 0
		# Nur im Web-Build gehört der Abschnitt `logbuch` zum Platz.
		e.tag_quelle = func(name: StringName) -> bool: return name == Host.TAG_WEB
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


func _bild() -> void:
	_adapter.vorruecken(VERZUG_MS)
	await get_tree().process_frame


func _bis_live(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
		await _bild()
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


func _logbuch(host: Host) -> LogbuchQuelle:
	return host.start_ergebnis().zeitraffer_anschluss._quelle


# Gründet, versteckt den Tab (Platz mit `gesehen_bis_s`) und schließt. Liefert `gesehen_bis_s` des Platzes.
func _besuch_und_schliessen() -> int:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _bis_live(host)
	_uhr_s += 5
	for _i: int in 6:
		await _bild()
	host.start_ergebnis().kern.sichtbarkeit_setzen(false)
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)
	var gesehen: int = _logbuch(host).gesehen_bis_s()
	assert_int(gesehen).is_equal(_uhr_s)
	remove_child(host)
	host.free()
	await get_tree().process_frame
	return gesehen


func test_host_kurz_weg_sichern_im_ladebild_behaelt_gesehen_bis() -> void:
	# Arrange
	var gesehen: int = await _besuch_und_schliessen()
	_uhr_s += ABWESEND_KURZ_S
	# Act
	var host: Host = _hauptszene()
	await _bis_live(host)
	# Assert
	assert_int(_logbuch(host).gesehen_bis_s()).is_greater_equal(gesehen)


func test_host_neuer_besuch_sichern_im_ladebild_neu_ab_ist_der_letzte_besuch() -> void:
	# Arrange
	var gesehen: int = await _besuch_und_schliessen()
	_uhr_s += ABWESEND_NEUER_BESUCH_S
	# Act
	var host: Host = _hauptszene()
	await _bis_live(host)
	await _bild()
	# Assert
	assert_int(_logbuch(host).neu_ab_s()).is_equal(gesehen)
