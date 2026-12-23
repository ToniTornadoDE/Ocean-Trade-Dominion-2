## Listeneintrag mit Name und Unterzeile (UX `interaction-patterns.md` E1; „nicht gedeckt“ L3; `design/ux/investieren.md`,
## Component Inventory: Kauf-Eintrag und Linien-Eintrag).
##
## Ein [Button] ohne eigenen Text mit zwei Zeilen darin: So lässt sich der Name dimmen, ohne dass die Unterzeile
## („fehlen N“) schlechter lesbar wird. Der Eintrag wächst mit umbrechenden Namen; der Screenreader liest beide Zeilen.
class_name EoZweiZeilenEintrag
extends Button

## Deckkraft des Namens, wenn die Kasse den Preis nicht deckt (IV5, „Name 40 %“).
const GEDIMMT_ALPHA: float = 0.4

## Maße der Kerbe nach einem Kauf in dp (UX `investieren.md`, „16 × 10 dp“) und ihr Abstand zur Unterzeile.
const KERBE: Vector2 = Vector2(16.0, 10.0)
const KERBE_ABSTAND: float = 6.0
## Strichstärke der Kerbe in dp.
const KERBE_STRICH: float = 2.0

var _spalte: VBoxContainer
var _name: Label
var _unter: Label
var _min_h: float
# Zitierte Engpass-Raute links neben dem Namen; `null` ohne.
var _marke: KarteWerte = null
var _kerbe: bool = false
# Aussehen als Listeneintrag ([method listenform_setzen]); `null`: zentrierter Knopf.
var _liste: EoFeldWerte = null
var _pfeil: String = ""
var _linie: Color = Color.WHITE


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
	_spalte.sort_children.connect(queue_redraw)


## Setzt [param titel] und [param unterzeile]; [param gedimmt] dimmt nur den Namen.
func setzen(titel: String, unterzeile: String, gedimmt: bool = false) -> void:
	_name.text = titel
	_name.modulate.a = GEDIMMT_ALPHA if gedimmt else 1.0
	_unter.text = unterzeile
	accessibility_name = "%s, %s" % [titel, unterzeile] if unterzeile != "" else titel
	_unter.visible = _liste == null or unterzeile != ""


## Stellt den Eintrag als Listeneintrag dar (Muster E1; UX `brennpunkt.md`): Text links mit Einzug für die Raute,
## [param pfeil] rechts, darunter eine Trennlinie in [param linie]; kein Knopfgrund. [param einzug] in dp ersetzt den
## Einzug links, wenn die Liste keine Raute kennt; unter 0 gilt der aus [param werte].
func listenform_setzen(werte: EoFeldWerte, pfeil: String, linie: Color, einzug: float = -1.0) -> void:
	_liste = werte
	_pfeil = pfeil
	_linie = Color(linie, werte.trennlinie_alpha)
	for zustand: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled", &"focus"]:
		add_theme_stylebox_override(zustand, StyleBoxEmpty.new())
	_spalte.offset_left = werte.einzug if einzug < 0.0 else einzug
	_spalte.offset_right = -werte.einzug
	for l: Label in [_name, _unter]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_unter.visible = _unter.text != ""
	queue_redraw()


## Setzt Farbe [param farbe] für Name und Pfeil sowie Größe [param unter_groesse] und Farbe [param unter_farbe] der
## Unterzeile (heller Grund des Abrechnungsbogens).
func schrift_setzen(farbe: Color, unter_groesse: int, unter_farbe: Color) -> void:
	_name.add_theme_color_override(&"font_color", farbe)
	_unter.add_theme_font_size_override(&"font_size", unter_groesse)
	_unter.add_theme_color_override(&"font_color", unter_farbe)
	queue_redraw()


## Setzt die Mindesthöhe [param h] in dp.
func mindesthoehe_setzen(h: float) -> void:
	_min_h = h
	_hoehe_anpassen()


## Zitiert die Engpass-Raute der Karte links neben dem Namen (Verweis-Eintrag, UX `investieren.md`) mit Form, Größe und
## Farbe aus [param werte].
func marke_setzen(werte: KarteWerte) -> void:
	_marke = werte
	queue_redraw()


## Zeigt die V-Kerbe vor der Unterzeile in deren Farbe (Muster B4: gekauft).
func kerbe_setzen(an: bool) -> void:
	_kerbe = an
	if _liste != null:
		var stil := StyleBoxEmpty.new()
		stil.content_margin_left = KERBE.x + KERBE_ABSTAND if an else 0.0
		_unter.add_theme_stylebox_override(&"normal", stil)
	queue_redraw()


## Zeichnet die V-Kerbe auf [param ziel] mit der linken oberen Ecke [param o] in [param farbe].
static func kerbe_zeichnen(ziel: CanvasItem, o: Vector2, farbe: Color) -> void:
	var viertel: float = KERBE.x / 4.0
	ziel.draw_polyline(PackedVector2Array([o, o + Vector2(viertel, 0.0), o + Vector2(2.0 * viertel, KERBE.y),
			o + Vector2(3.0 * viertel, 0.0), o + Vector2(KERBE.x, 0.0)]), farbe, KERBE_STRICH, true)


## Wahr, wenn der Eintrag die Kerbe trägt.
func hat_kerbe() -> bool:
	return _kerbe


## Mitte der Raute im Eintrag; ohne Raute [constant Vector2.INF].
func marke_mitte() -> Vector2:
	if _marke == null:
		return Vector2.INF
	if _liste != null:
		return Vector2(_liste.marke * 0.5, size.y * 0.5)
	return Vector2(_marke.marke_mass, _name.position.y + _name.size.y * 0.5)


func _draw() -> void:
	if _kerbe and not _unter.text.is_empty():
		var z: Rect2 = _unter.get_character_bounds(0)
		var o: Vector2 = _spalte.position + _unter.position + Vector2(z.position.x - KERBE_ABSTAND - KERBE.x,
				z.get_center().y - KERBE.y / 2.0)
		kerbe_zeichnen(self, o, _unter.get_theme_color(&"font_color"))
	if _liste != null:
		_liste_zeichnen()
		return
	if _marke == null:
		return
	var punkte: PackedVector2Array = EbeneEngpass.umriss(marke_mitte(), Vector2.UP, _marke.marke_mass, _marke.marke_kerbe)
	punkte.remove_at(punkte.size() - 1)
	draw_colored_polygon(punkte, _marke.zinnober)


# Pfeil, Trennlinie und Raute des Listeneintrags.
func _liste_zeichnen() -> void:
	draw_line(Vector2(0.0, size.y - _liste.trennlinie * 0.5), Vector2(size.x, size.y - _liste.trennlinie * 0.5), _linie,
			_liste.trennlinie)
	var schrift: Font = _name.get_theme_font(&"font")
	var groesse: int = _name.get_theme_font_size(&"font_size")
	var b: float = schrift.get_string_size(_pfeil, HORIZONTAL_ALIGNMENT_LEFT, -1.0, groesse).x
	var y: float = (size.y + schrift.get_ascent(groesse) - schrift.get_descent(groesse)) * 0.5
	draw_string(schrift, Vector2(size.x - b, y), _pfeil, HORIZONTAL_ALIGNMENT_LEFT, -1.0, groesse,
			_name.get_theme_color(&"font_color"))
	if _marke != null:
		EoUmriss.raute(self, marke_mitte(), _liste, _marke)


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
