## Zielzeile (einstieg/026; GDD Einstieg Regel 16; UX-Spec `einstieg.md`, Wireframe 10; Muster L9): die eingeklappte
## [Zielkarte] mit Kurzname, Stand und „›“. Die ganze Fläche ist ein Knopf. Sie bleibt einzeilig und ohne Auslassungspunkte:
## Reicht die Breite nicht, entfällt der Stand, danach wird die Schrift kleiner. Ort und Größe setzt die [Zielkarte].
class_name Zielzeile
extends Button

var _werte: ZielkarteWerte
var _karte: TextkarteWerte
var _name: Label
var _stand: Label
var _stand_text: String = ""
var _faktor: float = 1.0


## Baut die Zeile. Einmal rufen, vor [method zeigen].
func einrichten(werte: ZielkarteWerte, karte: TextkarteWerte) -> void:
	_werte = werte
	_karte = karte
	focus_mode = Control.FOCUS_NONE
	var leer: StyleBoxEmpty = StyleBoxEmpty.new()
	for stil: StringName in [&"normal", &"hover", &"disabled", &"focus"]:
		add_theme_stylebox_override(stil, leer)
	var druck: StyleBoxFlat = StyleBoxFlat.new()
	druck.bg_color = Color(werte.zeile_druck, werte.zeile_druck_deckkraft)
	druck.set_corner_radius_all(int(karte.radius))
	add_theme_stylebox_override(&"pressed", druck)
	_name = _label("Kurzname", HORIZONTAL_ALIGNMENT_LEFT)
	_stand = _label("Stand", HORIZONTAL_ALIGNMENT_RIGHT)
	resized.connect(_anordnen)


## Zeigt [param zeile] links und [param stand] rechts.
func zeigen(zeile: String, stand: String) -> void:
	_name.text = zeile
	_stand_text = stand
	accessibility_name = zeile if stand == "" else "%s, %s" % [zeile, stand]
	_anordnen()


## Setzt die Textgröße als Faktor.
func schrift_setzen(faktor: float) -> void:
	_faktor = faktor
	_anordnen()


func _anordnen() -> void:
	if _werte == null or size.x <= 0.0:
		return
	var platz: float = size.x - 2.0 * _karte.innenrand
	var schrift: Font = _name.get_theme_font(&"font")
	var groesse: int = roundi(_karte.groesse_text * _faktor)
	var pfeil: String = _werte.zeile_pfeil
	_stand.text = pfeil if _stand_text == "" else "%s %s" % [_stand_text, pfeil]
	if _breite(schrift, groesse) > platz:
		_stand.text = pfeil
	while groesse > 1 and _breite(schrift, groesse) > platz:
		groesse -= 1
	for l: Label in [_name, _stand]:
		l.add_theme_font_size_override(&"font_size", groesse)
		l.position = Vector2(_karte.innenrand, 0.0)
		l.size = Vector2(platz, size.y)


# Breite beider Teile samt Luft dazwischen.
func _breite(schrift: Font, groesse: int) -> float:
	return schrift.get_string_size(_name.text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x + _werte.zeile_luft \
			+ schrift.get_string_size(_stand.text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x


func _label(knoten: String, seite: HorizontalAlignment) -> Label:
	var l: Label = Label.new()
	l.name = knoten
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = seite
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override(&"font_color", _karte.schrift)
	add_child(l)
	return l
