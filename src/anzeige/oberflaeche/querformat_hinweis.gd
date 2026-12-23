## Querformat-Hinweis der Entscheidungs-Oberfläche (EO Story 019; GDD Regel 23; TR-oberflaeche-011; ADR-0009 §12).
##
## Liegt als letzte Ebene über allem und deckt das ganze Bild ab: Grund in Petrol-Grund, darauf der Hinweis in
## Knochenweiß. Die Farben kommen vom Host über [method farben_setzen] (Art Bible UI-Palette), nicht als Literal.
## Die Ebene meldet sich nicht bei der [EingabeSperre] an: Sie selbst fängt jeden Tipp ab (`MOUSE_FILTER_STOP`), damit
## nichts zur Karte oder zu Sheets darunter durchfällt. Den Wortlaut löst die [Oberflaeche] über den Sprachschlüssel
## [constant TEXT_SCHLUESSEL] auf und übergibt ihn mit [method text_setzen]. Sichtbarkeit schaltet die Oberfläche.
class_name QuerformatHinweis
extends Control

## Sprachschlüssel des Hinweises (Regel 23).
const TEXT_SCHLUESSEL: StringName = &"eo_querformat_hinweis"

var _grund: Panel = null
var _text: Label = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_grund = Panel.new()
	_grund.name = "Grund"
	_grund.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grund.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_grund)
	_text = Label.new()
	_text.name = "Text"
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_text)


## Setzt den deckenden Grund (Petrol-Grund) und die Schriftfarbe (Knochenweiß) aus den Darstellungswerten.
func farben_setzen(grund: Color, schrift: Color) -> void:
	var stil := StyleBoxFlat.new()
	stil.bg_color = grund
	_grund.add_theme_stylebox_override(&"panel", stil)
	_text.add_theme_color_override(&"font_color", schrift)


## Setzt den schon aufgelösten Wortlaut des Hinweises.
func text_setzen(text: String) -> void:
	_text.text = text


## Der angezeigte Wortlaut; leer, solange keiner gesetzt ist.
func text() -> String:
	return _text.text
