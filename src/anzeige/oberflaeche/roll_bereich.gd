## Scrollender Teil eines Blatts (GDD Entscheidungs-Oberfläche, „Aufbau jeder Oberfläche“; Formeln `sheet_oben`,
## `daumen_oben`; UX `kontor.md` KO-1, `panels.md` PN-3 und PN-4).
##
## Ein Blatt ist eine Spalte aus festen Teilen (Titel, Felder, Knopfzeile) und einem [RollBereich] als direktem Kind. Hat
## es Kopf und Liste als zwei Bereiche, bekommt nur der Kopf [member platz]; die Liste folgt allein aus [member deckel],
## sonst rechnen beide mit der Höhe des anderen. Der Bereich ist so hoch wie sein Inhalt, solange das Blatt damit in [member platz] passt; sonst nimmt er die
## Höhe, die die festen Teile übrig lassen, und scrollt. Die [Oberflaeche] setzt [member platz] und [member deckel] beim
## Öffnen und bei jedem neuen Bild.
class_name RollBereich
extends ScrollContainer

## Größte Höhe der ganzen Spalte in dp; unendlich ohne Vorgabe.
var platz: float = INF:
	set(wert):
		platz = wert
		_anpassen()
## Größte Höhe des Bereichs selbst in dp (Liste ab `daumen_oben`); unendlich ohne Vorgabe.
var deckel: float = INF:
	set(wert):
		deckel = wert
		_anpassen()

## Höhe in dp, die der Bereich auch ohne Platz behält (Lesezeilen im Kopf, GDD `kopf_min`); das Blatt wächst dann über
## [member platz] hinaus.
var mindest: float = 0.0:
	set(wert):
		mindest = wert
		_anpassen()

## Liefert `func(n: int) -> String` den Hinweis „scrollt · N weitere“ (`panels.md` PN-4); ohne ihn zeigt der Bereich keinen.
var rest_text: Callable = Callable()

var _inhalt: VBoxContainer
var _hinweis: Hinweis = null
var _spalte: Control = null


## [param abstand]: Abstand der Zeilen in dp; unter 0 gilt der des Themes.
func _init(abstand: int = -1) -> void:
	name = "Rolle"
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inhalt = VBoxContainer.new()
	_inhalt.name = "Inhalt"
	_inhalt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inhalt.mouse_filter = Control.MOUSE_FILTER_PASS
	if abstand >= 0:
		_inhalt.add_theme_constant_override(&"separation", abstand)
	add_child(_inhalt)
	_inhalt.minimum_size_changed.connect(_anpassen)
	_inhalt.child_entered_tree.connect(_ziehen_durchreichen)


## Spalte, in die der scrollende Inhalt kommt.
func inhalt() -> VBoxContainer:
	return _inhalt


## Der Bereich des Blatts [param blatt]; `null`, wenn es nicht scrollt.
static func in_blatt(blatt: Node) -> RollBereich:
	for kind: Node in blatt.get_children():
		if kind is RollBereich:
			return kind
	return null


## Schaltet den Hinweis am unteren Rand ein: [param text] `func(n: int) -> String`, [param groesse] der Schrift,
## [param farbe] der Schrift, [param grund] des Blatts für den Verlauf darunter.
func hinweis_setzen(text: Callable, groesse: int, farbe: Color, grund: Color) -> void:
	rest_text = text
	if _hinweis == null:
		_hinweis = Hinweis.new()
		add_child(_hinweis)
		draw.connect(_hinweis.queue_redraw)
		get_v_scroll_bar().value_changed.connect(func(_w: float) -> void: _hinweis.queue_redraw())
		_inhalt.resized.connect(_hinweis.queue_redraw)
		resized.connect(_hinweis.queue_redraw)
	_hinweis.groesse = groesse
	_hinweis.farbe = farbe
	_hinweis.grund = grund
	_hinweis.queue_redraw()


## Zahl der Einträge, die unter dem sichtbaren Teil noch ganz oder zum Teil fehlen.
func verdeckte() -> int:
	var n: int = 0
	for kind: Node in _inhalt.get_children():
		var c := kind as Control
		if c != null and c.visible and c.position.y + c.size.y - float(scroll_vertical) > size.y + 1.0:
			n += 1
	return n


## Text des Hinweises im jetzigen Stand; leer ohne Hinweis oder am Ende der Liste.
func hinweis_text() -> String:
	var n: int = verdeckte()
	return String(rest_text.call(n)) if n > 0 and rest_text.is_valid() else ""


# Zeichnet den Hinweis über den Einträgen. Ein [Node2D], weil der ScrollContainer jedes Control mitscrollt.
class Hinweis extends Node2D:
	# Abstand zum Scrollbalken in dp.
	const ABSTAND: float = 4.0

	var groesse: int = 0
	var farbe: Color = Color.WHITE
	var grund: Color = Color.BLACK

	func _draw() -> void:
		var rolle := get_parent() as RollBereich
		var text: String = rolle.hinweis_text()
		if text.is_empty():
			return
		var schrift: Font = rolle.get_theme_default_font()
		var h: float = schrift.get_height(groesse)
		var y: float = rolle.size.y - h
		var b: float = rolle.size.x
		var leer := Color(grund, 0.0)
		draw_polygon(PackedVector2Array([Vector2(0.0, y - h / 2.0), Vector2(b, y - h / 2.0), Vector2(b, y), Vector2(0.0, y)]),
				PackedColorArray([leer, leer, grund, grund]))
		draw_rect(Rect2(0.0, y, b, h), grund)
		var leiste: VScrollBar = rolle.get_v_scroll_bar()
		var frei: float = b - (leiste.size.x + ABSTAND if leiste.visible else 0.0)
		draw_string(schrift, Vector2(0.0, y + schrift.get_ascent(groesse)), text, HORIZONTAL_ALIGNMENT_RIGHT, frei, groesse,
				farbe)


func _notification(was: int) -> void:
	if was == NOTIFICATION_PARENTED:
		_spalte = get_parent() as Control
		if _spalte != null:
			_spalte.minimum_size_changed.connect(_anpassen)
			_anpassen()
	elif was == NOTIFICATION_UNPARENTED and _spalte != null:
		_spalte.minimum_size_changed.disconnect(_anpassen)
		_spalte = null


# Ein Eintrag fängt den Finger; das Ziehen muss trotzdem beim Bereich ankommen.
func _ziehen_durchreichen(kind: Node) -> void:
	if kind is Control and (kind as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
		(kind as Control).mouse_filter = Control.MOUSE_FILTER_PASS


func _anpassen() -> void:
	if _spalte == null or _inhalt == null:
		return
	var fest: float = _spalte.get_combined_minimum_size().y - get_combined_minimum_size().y
	var hoehe: float = minf(_inhalt.get_combined_minimum_size().y, maxf(minf(deckel, platz - fest), mindest))
	if not is_equal_approx(custom_minimum_size.y, hoehe):
		custom_minimum_size.y = hoehe
