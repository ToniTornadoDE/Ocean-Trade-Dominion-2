## Chip einer Taktstufe im Linien-Panel (Liniennetz und Takt AC-69; UX-Spec `design/ux/panels.md`, Komponente „Feld
## Takt“): Abstand in Stunden, darunter ein Ring je Abfahrt am Tag und der Schiffsbedarf, an der geltenden Stufe
## „gilt“. Reicht die Breite nicht, steht der Bedarf unter den Ringen.
class_name EoTaktChip
extends Button

## Radius eines Rings in dp.
const RING_R: float = 3.0
## Abstand zweier Ringe in dp.
const RING_LUECKE: float = 2.0
## Seitlicher Rand des Inhalts in dp; ohne ihn berühren Ringe und Bedarf bei 320 dp den Umriss.
const RAND: float = 4.0
## Strichstärke der Ringe in dp.
const RING_STRICH: float = 1.2

var _stunden: Label
var _ringe: Control
var _bedarf: Label
var _spalte: VBoxContainer
var _zahl: int = 0
var _farbe: Color = Color.WHITE
var _hoehe: float = 0.0


func _init() -> void:
	toggle_mode = true
	_spalte = VBoxContainer.new()
	_spalte.name = "Spalte"
	_spalte.alignment = BoxContainer.ALIGNMENT_CENTER
	_spalte.add_theme_constant_override(&"separation", 0)
	_spalte.set_anchors_preset(Control.PRESET_FULL_RECT)
	_spalte.offset_left = RAND
	_spalte.offset_right = -RAND
	add_child(_spalte)
	_stunden = _neues_label("Stunden", _spalte)
	var zeile := HFlowContainer.new()
	zeile.name = "Zeile"
	zeile.alignment = FlowContainer.ALIGNMENT_CENTER
	zeile.add_theme_constant_override(&"h_separation", 4)
	zeile.add_theme_constant_override(&"v_separation", 0)
	_spalte.add_child(zeile)
	_ringe = Control.new()
	_ringe.name = "Ringe"
	_ringe.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_ringe.draw.connect(_ringe_zeichnen)
	zeile.add_child(_ringe)
	_bedarf = _neues_label("Bedarf", zeile)
	for c: Control in [_spalte, zeile, _ringe]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spalte.minimum_size_changed.connect(_hoehe_setzen)


## Zeigt [param stunden] und darunter [param ringe] Ringe mit [param bedarf]; [param farbe] gilt für Text und Ringe,
## [param hoehe] ist die Mindesthöhe in dp, [param gross] und [param klein] sind die Schriftgrößen.
func zeigen(stunden: String, ringe: int, bedarf: String, farbe: Color, hoehe: float, gross: int, klein: int) -> void:
	_stunden.text = stunden
	_bedarf.text = bedarf
	_bedarf.visible = not bedarf.is_empty()
	_stunden.add_theme_font_size_override(&"font_size", gross)
	_bedarf.add_theme_font_size_override(&"font_size", klein)
	_stunden.add_theme_color_override(&"font_color", farbe)
	_bedarf.add_theme_color_override(&"font_color", farbe)
	_zahl = ringe
	_farbe = farbe
	_ringe.visible = ringe > 0
	_ringe.custom_minimum_size = Vector2(ringe * (2.0 * RING_R + RING_LUECKE), 2.0 * RING_R + RING_STRICH)
	_ringe.queue_redraw()
	_hoehe = hoehe
	accessibility_name = (stunden + " " + bedarf).strip_edges()
	_hoehe_setzen()


## Zahl der gezeichneten Ringe.
func ringe() -> int:
	return _zahl


## Text der zweiten Zeile: Schiffsbedarf oder „gilt“.
func bedarf_text() -> String:
	return _bedarf.text


func _hoehe_setzen() -> void:
	custom_minimum_size.y = maxf(_hoehe, _spalte.get_combined_minimum_size().y)


func _neues_label(knoten: String, eltern: Node) -> Label:
	var l := Label.new()
	l.name = knoten
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eltern.add_child(l)
	return l


func _ringe_zeichnen() -> void:
	for i: int in _zahl:
		_ringe.draw_arc(Vector2(RING_R + RING_LUECKE / 2.0 + i * (2.0 * RING_R + RING_LUECKE), _ringe.size.y / 2.0), RING_R,
				0.0, TAU, 20, _farbe, RING_STRICH, true)
