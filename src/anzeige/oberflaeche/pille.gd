## Knopf der Knopfzeile (UX `design/ux/brennpunkt.md`, Component Inventory): als Primärknopf eine Knochenweiß-Fläche mit
## halbfettem Petrol-Text, sonst nur Umriss. Gesperrt mit 40 % Deckkraft. Langer Text bricht um, die Schrift bleibt (K9).
class_name EoPille
extends Button

## Wahr: gefüllter Primärknopf; falsch: Umriss-Knopf (auch der Primärknopf bei „Wird gesichert“).
var voll: bool = true:
	set(wert):
		if voll != wert:
			voll = wert
			_stil_setzen()

var _werte: EoFeldWerte
var _farben: ErgebniskarteWerte


## [param werte] und [param farben] geben Maße und Farben; fehlt eines, gilt das Theme. [param p_voll]: Primärknopf.
func _init(werte: EoFeldWerte, farben: ErgebniskarteWerte, p_voll: bool) -> void:
	_werte = werte
	_farben = farben
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	voll = p_voll
	_stil_setzen()


func _ready() -> void:
	_schrift_setzen()


## Sperrt den Knopf ([param gesperrt]) und dimmt ihn; [param gedimmt] falsch lässt ihn dabei voll sichtbar (Druckzustand,
## „Wird gesichert“, Text des Kerns).
func sperren(gesperrt: bool, gedimmt: bool = true) -> void:
	disabled = gesperrt
	modulate.a = _werte.gesperrt_alpha if gesperrt and gedimmt and _werte != null else 1.0


func _draw() -> void:
	if not voll and _werte != null and _farben != null:
		EoUmriss.zeichnen(self, Rect2(Vector2.ZERO, size), _werte.knopf_radius, _werte.umriss, _farben.schrift_leise)


func _stil_setzen() -> void:
	if _werte == null or _farben == null:
		return
	for zustand: StringName in [&"normal", &"hover", &"disabled"]:
		add_theme_stylebox_override(zustand, _kasten(_farben.schrift if voll else Color(_farben.schrift, 0.0)))
	for zustand: StringName in [&"pressed", &"hover_pressed"]:
		add_theme_stylebox_override(zustand, _kasten(_farben.schrift_leise))
	add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	var ruhe: Color = _farben.schrift_auf_pille if voll else _farben.schrift
	for farbe: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_disabled_color"]:
		add_theme_color_override(farbe, ruhe)
	for farbe: StringName in [&"font_pressed_color", &"font_hover_pressed_color"]:
		add_theme_color_override(farbe, _farben.schrift_auf_pille)
	_schrift_setzen()
	queue_redraw()


func _schrift_setzen() -> void:
	if not is_inside_tree() or _werte == null:
		return
	remove_theme_font_override(&"font")
	if voll:
		var fett := FontVariation.new()
		fett.base_font = get_theme_font(&"font")
		fett.variation_embolden = _werte.halbfett
		add_theme_font_override(&"font", fett)


func _kasten(flaeche: Color) -> StyleBoxFlat:
	var k := StyleBoxFlat.new()
	k.bg_color = flaeche
	k.set_corner_radius_all(int(_werte.knopf_radius))
	k.content_margin_left = _werte.knopf_innenrand
	k.content_margin_right = _werte.knopf_innenrand
	k.content_margin_top = 0.0
	k.content_margin_bottom = 0.0
	return k
