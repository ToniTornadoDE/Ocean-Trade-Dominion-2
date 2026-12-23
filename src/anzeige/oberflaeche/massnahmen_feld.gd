## Maßnahmen-Feld (UX `design/ux/brennpunkt.md`, Muster „Feld“, E3; Entscheidungen L1, K4, K6): Name, darunter die
## Prognose-Zeile, der Grund einer Sperre oder „Maßnahme gesetzt“. Umriss 1,5 dp, gewählt 3 dp in Knochenweiß, keine
## Füllung. Die Tippfläche ist `zeile_h` hoch, der gezeichnete Umriss um den Abstand zum nächsten Feld niedriger.
class_name EoMassnahmenFeld
extends Button

var _werte: EoFeldWerte
var _farben: ErgebniskarteWerte
var _name: Label
var _reihe: EoPrognoseReihe
var _spalte: VBoxContainer


## [param werte]: Maße und Muster. [param farben]: Schriftfarben und -größen; `null` nimmt das Theme.
func _init(werte: EoFeldWerte, farben: ErgebniskarteWerte) -> void:
	_werte = werte
	_farben = farben
	# Der gedrückte Stand zeigt die Wahl; ohne `toggle_mode` verwirft der Button ihn.
	toggle_mode = true
	for zustand: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled", &"focus"]:
		add_theme_stylebox_override(zustand, StyleBoxEmpty.new())
	_spalte = VBoxContainer.new()
	_spalte.name = "Zeilen"
	_spalte.alignment = BoxContainer.ALIGNMENT_CENTER
	_spalte.add_theme_constant_override(&"separation", 0)
	_spalte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spalte.set_anchors_preset(Control.PRESET_FULL_RECT)
	_spalte.offset_left = werte.innenrand
	_spalte.offset_right = -werte.innenrand
	_spalte.offset_bottom = -werte.feld_luecke
	add_child(_spalte)
	_name = Label.new()
	_name.name = "Name"
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if farben != null:
		_name.add_theme_font_size_override(&"font_size", farben.groesse_satz)
		_name.add_theme_color_override(&"font_color", farben.schrift)
	_spalte.add_child(_name)
	_reihe = EoPrognoseReihe.new(werte, farben)
	_reihe.name = "Zeile2"
	_spalte.add_child(_reihe)


## Setzt den Namen; [param gedimmt] nimmt ihn auf 40 % (K6), die zweite Zeile bleibt voll lesbar.
func name_setzen(wert: String, gedimmt: bool) -> void:
	_name.text = wert
	_name.modulate.a = _werte.gesperrt_alpha if gedimmt else 1.0


## Die zweite Zeile.
func zeile2() -> EoPrognoseReihe:
	return _reihe


## Beide Zeilen, durch Zeilenumbruch getrennt; ohne zweite Zeile nur der Name. Gibt sie zugleich dem Screenreader.
func inhalt_text() -> String:
	var t: String = _reihe.text()
	return _name.text + ("\n" + t if t != "" else "")


## Schließt ein Bild ab: Wahl [param gewaehlt], Sperre [param gesperrt] und Vorlesetext.
func zustand_setzen(gewaehlt: bool, gesperrt: bool) -> void:
	disabled = gesperrt
	set_pressed_no_signal(gewaehlt)
	accessibility_name = inhalt_text().replace("\n", ", ")
	queue_redraw()


## Feldhöhe [param h] in dp samt Abstand zum nächsten Feld.
func hoehe_setzen(h: float) -> void:
	custom_minimum_size.y = h


func _draw() -> void:
	var gewaehlt: bool = button_pressed
	var farbe: Color = Color.WHITE
	if _farben != null:
		farbe = _farben.schrift if gewaehlt else _farben.schrift_leise
	EoUmriss.zeichnen(self, Rect2(Vector2.ZERO, size - Vector2(0.0, _werte.feld_luecke)), _werte.feld_radius,
			_werte.umriss_gewaehlt if gewaehlt else _werte.umriss, farbe)
