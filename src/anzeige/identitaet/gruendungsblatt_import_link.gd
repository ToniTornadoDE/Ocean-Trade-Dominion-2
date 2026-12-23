## Link „Spielstand importieren“ unter „Reederei gründen“ (GDD Reederei-Identität Regel 2, Einstieg Edge Case Umzug;
## UX-Spec `einstieg.md`, Component Inventory und Interaction Map): Textzeile, Petrol, unterstrichen, gedrückt mit
## doppelt starkem Strich. Ohne Speicher gesperrt mit 40 % und dem Grund als Satz darunter (UR15). Kennt weder
## Spielstand noch Host: Texte kommen fertig herein, der Tipp geht als `pressed` hinaus.
class_name GruendungsblattImportLink
extends Button

## Strichstärke der Unterstreichung in dp, in Ruhe und gedrückt (UX, Interaction Map: gedrückt 2 dp).
const STRICH: float = 1.0
const STRICH_GEDRUECKT: float = 2.0

var _name: Label
var _grund: Label


## [param text] ist der Link, [param grund] der Sperrgrund (leer: frei). Schriftgrößen in dp, [param gesperrt_alpha] die
## Deckkraft des gesperrten Links.
func _init(text_link: String, grund: String, farbe: Color, groesse: int, groesse_grund: int, gesperrt_alpha: float) -> void:
	name = "ImportLink"
	flat = true
	focus_mode = Control.FOCUS_NONE
	accessibility_name = text_link if grund.is_empty() else "%s. %s" % [text_link, grund]
	disabled = not grund.is_empty()
	for zustand: StringName in [&"normal", &"hover", &"pressed", &"disabled", &"focus"]:
		add_theme_stylebox_override(zustand, StyleBoxEmpty.new())
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	spalte.alignment = BoxContainer.ALIGNMENT_CENTER
	spalte.add_theme_constant_override(&"separation", 0)
	spalte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(spalte)
	_name = _zeile(text_link, groesse, farbe)
	_name.modulate.a = gesperrt_alpha if disabled else 1.0
	_name.draw.connect(_strich_zeichnen.bind(farbe))
	spalte.add_child(_name)
	_grund = _zeile(grund, groesse_grund, farbe)
	_grund.visible = disabled
	spalte.add_child(_grund)
	button_down.connect(_name.queue_redraw)
	button_up.connect(_name.queue_redraw)


## Text des Links.
func link_text() -> String:
	return _name.text


## Sichtbarer Sperrgrund; leer, wenn der Link frei ist.
func grund_text() -> String:
	return _grund.text if _grund.visible else ""


func _zeile(inhalt: String, groesse: int, farbe: Color) -> Label:
	var l: Label = Label.new()
	l.text = inhalt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", farbe)
	return l


func _strich_zeichnen(farbe: Color) -> void:
	var breite: float = _name.get_minimum_size().x
	var links: float = (_name.size.x - breite) / 2.0
	var staerke: float = STRICH_GEDRUECKT if button_pressed else STRICH
	_name.draw_rect(Rect2(links, _name.size.y - STRICH_GEDRUECKT, breite, staerke), farbe)
