## Prüft die Host-Anbindung von `querformat` (web-plattform/009, AC-2; ADR-0009 §12): Der Host übernimmt die sichtbare
## Größe beim Start und bei jedem `size_changed` des Viewports in die Lage der Plattform. Start ist der echte
## Produktionsstart der Hauptszene mit Fake-Adapter; die Größe ändert der Test über das Fenster der Wurzel.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const HOCH: Vector2i = Vector2i(390, 844)
const QUER: Vector2i = Vector2i(844, 390)

var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO
var _uhr_us: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	_uhr_us = 0


func after_test() -> void:
	get_tree().root.size = _groesse_vorher
	Engine.max_fps = _max_fps_vorher


func _start() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return 1_700_000_000.0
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


func _sichtbar_quer() -> bool:
	return PlattformLage.ist_querformat(get_viewport().get_visible_rect().size)


func test_start_uebernimmt_die_ausrichtung_des_viewports() -> void:
	# Arrange
	get_tree().root.size = HOCH
	# Act
	var host: Host = _start()
	# Assert
	assert_object(host.plattform()).is_instanceof(DesktopPlattform)
	assert_bool(host.plattform().lage().querformat).is_equal(_sichtbar_quer())


func test_drehen_des_viewports_schaltet_querformat_mit_einem_signal() -> void:
	# Arrange
	get_tree().root.size = HOCH
	var host: Host = _start()
	var lagen: Array[PlattformLage] = []
	host.plattform().lage_geaendert.connect(func(l: PlattformLage) -> void: lagen.append(l))
	var vorher: bool = host.plattform().lage().querformat
	# Act
	get_tree().root.size = QUER
	# Assert
	assert_bool(_sichtbar_quer()).is_true()
	assert_bool(host.plattform().lage().querformat).is_true()
	assert_int(lagen.size()).is_equal(0 if vorher else 1)
	# Act: zurück ins Hochformat
	get_tree().root.size = HOCH
	assert_bool(host.plattform().lage().querformat).is_equal(_sichtbar_quer())


func test_feste_plattform_bleibt_unberuehrt() -> void:
	# Der Host meldet die Größe nur Web- und Desktop-Plattform; ein injizierter Fake behält seine Lage.
	var host: Host = load(HOST_SZENE).instantiate()
	auto_free(host)
	var fake: PlattformPort = preload("res://tests/support/fakes/feste_plattform.gd").new()
	var vorher: PlattformLage = fake.lage()
	Host.plattform_groesse_melden(fake, Vector2(844, 390))
	assert_bool(fake.lage() == vorher).is_true()
