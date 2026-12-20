## Prüft die Übergabe der Schließzeiten des Nachweises durch den Host (Story nachweis/001, AC-5; ADR-0013 Entscheidung 4):
## Nach dem Produktionsstart hält der [Einstieg] dasselbe Objekt, das der Lader gebaut hat, mit den Werten der echten Dateien.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"

var _max_fps_vorher: int = 0
var _uhr_us: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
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
		e.adapter_fabrik = func() -> SpeicherAdapter: return FakeAdapter.ohne_datenbank()
	add_child(host)
	return auto_free(host)


# AC-5
func test_ac5_einstieg_haelt_nach_dem_produktionsstart_das_objekt_des_laders() -> void:
	var e: Host.Ergebnis = _hauptszene().start_ergebnis()

	assert_str(String(e.fehler)).is_empty()
	assert_object(e.befund.nachweis_schliesszeiten).is_not_null()
	assert_object(e.einstieg).is_not_null()
	assert_object(e.einstieg.nachweis_schliesszeiten).is_same(e.befund.nachweis_schliesszeiten)
	assert_int(e.einstieg.nachweis_schliesszeiten.halten_ms()).is_equal(400)
	assert_int(e.einstieg.nachweis_schliesszeiten.max_ein_fenster_ms()).is_equal(1000)
	assert_int(e.einstieg.nachweis_schliesszeiten.max_zwei_fenster_ms()).is_equal(1600)
