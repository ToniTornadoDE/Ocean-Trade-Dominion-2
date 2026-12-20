## Startzustand nach Regel 15 mit den echten Systemen des Produktionshosts (Investitionen Story 006, AC-22): Nach der
## Gründung hat Besitzer 1 Region 1 und Besitzer 2 Region 3, jeder ein zugeteiltes Schiff auf seiner Startlinie, und E ist 0.
extends GdUnitTestSuite


const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.ohne_datenbank()
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return 1_700_000_000
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
	add_child(host)
	return auto_free(host)


func _gruenden(host: Host) -> void:
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	for _i: int in 60:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			return
		await get_tree().process_frame



func _system(e: Host.Ergebnis, schluessel: StringName) -> Fachsystem:
	for s: Fachsystem in e.kern.module_in_ordnung():
		if s.schluessel() == schluessel:
			return s
	return null


func test_gruendung_legt_regionen_linien_und_zugeteilte_schiffe_ohne_fehler_an() -> void:
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	e.einstieg.sheet_schliessen()
	await _gruenden(host)
	assert_int(e.kern.fehler_wert()).is_equal(0)
	var inv: Investitionen = _system(e, &"investitionen") as Investitionen
	assert_array(inv.regionen(1)).is_equal([1])
	assert_array(inv.regionen(2)).is_equal([3])
	var schiffe: SchiffeSystem = _system(e, &"schiffe") as SchiffeSystem
	var liste: Array[Schiff] = schiffe.zustand().schiffe()
	assert_int(liste.size()).is_equal(2)
	for s: Schiff in liste:
		assert_int(s.linie).is_not_equal(0)


func test_gruendung_legt_linie_schiff_und_kasse_wie_regel_15_an() -> void:
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	e.einstieg.sheet_schliessen()
	await _gruenden(host)
	var netz: Liniennetz = _system(e, &"liniennetz") as Liniennetz
	var schiffe: SchiffeSystem = _system(e, &"schiffe") as SchiffeSystem
	var wirtschaft: Wirtschaft = _system(e, &"wirtschaft") as Wirtschaft
	var linie_1: Linie = netz.zustand().linie(12_582_912)
	assert_array(linie_1.haefen).is_equal([1, 2])
	assert_int(linie_1.takt_stufe).is_equal(e.befund.investitionen_regeldaten.start_takt_stufe())
	assert_int(linie_1.besitzer).is_equal(1)
	var schiff_1: Schiff = null
	for s: Schiff in schiffe.zustand().schiffe():
		if s.quelle == 12_582_913:
			schiff_1 = s
	assert_object(schiff_1).is_not_null()
	assert_int(schiff_1.besitzer).is_equal(1)
	assert_int(schiff_1.linie).is_equal(12_582_912)
	# Keine Kaufzeile: beide Konten tragen das Startkapital der Wirtschaft.
	assert_int(wirtschaft.konto(1).kasse).is_equal(wirtschaft.konto(2).kasse)
	assert_int(wirtschaft.konto(1).kasse).is_equal(10_000_000)
