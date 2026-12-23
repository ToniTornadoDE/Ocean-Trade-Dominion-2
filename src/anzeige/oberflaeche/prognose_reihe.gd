## Zeile 2 eines Maßnahmen-Felds (UX `design/ux/brennpunkt.md`, „Prognose-Zeile“; GDD Entscheidungs-Oberfläche Regel 16):
## links das Prognose-Muster oder die Kerbe von „Maßnahme gesetzt“, rechts die Wörter. Das Zeichen ist Dekoration, der
## Text trägt die Bedeutung (Prognose AC-43).
class_name EoPrognoseReihe
extends HBoxContainer

## Zeichen links neben dem Text. [constant LEER] hält den Platz frei („kaum Wirkung“), [constant OHNE] nicht.
enum Zeichen { OHNE, LEER, PLUS, MINUS, PUNKTE, KERBE }

var _werte: EoFeldWerte
var _farben: ErgebniskarteWerte
var _feld: Control
var _text: RichTextLabel
var _zeichen: Zeichen = Zeichen.OHNE
var _gezeigt: Array = []


## [param werte]: Maße und Muster. [param farben]: Schriftfarben und kleine Schriftgröße; `null` nimmt das Theme.
func _init(werte: EoFeldWerte, farben: ErgebniskarteWerte) -> void:
	_werte = werte
	_farben = farben
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", int(werte.muster_abstand))
	_feld = Control.new()
	_feld.name = "Zeichen"
	_feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_feld.visible = false
	_feld.draw.connect(_zeichnen)
	add_child(_feld)
	_text = RichTextLabel.new()
	_text.name = "Text"
	_text.fit_content = true
	_text.scroll_active = false
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if farben != null:
		_text.add_theme_font_size_override(&"normal_font_size", farben.groesse_klein)
	add_child(_text)


func _ready() -> void:
	custom_minimum_size.y = _zeilen_h()
	_feld.custom_minimum_size.y = _zeilen_h()


## Zeigt den Inhalt [param i] der Prognose: Muster und Wörter, „ · vorläufig“ leise am Ende; vor dem ersten Messpunkt
## „wird gerechnet“ leise neben einer punktierten Linie; „keine Prognose“ leise ohne Muster.
func prognose_zeigen(i: PrognoseZeile.Inhalt) -> void:
	if i.muster:
		var z: Zeichen = Zeichen.LEER
		if i.stufe_idx != 0:
			z = Zeichen.PLUS if i.stufe_idx > 0 else Zeichen.MINUS
		_setzen(z, i.text.trim_suffix(i.zusatz), i.zusatz, false)
	else:
		_setzen(Zeichen.PUNKTE if i.rechnet and i.text != "" else Zeichen.OHNE, i.text, "", true)


## Zeigt [param satz] ohne Zeichen; [param leise] in Knochen-Zwei (Grund einer Sperre), sonst Knochenweiß (Ablehnung).
func satz_zeigen(satz: String, leise: bool) -> void:
	_setzen(Zeichen.OHNE, satz, "", leise)


## Zeigt [param satz] leise neben der Kerbe („Maßnahme gesetzt“, Muster B4).
func kerbe_zeigen(satz: String) -> void:
	_setzen(Zeichen.KERBE, satz, "", true)


## Der gezeigte Text, wie ihn der Screenreader liest.
func text() -> String:
	return _text.get_parsed_text()


## Das gezeigte Zeichen.
func zeichen() -> Zeichen:
	return _zeichen


func _setzen(z: Zeichen, haupt: String, zusatz: String, leise: bool) -> void:
	var neu: Array = [z, haupt, zusatz, leise]
	if neu == _gezeigt:
		return
	_gezeigt = neu
	_zeichen = z
	_feld.visible = z != Zeichen.OHNE
	_feld.custom_minimum_size.x = EoZweiZeilenEintrag.KERBE.x if z == Zeichen.KERBE else _werte.muster_b
	_feld.queue_redraw()
	_text.clear()
	_text.push_color(_farbe(leise))
	_text.add_text(haupt)
	_text.pop()
	if zusatz != "":
		_text.push_color(_farbe(true))
		_text.add_text(zusatz)
		_text.pop()


func _farbe(leise: bool) -> Color:
	if _farben == null:
		return Color.WHITE
	return _farben.schrift_leise if leise else _farben.schrift


func _zeilen_h() -> float:
	return _text.get_theme_font(&"normal_font").get_height(_text.get_theme_font_size(&"normal_font_size"))


# Muster beziehungsweise Kerbe, mittig zur ersten Textzeile.
func _zeichnen() -> void:
	var y: float = _zeilen_h() * 0.5
	match _zeichen:
		Zeichen.PLUS:
			_muster(_werte.muster_plus, _werte.muster_h, _werte.messing, y)
		Zeichen.MINUS:
			_muster(_werte.muster_minus, _werte.muster_h, _werte.messing, y)
		Zeichen.PUNKTE:
			_muster(_werte.muster_punkt, _werte.punkt_h, _farbe(true), y)
		Zeichen.KERBE:
			EoZweiZeilenEintrag.kerbe_zeichnen(_feld, Vector2(0.0, y - EoZweiZeilenEintrag.KERBE.y * 0.5), _farbe(true))


func _muster(m: PackedFloat32Array, dicke: float, farbe: Color, y: float) -> void:
	var linie := PackedVector2Array([Vector2(0.0, y), Vector2(_werte.muster_b, y)])
	for teil: PackedVector2Array in EbeneBahnen.striche(linie, m):
		if teil.size() >= 2:
			_feld.draw_line(teil[0], teil[-1], farbe, dicke, true)
