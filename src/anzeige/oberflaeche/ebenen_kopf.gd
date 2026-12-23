## Titelzeile mit „‹ Zurück“ über jedem Blatt auf Ebene 2 (EO Story 035; GDD Regel 5; UX `interaction-patterns.md` R2).
##
## Die Zeile liegt zwischen Griff und Inhalt. Der Knoten füllt als Kind des Sheets dessen Inhaltsfläche und hängt die Zeile
## darüber; die [Oberflaeche] rückt den Inhalt dafür um [method hoehe] nach unten. Hat der Inhalt eine eigene Titelzeile
## (Label [constant TITEL]), übernimmt der Kopf ihren Text und blendet sie aus, damit der Titel nicht doppelt steht.
class_name EoEbenenKopf
extends Control

## Tipp auf „‹ Zurück“.
signal zurueck_getippt()
## [method hoehe] hat sich geändert (Titel umgebrochen oder andere Breite).
signal hoehe_geaendert()

## Name der eigenen Titelzeile eines Inhalts.
const TITEL: String = "Titel"

var _zeile: Control
var _knopf: Button
var _titel: EoTitelLabel
var _eigener: Label = null
var _ersatz: String = ""
var _titel_h: float = 0.0
var _luecke: float = 0.0
var _hoehe: float = 0.0


func _init() -> void:
	name = "EbenenKopf"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zeile = Control.new()
	_zeile.name = "Zeile"
	_zeile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_zeile)
	_knopf = Button.new()
	_knopf.name = "Zurueck"
	_knopf.flat = true
	_knopf.pressed.connect(zurueck_getippt.emit)
	_zeile.add_child(_knopf)
	_titel = EoTitelLabel.new()
	_titel.name = "Titelzeile"
	_titel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_titel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_titel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zeile.add_child(_titel)
	resized.connect(_legen)


## Zeigt den Kopf über [param inhalt] (`null` ohne eigenen Knoten). [param ersatz] ist der Titel eines Inhalts ohne eigene
## Titelzeile, [param wort] der Text des Knopfs, [param farbe] die Schrift auf dem Grund des Sheets.
func zeigen(inhalt: Control, ersatz: String, wort: String, farbe: Color, masse: OberflaecheMasse) -> void:
	_ersatz = ersatz
	_titel_h = masse.titel_h
	_eigener = inhalt.get_node_or_null(TITEL) as Label if inhalt != null else null
	_knopf.text = wort
	_knopf.custom_minimum_size = Vector2(masse.bedien_min, masse.titel_h)
	_luecke = masse.luecke
	for zustand: StringName in [&"font_color", &"font_pressed_color", &"font_hover_color", &"font_focus_color",
			&"font_hover_pressed_color"]:
		_knopf.add_theme_color_override(zustand, farbe)
	_titel.add_theme_color_override(&"font_color", farbe)
	visible = true
	aktualisieren()
	_legen()


## Blendet den Kopf aus (Ebene 1 oder ein Blatt mit eigenem Kopf).
func verbergen() -> void:
	visible = false
	if is_instance_valid(_eigener):
		_eigener.visible = true
	_eigener = null


## Gleicht den Titel mit dem Inhalt ab; je Bild zu rufen, weil Panels ihren Titel je Snapshot neu schreiben.
func aktualisieren() -> void:
	if not visible:
		return
	var text: String = _ersatz
	var marke: KarteWerte = null
	if is_instance_valid(_eigener):
		_eigener.visible = false
		text = _eigener.text
		if _eigener is EoTitelLabel:
			marke = (_eigener as EoTitelLabel).marke
	if marke != _titel.marke:
		_titel.marke = marke
		_legen()
	if text != _titel.text:
		_titel.text = text
		_legen()


## Höhe der Zeile in dp; 0, solange der Kopf nicht steht. Ein langer Titel bricht um, dann wächst sie.
func hoehe() -> float:
	return _hoehe if visible else 0.0


## Der Knopf „‹ Zurück“.
func knopf() -> Button:
	return _knopf


## Der gezeigte Titel.
func titel_text() -> String:
	return _titel.text


# Legt Knopf und Titel selbst: Das umbrechende Label bekommt zuerst seine Breite und nennt dann seine Höhe. Ein Container
# mäße es vor dem Layout mit einer Zeile je Zeichen, und das Sheet bekäme die falsche Höhe.
func _legen() -> void:
	var knopf_g: Vector2 = _knopf.get_combined_minimum_size()
	var h: float = maxf(_titel_h, knopf_g.y)
	if size.x > 0.0:
		var x: float = knopf_g.x + _luecke
		_titel.position = Vector2(x, 0.0)
		_titel.size = Vector2(size.x - x, 0.0)
		h = maxf(h, _titel.get_minimum_size().y)
		_titel.size.y = h
	_knopf.size = Vector2(knopf_g.x, h)
	_zeile.size = Vector2(size.x, h)
	_zeile.position = Vector2(0.0, -h)
	if not is_equal_approx(h, _hoehe):
		_hoehe = h
		if visible:
			hoehe_geaendert.emit()
