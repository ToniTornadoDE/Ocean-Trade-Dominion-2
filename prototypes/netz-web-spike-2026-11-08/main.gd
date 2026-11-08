# PROTOTYPE - NOT FOR PRODUCTION
# Question: Laeuft ein Godot-4.7.2-Web-Build mit Netz in Stufe-1-Dichte stabil und
# einhaendig bedienbar auf einem echten iPhone?
# Date: 2026-11-08
extends Node2D

const WORLD := Vector2(900, 1500)
const TAP_MOVE_LIMIT := 12.0
const PETROL_LAND := Color(0.09, 0.22, 0.25)
const BONE := Color(0.93, 0.91, 0.84)
const HOUSE := Color(0.95, 0.62, 0.15)
const OTHER := Color(0.40, 0.55, 0.58)
const SIGNAL := Color(0.89, 0.26, 0.16)

const NAMES := [
	"Hamburg", "Rotterdam", "Antwerpen", "Le Havre", "Bilbao", "Lissabon", "Algeciras",
	"Genua", "Marseille", "Piräus", "Istanbul", "Alexandria", "Port Said", "Dschidda",
	"Dubai", "Mumbai", "Colombo", "Singapur", "Hongkong", "Shanghai", "Busan", "Yokohama",
	"Los Angeles", "New York", "Santos",
]

var ports: Array[Vector2] = []
var lines: Array = []
var sel_port := -1
var sel_line := -1
var phase := 0.0
var redraw_timer := 0.0
var bottleneck_line := 3

var touch_down := false
var touch_moved := 0.0
var touch_count := 0
var drag_count := 0
var tap_count := 0
var pinch_seen := 0
var touch_id := -1
var raw_drag_count := 0
var last_index := 0
var last_drag_index := 0

var hud: Label
var info: Label
var hud_timer := 0.0
var last_frames := 0
var redraws_per_sec := 0
var redraws_this_sec := 0
var load_ms := -1
var ua := "?"
var gl_info := "?"
var font: Font


func _ready() -> void:
	font = ThemeDB.fallback_font
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in NAMES.size():
		var row := i % 5
		var col := i / 5
		ports.append(Vector2(
			90.0 + row * 180.0 + rng.randf_range(-45, 45),
			90.0 + col * 290.0 + rng.randf_range(-70, 70)))
	lines = [
		[0, 1, 2, 3, 4], [5, 6, 7, 8, 9], [10, 11, 12, 13, 14], [15, 16, 17, 18, 19],
		[20, 21, 22, 23, 24], [0, 5, 10, 15, 20], [1, 6, 11, 16, 21], [2, 7, 12, 17, 22],
		[3, 8, 13, 18, 23], [4, 9, 14, 19, 24], [0, 6, 12, 18, 24], [4, 8, 12, 16, 20],
	]
	_build_hud()
	_read_browser_info()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := ColorRect.new()
	panel.color = Color(0, 0, 0, 0.72)
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_top = -176
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(panel)
	hud = Label.new()
	hud.add_theme_font_size_override("font_size", 13)
	hud.position = Vector2(10, 6)
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.size = Vector2(370, 110)
	panel.add_child(hud)
	info = Label.new()
	info.add_theme_font_size_override("font_size", 15)
	info.add_theme_color_override("font_color", HOUSE)
	info.position = Vector2(10, 150)
	info.text = "Ziehen: Karte. Tippen: Hafen oder Linie."
	panel.add_child(info)


func _read_browser_info() -> void:
	if not OS.has_feature("web"):
		ua = "kein Browser"
		return
	load_ms = int(JavaScriptBridge.eval("Math.round(performance.now())", true))
	ua = str(JavaScriptBridge.eval("navigator.userAgent", true))
	JavaScriptBridge.eval(
		"window.__ctxLost=0;var c=document.querySelector('canvas');"
		+ "if(c){c.addEventListener('webglcontextlost',function(){window.__ctxLost++;});}", true)
	gl_info = RenderingServer.get_video_adapter_name()


func _process(delta: float) -> void:
	redraw_timer += delta
	if redraw_timer >= 0.5:
		redraw_timer = 0.0
		phase = fmod(phase + 0.004, 1.0)
		queue_redraw()
	hud_timer += delta
	if hud_timer >= 1.0:
		hud_timer = 0.0
		var frames := Engine.get_frames_drawn()
		redraws_per_sec = frames - last_frames
		last_frames = frames
		_update_hud()


func _update_hud() -> void:
	var lost := 0
	if OS.has_feature("web"):
		lost = int(JavaScriptBridge.eval("window.__ctxLost", true))
	hud.text = "v2  Bilder/s %d  FPS %d\nLaden %d ms  Kontextverlust %d\nTouch %d  Drag %d  Tipp %d  2 Finger %d\nRoh-Drag %d  ID Touch %d  ID Drag %d\n%s" % [
		redraws_per_sec, Engine.get_frames_per_second(), load_ms, lost,
		touch_count, drag_count, tap_count, pinch_seen,
		raw_drag_count, last_index, last_drag_index, ua.substr(0, 90)]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		last_index = event.index
		if event.pressed:
			if touch_down:
				pinch_seen += 1
				return
			touch_down = true
			touch_id = event.index
			touch_moved = 0.0
			touch_count += 1
		elif event.index == touch_id:
			touch_down = false
			if touch_moved < TAP_MOVE_LIMIT:
				tap_count += 1
				_select_at(event.position)
	elif event is InputEventScreenDrag:
		raw_drag_count += 1
		last_drag_index = event.index
		if touch_down and event.index == touch_id:
			touch_moved += event.relative.length()
			drag_count += 1
			position = _clamp_pan(position + event.relative)


func _clamp_pan(p: Vector2) -> Vector2:
	var view := get_viewport_rect().size
	return Vector2(clampf(p.x, min(0.0, view.x - WORLD.x), 0.0),
		clampf(p.y, min(0.0, view.y - 176.0 - WORLD.y), 0.0))


func _select_at(screen_pos: Vector2) -> void:
	var p := screen_pos - position
	sel_port = -1
	sel_line = -1
	var best := 34.0
	for i in ports.size():
		var d := p.distance_to(ports[i])
		if d < best:
			best = d
			sel_port = i
	if sel_port >= 0:
		info.text = "Hafen: %s" % NAMES[sel_port]
		queue_redraw()
		return
	best = 26.0
	for l in lines.size():
		for s in lines[l].size() - 1:
			var q := Geometry2D.get_closest_point_to_segment(p, ports[lines[l][s]], ports[lines[l][s + 1]])
			if p.distance_to(q) < best:
				best = p.distance_to(q)
				sel_line = l
	info.text = "Linie %d" % (sel_line + 1) if sel_line >= 0 else "Nichts getroffen"
	queue_redraw()


func _line_points(l: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var idx: Array = lines[l]
	for s in idx.size() - 1:
		var a: Vector2 = ports[idx[s]]
		var b: Vector2 = ports[idx[s + 1]]
		var ctrl := (a + b) * 0.5 + (b - a).orthogonal() * 0.12
		for t in 13:
			out.append(a.bezier_interpolate(a.lerp(ctrl, 0.66), b.lerp(ctrl, 0.66), b, t / 12.0))
	return out


func _draw() -> void:
	draw_rect(Rect2(Vector2(40, 200), Vector2(260, 500)), PETROL_LAND)
	draw_rect(Rect2(Vector2(560, 760), Vector2(320, 620)), PETROL_LAND)
	for l in lines.size():
		var pts := _line_points(l)
		var col := HOUSE if l % 3 == 0 else OTHER
		var width := 5.0 if l == sel_line else 3.0
		draw_polyline(pts, col, width, true)
		for k in 6:
			var u := fmod(phase + k / 6.0, 1.0)
			if l == bottleneck_line and (k == 2 or k == 3):
				u = fmod(phase + 2.4 / 6.0, 1.0)
			var f := u * (pts.size() - 1)
			var i := int(f)
			var pos := pts[i].lerp(pts[mini(i + 1, pts.size() - 1)], f - i)
			var dir := (pts[mini(i + 1, pts.size() - 1)] - pts[i]).normalized()
			var hull := PackedVector2Array([
				pos + dir * 8.0, pos + dir.orthogonal() * 4.0, pos - dir * 7.0, pos - dir.orthogonal() * 4.0])
			draw_colored_polygon(hull, BONE)
	for i in ports.size():
		var fill := float(i % 5 + 1) / 5.0
		draw_arc(ports[i], 13.0, 0.0, TAU, 32, BONE, 2.0, true)
		draw_arc(ports[i], 13.0, -PI / 2, -PI / 2 + TAU * fill, 32, HOUSE, 4.0, true)
		if i == sel_port:
			draw_arc(ports[i], 21.0, 0.0, TAU, 32, BONE, 2.0, true)
		draw_string(font, ports[i] + Vector2(-34, 34), NAMES[i], HORIZONTAL_ALIGNMENT_CENTER, 68.0, 12, BONE)
	var notch: Vector2 = ports[lines[bottleneck_line][2]]
	draw_colored_polygon(PackedVector2Array([
		notch + Vector2(-9, -26), notch + Vector2(9, -26), notch + Vector2(0, -14)]), SIGNAL)
