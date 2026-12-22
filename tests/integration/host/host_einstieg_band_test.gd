## Hinweisband vor der Welt (UX-Spec `einstieg.md`, EI-UX-AC-27): Im Tab steht „Probe im Browser“ über Ladebildschirm,
## Anleitung und Gründungsblatt, in der App keins; ein Tipp bewirkt nichts und zeigt keinen Druck. Echte Hauptszene.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_S: float = 1_700_000_000.0
const SAFE_O: float = 47.0

var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func test_im_tab_steht_das_band_ueber_der_anleitung() -> void:
	for groesse: Vector2i in [Vector2i(390, 844), Vector2i(375, 568)]:
		var host: Host = await _starten(FakeAdapter.new(), groesse)
		var e: Host.Ergebnis = host.start_ergebnis()
		assert_object(e.anleitung).is_not_null()
		_pruefe_band(e, "Probe im Browser", groesse)
		assert_bool(e.einstieg_band.is_greater_than(e.anleitung)).is_true()


func test_im_tab_steht_das_band_ueber_der_abdeckung_und_unter_dem_gruendungsblatt() -> void:
	var host: Host = await _starten(FakeAdapter.new())
	var e: Host.Ergebnis = host.start_ergebnis()
	e.einstieg.anleitung_verlassen()
	await _bilder(3)

	_pruefe_band(e, "Probe im Browser")
	assert_bool(e.einstieg_band.is_greater_than(e.gruendungsblatt_abdeckung)).is_true()
	assert_bool(e.gruendungsblatt.is_greater_than(e.einstieg_band)).is_true()


func test_vor_dem_ladeergebnis_steht_das_band_ueber_dem_ladebildschirm() -> void:
	var host: Host = await _starten(null)
	var e: Host.Ergebnis = host.start_ergebnis()

	assert_bool(e.einstieg.ist_verteilt()).is_false()
	assert_bool(e.ladebildschirm.visible).is_true()
	_pruefe_band(e, "Probe im Browser")
	assert_bool(e.einstieg_band.is_greater_than(e.ladebildschirm)).is_true()


func test_in_der_app_steht_vor_der_welt_kein_band() -> void:
	var fake: FakeAdapter = FakeAdapter.new()
	fake.ist_app = true
	var host: Host = await _starten(fake)
	var e: Host.Ergebnis = host.start_ergebnis()

	assert_object(e.gruendungsblatt).is_not_null()
	assert_str(e.einstieg_band.band().band_text()).is_empty()


func test_ohne_speicher_steht_speichern_nicht_moeglich_ueber_dem_gruendungsblatt() -> void:
	var fake: FakeAdapter = FakeAdapter.ohne_datenbank()
	fake.ist_app = true
	var host: Host = await _starten(fake)
	var e: Host.Ergebnis = host.start_ergebnis()
	e.meldung_schirm.schirm().knopf(&"verstanden").pressed.emit()
	await _bilder(3)

	assert_object(e.gruendungsblatt).is_not_null()
	_pruefe_band(e, "Speichern nicht möglich")


func test_mit_dem_gruenden_uebernimmt_das_band_der_oberflaeche() -> void:
	var host: Host = await _starten(FakeAdapter.new())
	var e: Host.Ergebnis = host.start_ergebnis()
	e.einstieg.anleitung_verlassen()
	host.gruendung_bestaetigen("Nordsee Linie", &"minze", 1)
	for _i: int in 120:
		await get_tree().process_frame
		if e.gruendungsblatt == null:
			break

	assert_object(e.gruendungsblatt).is_null()
	await _bilder(2)
	assert_bool(e.einstieg_band.visible).is_false()
	assert_str((e.oberflaeche.oberflaeche.get_node("Hinweisband") as Hinweisband).band_text()).is_equal("Probe im Browser")


# Text, Lage unter der Safe Area und keine Annahme von Tipps, damit auch kein Druck zu sehen ist.
func _pruefe_band(e: Host.Ergebnis, text: String, groesse: Vector2i = Vector2i(390, 844)) -> void:
	var b: Hinweisband = e.einstieg_band.band()
	assert_bool(b.is_visible_in_tree()).is_true()
	assert_str(b.band_text()).is_equal(text)
	assert_float(b.global_position.y).is_equal(SAFE_O)
	assert_float(b.get_global_rect().get_center().x).is_equal_approx(groesse.x * 0.5, 0.5)
	assert_int(b.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	assert_int(e.meldung_schirm.band().mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)


# Ohne [param fake] antwortet der Adapter auf die Anzeigeart, aber nie auf das Beanspruchen: Das Laden bleibt offen.
func _starten(fake: FakeAdapter, groesse: Vector2i = Vector2i(390, 844)) -> Host:
	var adapter: FakeAdapter = fake if fake != null else StummerAdapter.new()
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return UHR_S
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.plattform = FestePlattform.new(PlattformLage.new({&"safe_o": SAFE_O, &"safe_u": 34.0,
				&"reduzierte_bewegung_system": true}))
		e.adapter_fabrik = func() -> SpeicherAdapter: return adapter
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = groesse
	add_child(bild)
	bild.add_child(host)
	await _bilder(3)
	return host


func _bilder(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


class StummerAdapter extends FakeAdapter:
	func beanspruchen(_auftrag_id: int, _ersetzen_marke: bool) -> void:
		pass
