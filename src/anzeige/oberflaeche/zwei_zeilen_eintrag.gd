## Listeneintrag mit Name und Unterzeile (UX `interaction-patterns.md` E1; „nicht gedeckt“ L3; `design/ux/investieren.md`,
## Component Inventory: Kauf-Eintrag und Linien-Eintrag).
##
## Ein [Button] ohne eigenen Text mit zwei Zeilen darin: So lässt sich der Name dimmen, ohne dass die Unterzeile
## („fehlen N“) schlechter lesbar wird. Der Eintrag wächst mit umbrechenden Namen; der Screenreader liest beide Zeilen.
class_name EoZweiZeilenEintrag
extends Button

## Deckkraft des Namens, wenn die Kasse den Preis nicht deckt (IV5, „Name 40 %“).
const GEDIMMT_ALPHA: float = 0.4

var _spalte: VBoxContainer
var _name: Label
var _unter: Label
var _min_h: float


## [param min_h] ist die Mindesthöhe in dp. [param werte] gibt der Unterzeile Größe und Farbe; ohne sie (`null`) gilt das
## Theme.
func _init(min_h: float, werte: ErgebniskarteWerte = null) -> void:
	_min_h = min_h
	custom_minimum_size.y = min_h
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_spalte = VBoxContainer.new()
	_spalte.name = "Zeilen"
	_spalte.alignment = BoxContainer.ALIGNMENT_CENTER
	_spalte.add_theme_constant_override(&"separation", 0)
	_spalte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spalte.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_spalte)
	_name = _zeile("Name")
	_unter = _zeile("Unterzeile")
	if werte != null:
		_unter.add_theme_font_size_override(&"font_size", werte.groesse_klein)
		_unter.add_theme_color_override(&"font_color", werte.schrift_leise)
	_spalte.minimum_size_changed.connect(_hoehe_anpassen)


## Setzt [param titel] und [param unterzeile]; [param gedimmt] dimmt nur den Namen.
func setzen(titel: String, unterzeile: String, gedimmt: bool = false) -> void:
	_name.text = titel
	_name.modulate.a = GEDIMMT_ALPHA if gedimmt else 1.0
	_unter.text = unterzeile
	accessibility_name = "%s, %s" % [titel, unterzeile]


## Der Name des Eintrags.
func titel_text() -> String:
	return _name.text


## Die Unterzeile des Eintrags.
func unterzeile_text() -> String:
	return _unter.text


## Wahr, wenn der Name gedimmt ist.
func ist_gedimmt() -> bool:
	return _name.modulate.a < 1.0


func _zeile(knoten: String) -> Label:
	var l := Label.new()
	l.name = knoten
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spalte.add_child(l)
	return l


func _hoehe_anpassen() -> void:
	custom_minimum_size.y = maxf(_min_h, _spalte.get_combined_minimum_size().y)
