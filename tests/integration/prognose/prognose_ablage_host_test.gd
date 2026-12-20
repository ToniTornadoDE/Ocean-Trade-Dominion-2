## Prognose Story 016: Produktionsverdrahtung der Ablage-Quelle im Host (Hauptszene, FakeAdapter, echter Kern). Die Quelle
## entsteht aus `ablage_max` der Klasse-B-Einstellungen; nach dem Laden hält die Prognose des Kerns die geladene Ablage.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"

var _eingaben: Host.Eingaben = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_eingaben = null
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		_eingaben = e
		e.uhr_quelle = func() -> float: return 1_700_000_000
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
	add_child(host)
	return auto_free(host)


func test_host_baut_die_quelle_und_bindet_die_ablage_der_prognose() -> void:
	var host: Host = _hauptszene()
	var erg: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(erg.fehler)).is_empty()
	var quelle: PrognoseAblageQuelle = _eingaben.prognose_quelle as PrognoseAblageQuelle
	assert_object(quelle).is_not_null()
	var prognose: Prognose = erg.kern.prognose as Prognose
	assert_object(prognose).is_not_null()

	quelle.laden({"eintraege": [{"eingriffs_id": 5, "art": 3, "delta": [1], "erl_basis": [10], "stufe_idx": 1,
			"lohnt_ab_idx": 0, "eigener_nachweis": 1, "vollstaendig": 0, "ungueltig": 0}]})

	assert_object(prognose.ablage()).is_same(quelle.ablage())
	assert_bool(prognose.ablage().hat(5)).is_true()
