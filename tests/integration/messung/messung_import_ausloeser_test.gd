## Test-Messung Story 007, AC-27 Teile 2 und 3 (GDD `test-messung.md` Regel 3; ADR-0002 §19) über den Produktionsstart:
## Sitzung 1 gründet auf Speicher A und schließt; ihr Platz wird zum Importblock. Sitzung 2 läuft auf dem leeren Speicher B
## und importiert über [method Host.import_pruefen] und [method Host.import_ersetzen]; die Neulade-Callable der Eingaben
## zählt nur. Sitzung 3 startet auf B (das Neuladen) und lädt den Block mit `import_geladen`. Teil 2: `zuletzt_aktiv`
## liegt kürzer als `besuch_pause_s` zurück, der Kern meldet kein Öffnen. Teil 3: es liegt länger zurück, der Kern meldet ein
## Öffnen. In beiden Fällen kommt genau ein Besuchssatz zum Satz der Gründung dazu.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const EIN_TAG_S: int = 86_400
## Kürzer als `besuch_pause_s` (300 s in `kern_klasse_b.json`).
const KURZ_S: int = 10
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 60
const BILDER_LIVE: int = 10

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _neu_geladen: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_s = UHR_START_S
	_uhr_us = 0
	_neu_geladen = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene(adapter: FakeAdapter) -> Host:
	_adapter = adapter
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
		e.adapter_fabrik = func() -> SpeicherAdapter: return adapter
		e.neu_laden = func() -> void: _neu_geladen += 1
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


# Sitzung 1 auf Speicher A: gründet und schließt; liefert den Importblock aus ihren Plätzen.
func _block_aus_gruendung() -> PackedByteArray:
	var a: FakeAdapter = FakeAdapter.new()
	a.ist_app = true
	var erster: Host = _hauptszene(a)
	erster.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	a.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(erster.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _vorruecken_bis(erster, KernZustand.LIVE, MAX_SCHRITTE)
	await _bilder(BILDER_LIVE)
	await _schliessen(erster)
	var export: SpielstandExport = SpielstandExport.new()
	for name: String in ["A", "B"]:
		var bytes: PackedByteArray = a.wert_lesen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer())
		if not bytes.is_empty():
			export.platz_merken(StringName(name), bytes, 0)
	return export.exportieren()


# Sitzung 2 auf Speicher B: importiert den Block über den Host; danach steht `zuletzt_aktiv` [param vor_s] zurück.
func _importieren(b: FakeAdapter, block: PackedByteArray, vor_s: int) -> void:
	_uhr_s += EIN_TAG_S
	var zweiter: Host = _hauptszene(b)
	await _bilder(3)
	var pruefung: ImportPruefung = zweiter.import_pruefen(block)
	assert_bool(pruefung.ersetzen_erlaubt()).is_true()
	assert_int(zweiter.import_ersetzen(pruefung)).is_greater_equal(0)
	for _i: int in MAX_SCHRITTE:
		if _neu_geladen > 0:
			break
		await _bilder(1)
	assert_int(_neu_geladen).is_equal(1)
	await _schliessen(zweiter)
	_zuletzt_aktiv_setzen(b, _uhr_s - vor_s)


# Schreibt `zuletzt_aktiv` direkt in den Speicher, damit das Öffnen beim nächsten Laden nicht vom Takt der Vorsitzung abhängt.
func _zuletzt_aktiv_setzen(b: FakeAdapter, wert_s: int) -> void:
	var generation: int = AdapterFormat.bytes_zu_int(
			b.wert_lesen(AdapterFormat.STORE_KLEIN, AdapterFormat.SCHLUESSEL_GENERATION.to_utf8_buffer()))
	b.schreiben(9000, AdapterFormat.STORE_KLEIN, "zuletzt_aktiv".to_utf8_buffer(), AdapterFormat.int_zu_bytes(wert_s),
			generation)
	b.vorruecken(VERZUG_MS)


func _laden_nach_import(b: FakeAdapter) -> Host.Ergebnis:
	var dritter: Host = _hauptszene(b)
	var e: Host.Ergebnis = dritter.start_ergebnis()
	await _vorruecken_bis(dritter, KernZustand.LIVE, MAX_SCHRITTE)
	await _bilder(BILDER_LIVE)
	return e


func test_ac27_teil2_import_ohne_oeffnen_ergibt_genau_einen_satz() -> void:
	# Arrange
	var block: PackedByteArray = await _block_aus_gruendung()
	var b: FakeAdapter = FakeAdapter.new()
	b.ist_app = true
	b.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	await _importieren(b, block, KURZ_S)

	# Act
	var e: Host.Ergebnis = await _laden_nach_import(b)

	# Assert: Gründungssatz aus dem Block plus genau ein Satz des Imports
	assert_str(String(e.einstieg.wahl().code)).is_equal("L1")
	var s: MessungStand = e.messung.quelle().stand()
	assert_int(s.besuche_anzahl()).is_equal(2)
	assert_int(s.besuch(0).wand_utc_s).is_equal(UHR_START_S)
	assert_int(s.besuch(1).wand_utc_s).is_equal(_uhr_s)


func test_ac27_teil3_import_mit_oeffnen_ergibt_genau_einen_satz() -> void:
	# Arrange
	var block: PackedByteArray = await _block_aus_gruendung()
	var b: FakeAdapter = FakeAdapter.new()
	b.ist_app = true
	b.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	await _importieren(b, block, EIN_TAG_S)

	# Act
	var e: Host.Ergebnis = await _laden_nach_import(b)

	# Assert
	assert_str(String(e.einstieg.wahl().code)).is_equal("L1")
	var s: MessungStand = e.messung.quelle().stand()
	assert_int(s.besuche_anzahl()).is_equal(2)
	assert_int(s.besuch(1).wand_utc_s).is_equal(_uhr_s)


func test_ohne_import_bleibt_ein_normales_laden_ohne_neuen_satz() -> void:
	# Arrange: Sitzung 1 gründet auf B, Sitzung 2 lädt kurz danach (kein Import, kein Öffnen)
	var b: FakeAdapter = FakeAdapter.new()
	b.ist_app = true
	var erster: Host = _hauptszene(b)
	erster.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	b.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(erster.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _vorruecken_bis(erster, KernZustand.LIVE, MAX_SCHRITTE)
	await _bilder(BILDER_LIVE)
	await _schliessen(erster)
	_uhr_s += KURZ_S
	_zuletzt_aktiv_setzen(b, _uhr_s - KURZ_S)

	# Act
	var e: Host.Ergebnis = await _laden_nach_import(b)

	# Assert
	assert_str(String(e.einstieg.wahl().code)).is_equal("L1")
	assert_int(e.messung.quelle().stand().besuche_anzahl()).is_equal(1)
