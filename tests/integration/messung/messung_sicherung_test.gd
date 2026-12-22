## Test-Messung Story 007, AC-26 (GDD `test-messung.md` Regel 3, Sicherung): Der Besuchssatz eines Öffnens steht im
## nächsten Platz, ohne dass beim Verstecken gesichert wird. Weg des Produkts wie `host_laden_bis_live_test.gd`: Sitzung 1
## gründet über [method Host.gruendung_bestaetigen] und schließt; Sitzung 2 startet einen Tag später auf demselben
## [FakeAdapter], lädt (L1), holt nach, erreicht Live und bleibt 30 Bilder sichtbar ohne Eingriff; dann wird sie ohne
## Verstecken entfernt (der Fake-Speicher sieht kein Sichern beim Verstecken). Sitzung 3 lädt 30 s später denselben Speicher.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const EIN_TAG_S: int = 86_400
const SICHTBAR_S: int = 30
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 40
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


func _bilder(anzahl: int) -> void:
	for _i: int in anzahl:
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame


func _schliessen(host: Host) -> void:
	remove_child(host)
	host.free()
	await get_tree().process_frame


func test_ac26_besuchssatz_steht_nach_dem_neuladen_ohne_sichern_beim_verstecken_im_platz() -> void:
	# Arrange: Sitzung 1 gründet (Besuchssatz der neuen Welt) und schließt
	var erster: Host = _hauptszene()
	erster.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(erster.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _vorruecken_bis(erster, KernZustand.LIVE, MAX_SCHRITTE)
	assert_str(String(erster.start_ergebnis().kern.zustand())).is_equal("live")
	await _schliessen(erster)

	# Act: Sitzung 2 einen Tag später, nachholen bis Live, 30 Bilder sichtbar ohne Eingriff, schließen ohne Verstecken
	_uhr_s = UHR_START_S + EIN_TAG_S
	var zweiter: Host = _hauptszene()
	var e2: Host.Ergebnis = zweiter.start_ergebnis()
	await _vorruecken_bis(zweiter, KernZustand.LIVE, MAX_NACHHOL_FRAMES)
	assert_str(String(e2.kern.zustand())).is_equal("live")
	await _bilder(SICHTBAR_S)
	var n: int = e2.messung.quelle().stand().besuche_anzahl()
	# Der Gründungsbesuch steht nur dann im Platz, wenn Sitzung 1 nach der Gründung noch sichert; hier schließt sie ohne
	# Verstecken, der Gründungsplatz B entsteht vor `welt_angelegt` (ADR-0002 §15). Geprüft wird der Satz von Sitzung 2.
	assert_int(n).is_greater_equal(1)
	assert_int(e2.messung.quelle().stand().besuch(n - 1).wand_utc_s).is_equal(UHR_START_S + EIN_TAG_S)
	await _schliessen(zweiter)
	_uhr_s += SICHTBAR_S
	var dritter: Host = _hauptszene()
	var e3: Host.Ergebnis = dritter.start_ergebnis()
	await _vorruecken_bis(dritter, KernZustand.LIVE, MAX_SCHRITTE)

	# Assert: der geladene Platz trägt den Satz des Besuchs von Sitzung 2; kein neuer, weil die Pause zu kurz ist
	assert_str(String(e3.einstieg.wahl().code)).is_equal("L1")
	var s: MessungStand = e3.messung.quelle().stand()
	assert_int(s.besuche_anzahl()).is_equal(n)
	assert_int(s.besuch(n - 1).wand_utc_s).is_equal(UHR_START_S + EIN_TAG_S)
