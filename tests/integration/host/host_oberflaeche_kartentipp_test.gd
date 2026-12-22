## EO Story 023 (Befunde Web 390 × 844): Ein Tipp auf einen Hafen der Karte öffnet im echten Host das Hafen-Panel; die
## Maus erreicht die Karte ohne Fänger darüber (die Karte selbst nimmt nach ADR-0007 §7 nur Touch). Sheets haben eine
## deckende Fläche mit Rand und Griff; `ui_cancel` schließt.
## Produktionshost mit Gründung wie `host_oberflaeche_kaikauf_test.gd`; Eingaben gehen über `Viewport.push_input`,
## damit jeder Control-Knoten über der Karte (Ladebildschirm, Einstieg, Band, Oberfläche) den Tipp abfangen könnte.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const LOG_MAX: int = 1_000_000
## Fake-Verzug je Speichertransaktion und höchste Schrittzahl (wie `einstieg_gruendung_uebernahme_test.gd`).
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 12

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	get_tree().root.size = VIEWPORT
	_adapter = FakeAdapter.new()
	# In der App ist der Speicher dauerhaft; im Tab sichert die Gründung nicht (wie einstieg_gruendung_uebernahme_test).
	_adapter.ist_app = true
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher
	get_tree().root.size = _groesse_vorher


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
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


# Gründung wie `host_gruendung_produktion_test.gd` und `einstieg_gruendung_uebernahme_test.gd`; der Fake-Speicher
# antwortet sofort, gewartet wird nur auf begrenzt viele Frames, nicht auf Zeit.
func _gruenden(host: Host) -> void:
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	for _i: int in MAX_SCHRITTE:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			return
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame


## Feste Zeit der Kartengesten (ms), damit die Tippdauer null ist.
const ZEIT_MS: int = 0
## Langes Bild wie im Tipplauf b4c7a06f nach 48 h Abwesenheit (ms).
const LANGES_BILD_MS: int = 300
## Viewport wie im Web-Befund (Hochformat 390 × 844); headless ist das Fenster sonst 64 × 64.
const VIEWPORT: Vector2i = Vector2i(390, 844)

## Leere Kartenstelle (Viewport) über dem Sheet der Liste; in der Startwelt liegt dort kein Ziel.
const LEER_PUNKT: Vector2 = Vector2(30.0, 420.0)

var _groesse_vorher: Vector2i = Vector2i.ZERO


# Bildpunkt (Viewport) des ersten Hafens mit Lage im aktuellen Kartenbild.
func _hafen_punkt(karte: Karte) -> Array:
	var w: KarteWeltdaten = karte.weltdaten()
	for h: int in w.haefen:
		var lage: Variant = w.hafen_lage(h)
		if lage is Vector2:
			var lokal: Vector2 = karte.bild().transform.nach_bild(lage as Vector2)
			return [h, karte.get_global_transform_with_canvas() * lokal]
	return []


# Alle sichtbaren Control-Knoten, die an [param punkt] Eingaben fangen könnten (Filter nicht IGNORE), in Baumreihenfolge.
func _faenger(wurzel: Node, punkt: Vector2, aus: Array[String]) -> void:
	var c: Control = wurzel as Control
	if c != null and c.is_visible_in_tree() and c.mouse_filter != Control.MOUSE_FILTER_IGNORE \
			and c.get_global_rect().abs().has_point(punkt):
		aus.append(_pfad(c))
	for k: Node in wurzel.get_children():
		_faenger(k, punkt, aus)


func _pfad(c: Control) -> String:
	return "<keiner>" if c == null else str(c.get_path()) + " filter=" + str(c.mouse_filter)


func _bereit(host: Host) -> Array:
	var e: Host.Ergebnis = host.start_ergebnis()
	await _gruenden(host)
	for _i: int in 4:
		await get_tree().process_frame
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	var karte: Karte = o._karte
	karte.zeit_quelle_setzen(func() -> int: return ZEIT_MS)
	return [o, karte, _hafen_punkt(karte)]


func test_host_oberflaeche_kartentipp_maus_erreicht_karte_ohne_faenger() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var r: Array = await _bereit(host)
	var hp: Array = r[2]
	assert_array(hp).is_not_empty()
	var karte: Karte = r[1]
	# Act: Mausbewegung und Klick an die Bildposition des Hafens
	var bewegung: InputEventMouseMotion = InputEventMouseMotion.new()
	bewegung.position = hp[1]
	bewegung.global_position = hp[1]
	get_viewport().push_input(bewegung)
	await get_tree().process_frame
	var ueber: Control = get_viewport().gui_get_hovered_control()
	var aus: Array[String] = []
	_faenger(host, hp[1], aus)
	# Assert: kein anderer Control-Knoten liegt über der Karte
	assert_object(ueber).is_same(karte)
	assert_array(aus).is_equal([_pfad(karte)])


func test_host_oberflaeche_kartentipp_hafen_oeffnet_hafen_panel() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var r: Array = await _bereit(host)
	var o: Oberflaeche = r[0]
	var hp: Array = r[2]
	assert_array(hp).is_not_empty()
	# Act: Tipp (Touch drücken, loslassen) an der Bildposition des Hafens
	for gedrueckt: bool in [true, false]:
		var t: InputEventScreenTouch = InputEventScreenTouch.new()
		t.index = 0
		t.position = hp[1]
		t.pressed = gedrueckt
		get_viewport().push_input(t)
		await get_tree().process_frame
	# Assert
	assert_str(String(o.offene_oberflaeche())).is_equal(String(Oberflaeche.HAFEN))
	assert_int(o.offene_kennung()).is_equal(hp[0])


# Befund 1 im Tipplauf b4c7a06f (2026-12-22): Nach 48 h Abwesenheit dauerten Bilder 180 bis 440 ms, ein kurzer Tipp kam als
# rund 600 ms an, und die Karte verwarf ihn als Langdruck.
func test_host_oberflaeche_kartentipp_hafen_oeffnet_auch_bei_langen_bildern() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var r: Array = await _bereit(host)
	var o: Oberflaeche = r[0]
	var karte: Karte = r[1]
	var hp: Array = r[2]
	assert_array(hp).is_not_empty()
	var ms: Array[int] = [0]
	karte.zeit_quelle_setzen(func() -> int: return ms[0])
	# Act: zwischen Drücken und Loslassen liegen zwei lange Bilder
	for gedrueckt: bool in [true, false]:
		var t: InputEventScreenTouch = InputEventScreenTouch.new()
		t.index = 0
		t.position = hp[1]
		t.pressed = gedrueckt
		get_viewport().push_input(t)
		for _i: int in 2:
			ms[0] += LANGES_BILD_MS
			await get_tree().process_frame
	# Assert
	assert_str(String(o.offene_oberflaeche())).is_equal(String(Oberflaeche.HAFEN))
	assert_int(o.offene_kennung()).is_equal(hp[0])


func test_host_oberflaeche_kartentipp_kontor_sheet_deckend_mit_rand_und_griff() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var r: Array = await _bereit(host)
	var o: Oberflaeche = r[0]
	var m: OberflaecheMasse = host.start_ergebnis().oberflaeche._masse
	# Act
	o._kontor_oeffnen()
	await get_tree().process_frame
	# Assert
	var sheet: PanelContainer = o.get_node("Sheet")
	var stil: StyleBoxFlat = sheet.get_theme_stylebox(&"panel") as StyleBoxFlat
	assert_object(stil).is_not_null()
	assert_object(stil.bg_color).is_equal(m.sheet_grund)
	assert_float(stil.bg_color.a).is_equal(1.0)
	assert_float(stil.content_margin_left).is_equal(m.rand_ui)
	assert_int(stil.corner_radius_top_left).is_equal(int(m.sheet_radius))
	var g: Rect2 = o.griff_rechteck()
	assert_float(g.size.x).is_equal(m.griff_b)
	assert_float(g.get_center().x).is_equal_approx(sheet.size.x / 2.0, 0.01)
	assert_float(g.get_center().y).is_equal_approx(m.griff_h / 2.0, 0.01)


func test_host_oberflaeche_kartentipp_escape_schliesst_brennpunktliste() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var r: Array = await _bereit(host)
	var o: Oberflaeche = r[0]
	o._leiste.brennpunkte_getippt.emit()
	assert_str(String(o.offene_oberflaeche())).is_equal(String(Oberflaeche.BRENNPUNKTLISTE))
	var stil: StyleBoxFlat = (o.get_node("Sheet") as PanelContainer).get_theme_stylebox(&"panel") as StyleBoxFlat
	assert_float(stil.bg_color.a).is_equal(1.0)
	# Act: Escape über den Viewport
	var taste: InputEventAction = InputEventAction.new()
	taste.action = &"ui_cancel"
	taste.pressed = true
	get_viewport().push_input(taste)
	await get_tree().process_frame
	# Assert
	assert_str(String(o.offene_oberflaeche())).is_equal(String(Oberflaeche.KEINE))


func test_host_oberflaeche_kartentipp_leerer_tipp_schliesst_brennpunktliste() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var r: Array = await _bereit(host)
	var o: Oberflaeche = r[0]
	o._leiste.brennpunkte_getippt.emit()
	# Act: Touch-Tipp auf leere Karte (Mitte oben, kein Hafen dort in der Startwelt)
	for gedrueckt: bool in [true, false]:
		var t: InputEventScreenTouch = InputEventScreenTouch.new()
		t.index = 0
		t.position = LEER_PUNKT
		t.pressed = gedrueckt
		get_viewport().push_input(t)
		await get_tree().process_frame
	# Assert
	assert_str(String(o.offene_oberflaeche())).is_equal(String(Oberflaeche.KEINE))
