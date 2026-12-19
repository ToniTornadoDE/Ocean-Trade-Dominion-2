## PROTOTYPE - NOT FOR PRODUCTION (Spike P6, identitaet/013).
## Prueft Texteingabe im Web-Build: HTML-Feld ueber dem Canvas (Hauptweg, ADR-0009 §9) gegen LineEdit mit
## experimental_virtual_keyboard (Gegenprobe). URL-Parameter: modus=html|lineedit, typ=input|textarea.
## Jede Beobachtung geht mit dem Praefix "SPIKE13 " auf die Browser-Konsole.
extends Control

const FELD_X: int = 20
const FELD_Y: int = 240
const FELD_B: int = 350
const FELD_H: int = 44

var _modus: String = "html"
var _typ: String = "input"
var _web: bool = false
var _status: Label
var _tasten: Label
var _line_edit: LineEdit
var _tasten_n: int = 0
var _letzte_hoehe: int = -1
var _letzte_vk_hoehe: int = -1
var _takt: float = 0.0


func _ready() -> void:
	_web = OS.has_feature("web")
	if _web:
		JavaScriptBridge.eval(FileAccess.get_file_as_string("res://spike13.js"), true)
		var q: String = str(JavaScriptBridge.eval("location.search", true))
		var params: Dictionary = _params(q)
		_modus = String(params.get("modus", "html"))
		_typ = String(params.get("typ", "input"))
		JavaScriptBridge.eval("window.spike13.info()", true)
	_log("godot_start modus=%s typ=%s web=%s" % [_modus, _typ, _web])
	_bauen()


func _params(q: String) -> Dictionary:
	var d: Dictionary = {}
	for teil: String in q.trim_prefix("?").split("&", false):
		var kv: PackedStringArray = teil.split("=", false, 1)
		if kv.size() == 2:
			d[kv[0]] = kv[1]
	return d


func _log(text: String) -> void:
	print("SPIKE13 ", text)


func _bauen() -> void:
	_status = _label(Rect2(10, 10, 370, 110), "")
	_knopf(Rect2(10, 130, 180, 48), "Feld öffnen", _feld_oeffnen)
	_knopf(Rect2(200, 130, 180, 48), "Feld schließen", _feld_schliessen)
	_label(Rect2(10, 190, 370, 40), "Feldplatz (Modus %s):" % _modus)
	if _modus == "lineedit":
		_line_edit = LineEdit.new()
		_line_edit.position = Vector2(FELD_X, FELD_Y)
		_line_edit.size = Vector2(FELD_B, FELD_H)
		_line_edit.text_changed.connect(_on_line_edit_text)
		_line_edit.focus_entered.connect(func() -> void: _log("lineedit_fokus_an"))
		_line_edit.focus_exited.connect(func() -> void: _log("lineedit_fokus_aus"))
		add_child(_line_edit)
	_tasten = _label(Rect2(10, 300, 370, 280), "Tasten bei Godot:")
	var flaeche: ColorRect = ColorRect.new()
	flaeche.color = Color(0.3, 0.3, 0.35)
	flaeche.position = Vector2(10, 600)
	flaeche.size = Vector2(370, 200)
	flaeche.gui_input.connect(_on_flaeche_input)
	add_child(flaeche)
	var l: Label = Label.new()
	l.text = "Canvas-Tippfläche"
	l.position = Vector2(10, 10)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flaeche.add_child(l)


func _label(r: Rect2, text: String) -> Label:
	var l: Label = Label.new()
	l.position = r.position
	l.size = r.size
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _knopf(r: Rect2, text: String, ziel: Callable) -> void:
	var b: Button = Button.new()
	b.position = r.position
	b.size = r.size
	b.text = text
	b.pressed.connect(ziel)
	add_child(b)


func _feld_oeffnen() -> void:
	_log("knopf_oeffnen modus=%s" % _modus)
	if _modus == "lineedit":
		if _line_edit != null:
			_line_edit.grab_focus()
		return
	if _web:
		JavaScriptBridge.eval("window.spike13.oeffnen('%s', %d, %d, %d, %d)" % [_typ, FELD_X, FELD_Y, FELD_B, FELD_H], true)


func _feld_schliessen() -> void:
	_log("knopf_schliessen modus=%s" % _modus)
	if _modus == "lineedit":
		if _line_edit != null:
			_line_edit.release_focus()
		return
	if _web:
		JavaScriptBridge.eval("window.spike13.schliessen(false)", true)


func _on_line_edit_text(text: String) -> void:
	var cps: PackedStringArray = []
	for i: int in text.length():
		cps.append("U+%04X" % text.unicode_at(i))
	_log("lineedit_text wert=\"%s\" len=%d codepoints=%s" % [text, text.length(), " ".join(cps)])


func _on_flaeche_input(e: InputEvent) -> void:
	var pos: Vector2 = Vector2.ZERO
	var art: String = ""
	if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		pos = (e as InputEventMouseButton).position
		art = "maus"
	elif e is InputEventScreenTouch and (e as InputEventScreenTouch).pressed:
		pos = (e as InputEventScreenTouch).position
		art = "touch"
	if art == "":
		return
	var da: String = "?"
	if _web:
		da = str(JavaScriptBridge.eval("window.spike13.feld_da()", true))
	_log("canvas_tipp art=%s pos=%d,%d feld_im_dom=%s" % [art, int(pos.x), int(pos.y), da])
	await get_tree().create_timer(0.3).timeout
	if _web:
		_log("canvas_tipp_nach_300ms feld_im_dom=%s aktiv=%s" % [
				str(JavaScriptBridge.eval("window.spike13.feld_da()", true)),
				str(JavaScriptBridge.eval("window.spike13.aktiv()", true))])


func _input(e: InputEvent) -> void:
	if e is InputEventKey and (e as InputEventKey).pressed and not (e as InputEventKey).echo:
		var k: InputEventKey = e as InputEventKey
		_tasten_n += 1
		var zeile: String = "taste n=%d keycode=%d phys=%d unicode=%d text=\"%s\"" % [
				_tasten_n, k.keycode, k.physical_keycode, k.unicode, OS.get_keycode_string(k.keycode)]
		_log(zeile)
		_tasten.text = "Tasten bei Godot (%d):\n%s" % [_tasten_n, zeile]


func _process(delta: float) -> void:
	_takt += delta
	if _takt < 0.25:
		return
	_takt = 0.0
	var hoehe: int = 0
	var wert: String = ""
	if _web:
		hoehe = int(JavaScriptBridge.eval("window.spike13.hoehe", true))
		wert = str(JavaScriptBridge.eval("window.spike13.wert", true))
	var vk: int = DisplayServer.virtual_keyboard_get_height()
	if vk != _letzte_vk_hoehe:
		_letzte_vk_hoehe = vk
		_log("virtual_keyboard_get_height=%d" % vk)
	_letzte_hoehe = hoehe
	_status.text = "modus=%s typ=%s\ntastatur_hoehe (visualViewport)=%d\nvirtual_keyboard_get_height=%d\nfeldwert=\"%s\"" % [
			_modus, _typ, hoehe, vk, wert]
