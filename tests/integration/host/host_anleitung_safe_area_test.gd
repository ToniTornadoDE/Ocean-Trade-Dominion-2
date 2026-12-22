## Installationsanleitung über der Safe Area unten (einstieg/008; ADR-0009 §2): Der Host gibt ihr die Lage der Plattform,
## „Im Browser probieren“ endet auch nach einer Änderung über `safe_u`. Echte Hauptszene ohne Spielstand.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const RAND: float = 16.0
const TOLERANZ: float = 0.5

var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _plattform: FestePlattform


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func test_knopf_endet_ueber_der_safe_area_und_folgt_ihr() -> void:
	var a: Anleitung = await _anleitung(Vector2i(390, 844), {&"safe_o": 47.0, &"safe_u": 34.0})
	assert_object(a).is_not_null()
	assert_float(_knopf_unten(a)).is_equal_approx(844.0 - 34.0 - RAND, TOLERANZ)
	assert_float(_sheet(a).end.y).is_equal_approx(844.0, TOLERANZ)

	_plattform.lage_setzen(PlattformLage.new())
	await _layout()
	assert_float(_knopf_unten(a)).is_equal_approx(844.0 - RAND, TOLERANZ)


func test_anleitung_passt_auf_320_mal_568() -> void:
	var a: Anleitung = await _anleitung(Vector2i(320, 568), {})
	assert_float(_sheet(a).position.y).is_greater_equal(0.0)
	assert_float(_knopf_unten(a)).is_equal_approx(568.0 - RAND, TOLERANZ)


func _anleitung(groesse: Vector2i, lage: Dictionary) -> Anleitung:
	_plattform = FestePlattform.new(PlattformLage.new(lage))
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = groesse
	add_child(bild)
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return 1_700_000_000.0
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.speicher = FakeSpeicher.new()
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.plattform = _plattform
	bild.add_child(host)
	await _layout()
	return host.start_ergebnis().anleitung


func _sheet(a: Anleitung) -> Rect2:
	return (a.find_child("Sheet", true, false) as Control).get_global_rect()


func _knopf_unten(a: Anleitung) -> float:
	return a.knoepfe()[0].get_global_rect().end.y


func _layout() -> void:
	for _i: int in 4:
		await get_tree().process_frame
