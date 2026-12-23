## Lesezeile mit Umriss-Zeichen „Hinweis“ oder Nachweis-Zeichen (Muster L7, [member nachweis]) im Kopf eines Sheets (UX-Spec `design/ux/brennpunkt.md`, K5: „Ohne eigenen
## Nachweis“; Zeichen 16 dp ohne Signalfarbe, Text in Knochen-Zwei). Sperrt nichts und nimmt keinen Tipp an.
class_name EoHinweisZeile
extends HBoxContainer

## Seite des Zeichens in dp.
const ZEICHEN: float = 16.0
## Strichstärke des Zeichens in dp.
const STRICH: float = 1.5

## Wahr: das Zeichen ist der offene Strich mit V-Knick des Nachweises (N18-Warnung, L7) statt des „i“.
var nachweis: bool = false:
	set(wert):
		nachweis = wert
		_zeichen.queue_redraw()

## Wahr: das Zeichen ist „!“ statt „i“ (Dispo-Band, KO6).
var warnung: bool = false:
	set(wert):
		warnung = wert
		_zeichen.queue_redraw()

var _zeichen: Control
var _label: Label
var _farbe: Color = Color.WHITE


## [param farbe] ist die Farbe von Zeichen und Text, [param luecke] der Abstand dazwischen in dp, [param groesse] die
## Schriftgröße (0: die des Themes).
func _init(farbe: Color, luecke: float, groesse: int = 0) -> void:
	_farbe = farbe
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", int(luecke))
	_zeichen = Control.new()
	_zeichen.name = "Zeichen"
	_zeichen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zeichen.custom_minimum_size = Vector2(ZEICHEN, ZEICHEN)
	_zeichen.draw.connect(_zeichnen)
	add_child(_zeichen)
	_label = Label.new()
	_label.name = "Text"
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label.add_theme_color_override(&"font_color", farbe)
	if groesse > 0:
		_label.add_theme_font_size_override(&"font_size", groesse)
	add_child(_label)


## Setzt den Wortlaut; leer blendet die Zeile ohne Lücke aus.
func text_setzen(text: String) -> void:
	_label.text = text
	visible = not text.is_empty()


## Der gezeigte Wortlaut; leer, wenn die Zeile fehlt.
func text() -> String:
	return _label.text if visible else ""


# Kreis mit „i“ oder „!“, mittig zur ersten Textzeile.
func _zeichnen() -> void:
	var zeile: float = _label.get_theme_font(&"font").get_height(_label.get_theme_font_size(&"font_size"))
	var m := Vector2(ZEICHEN / 2.0, maxf(zeile, ZEICHEN) / 2.0)
	if nachweis:
		var r: float = ZEICHEN / 2.0
		_zeichen.draw_polyline(PackedVector2Array([m + Vector2(-r, 0.0), m + Vector2(-r * 0.35, 0.0),
				m + Vector2(-r * 0.1, r * 0.6), m + Vector2(r * 0.2, -r * 0.6), m + Vector2(r * 0.4, 0.0), m + Vector2(r, 0.0)]),
				_farbe, STRICH, true)
		return
	_zeichen.draw_arc(m, (ZEICHEN - STRICH) / 2.0, 0.0, TAU, 32, _farbe, STRICH, true)
	# „!“ ist das umgedrehte „i“.
	var ab: float = -1.0 if warnung else 1.0
	_zeichen.draw_line(m + Vector2(0.0, -ZEICHEN * 0.06 * ab), m + Vector2(0.0, ZEICHEN * 0.25 * ab), _farbe, STRICH, true)
	_zeichen.draw_circle(m + Vector2(0.0, -ZEICHEN * 0.22 * ab), STRICH * 0.7, _farbe)
