## Karte Story 016: Der Produktionshost reicht `kuesten.json` durch (Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1):
## [method Host.produktions_eingaben] liest den Text, `Darstellung.aus_text` bekommt ihn, und die Karte erhält die Umrisse
## über [KarteWeltdaten] (Land und Küste, Ebene 2). Host wie `host_oberflaeche_kartentipp_test.gd`, ohne Gründung.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const KUESTEN: String = "res://assets/data/darstellung/kuesten.json"

var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func test_produktions_eingaben_lesen_kuesten_json() -> void:
	var host: Host = auto_free(Host.new())
	var e: Host.Eingaben = host.produktions_eingaben()
	assert_str(e.kuesten_roh).is_not_empty()
	assert_str(e.kuesten_roh).is_equal(FileAccess.get_file_as_string(KUESTEN))


func test_host_gibt_der_karte_die_fuenf_landmassen() -> void:
	var host: Host = load(HOST_SZENE).instantiate()
	var adapter: FakeAdapter = FakeAdapter.new()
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
		e.adapter_fabrik = func() -> SpeicherAdapter: return adapter
	add_child(host)
	auto_free(host)
	var erg: Host.Ergebnis = host.start_ergebnis()
	assert_object(erg.darstellung).is_not_null()
	assert_int(erg.darstellung.kuesten().size()).is_equal(5)
	assert_array(erg.darstellung.kuesten_protokoll()).is_empty()
	assert_object(erg.karte).is_not_null()
	assert_int(erg.karte.weltdaten().land_umrisse().size()).is_equal(5)
