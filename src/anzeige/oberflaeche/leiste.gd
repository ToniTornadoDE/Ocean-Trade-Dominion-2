## Leiste der Entscheidungs-Oberfläche mit drei Pillen gleicher Breite (EO Story 001; GDD Regel 2, AC-9).
##
## Von links: Brennpunkte, Kontor, Nah beziehungsweise Welt. Die Leiste hält nur Darstellungszustand (Ziel des nächsten
## Nah/Welt-Tipps) und meldet Tipps als Signale; was ein Tipp öffnet oder ruft, entscheidet die [Oberflaeche]. Alle Wortlaute
## kommen über Sprachschlüssel mit Präfix `eo_` (TR-oberflaeche-012). Das Band reicht bis zum Bildrand (`leiste_gesamt`), die Pillen
## liegen mittig in `leiste_h` und damit über der Safe Area unten; Maße und Farben kommen aus [OberflaecheMasse].
class_name Leiste
extends Container

## Schlüssel „{n} Brennpunkte“ bei offenen Brennpunkten; `{n}` wird durch die Zahl ersetzt.
const TEXT_BRENNPUNKTE_N: StringName = &"eo_leiste_brennpunkte_n"
## Schlüssel „Brennpunkte“ ohne offene Brennpunkte.
const TEXT_BRENNPUNKTE: StringName = &"eo_leiste_brennpunkte"
## Schlüssel „Kontor“.
const TEXT_KONTOR: StringName = &"eo_leiste_kontor"
## Schlüssel „Nah“.
const TEXT_NAH: StringName = &"eo_leiste_nah"
## Schlüssel „Welt“.
const TEXT_WELT: StringName = &"eo_leiste_welt"
## Theme-Variante der Pille als Primärknopf (Knochenweiß-Fläche, Art Bible UI-Palette).
const STIL_PRIMAER: StringName = &"EoPillePrimaer"
## Theme-Variante der Pille als Umriss.
const STIL_UMRISS: StringName = &"EoPilleUmriss"

## Tipp auf die Pille Brennpunkte.
signal brennpunkte_getippt
## Tipp auf die Pille Kontor.
signal kontor_getippt
## Tipp auf Nah/Welt; [param nah] ist das Ziel dieses Tipps (wahr: Nah, falsch: Welt).
signal ausschnitt_getippt(nah: bool)

@onready var _brennpunkte: Button = $Brennpunkte
@onready var _kontor: Button = $Kontor
@onready var _ausschnitt: Button = $Ausschnitt

var _texte: Callable = Callable()
var _naechster_nah: bool = true
var _offen: int = 0
var _masse: OberflaecheMasse = null
var _safe_u: float = 0.0


func _ready() -> void:
	_brennpunkte.pressed.connect(func() -> void: brennpunkte_getippt.emit())
	_kontor.pressed.connect(func() -> void: kontor_getippt.emit())
	_ausschnitt.pressed.connect(_ausschnitt_getippt)
	for p: Button in pillen():
		p.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hoehe_setzen()


func _notification(was: int) -> void:
	if was == NOTIFICATION_SORT_CHILDREN:
		_anordnen()


func _draw() -> void:
	if _masse == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), _masse.leiste_grund)
	draw_rect(Rect2(0.0, 0.0, size.x, _masse.leiste_kante), _masse.leiste_kante_farbe)


## Setzt Maße und Farben der Leiste; ohne Aufruf stehen drei gleich breite Pillen in der Höhe ihres Texts ohne Band.
func masse_setzen(masse: OberflaecheMasse) -> void:
	_masse = masse
	for p: Button in pillen():
		p.add_theme_font_size_override(&"font_size", int(_masse.pille_schrift))
	_hoehe_setzen()
	_zeichnen()
	queue_redraw()


## Setzt die Safe Area unten in dp; das Band wächst um sie, die Pillen bleiben darüber (GDD `leiste_gesamt`).
func safe_u_setzen(safe_u: float) -> void:
	if is_equal_approx(safe_u, _safe_u):
		return
	_safe_u = safe_u
	_hoehe_setzen()


## Setzt die Textquelle `func(schluessel: StringName) -> String` und zeichnet die Wortlaute neu.
func texte_setzen(texte: Callable) -> void:
	_texte = texte
	_zeichnen()


## Zeichnet die Pille Brennpunkte für [param offen] Brennpunkte ohne gesetzte Maßnahme: bei mehr als 0 als Primärknopf mit
## „N Brennpunkte“, sonst als Umriss mit „Brennpunkte“.
func offene_setzen(offen: int) -> void:
	if offen == _offen:
		return
	_offen = offen
	_zeichnen()


## Die angezeigte Zahl offener Brennpunkte.
func offene() -> int:
	return _offen


## Wahr, wenn der nächste Tipp auf Nah/Welt die Nahsicht ruft (der Knopf zeigt „Nah“).
func naechster_nah() -> bool:
	return _naechster_nah


## Die drei Pillen von links nach rechts.
func pillen() -> Array[Button]:
	return [_brennpunkte, _kontor, _ausschnitt]


func _ausschnitt_getippt() -> void:
	var nah: bool = _naechster_nah
	_naechster_nah = not nah
	_zeichnen()
	ausschnitt_getippt.emit(nah)


func _hoehe_setzen() -> void:
	custom_minimum_size.y = _masse.leiste_gesamt(_safe_u) if _masse != null else _pillen_hoehe() + _safe_u


func _pillen_hoehe() -> float:
	return _masse.pille_h if _masse != null else _kontor.get_combined_minimum_size().y


# Pillen von links mit den Breiten aus [method OberflaecheMasse.pillen_breiten], senkrecht mittig in `leiste_h`.
func _anordnen() -> void:
	var hoehe: float = _pillen_hoehe()
	var x: float = 0.0
	var y: float = 0.0
	var luecke: float = 0.0
	var breiten: PackedFloat64Array = PackedFloat64Array([size.x / 3.0, size.x / 3.0, size.x / 3.0])
	if _masse != null:
		x = _masse.rand_ui
		y = (_masse.leiste_h - hoehe) / 2.0
		luecke = _masse.luecke
		var text_b: float = _brennpunkte.get_theme_font(&"font").get_string_size(_brennpunkte.text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, int(_masse.pille_schrift)).x
		breiten = _masse.pillen_breiten(size.x, ceilf(text_b))
	var alle: Array[Button] = pillen()
	for i: int in alle.size():
		fit_child_in_rect(alle[i], Rect2(x, y, breiten[i], hoehe))
		x += breiten[i] + luecke


# Aussehen von [param pille]: gefüllt in Knochenweiß oder Umriss; gedrückt trägt jede die Druckfläche (UX R3).
func _stil_setzen(pille: Button, voll: bool) -> void:
	if _masse == null:
		return
	var ruhe: StyleBoxFlat = _kasten(_masse.pille_voll if voll else Color(_masse.pille_voll, 0.0))
	if not voll:
		ruhe.border_color = _masse.pille_umriss
		ruhe.set_border_width_all(int(_masse.pille_kante))
	var schrift: Color = _masse.pille_voll_schrift if voll else _masse.pille_umriss_schrift
	for zustand: StringName in [&"normal", &"hover"]:
		pille.add_theme_stylebox_override(zustand, ruhe)
	for zustand: StringName in [&"pressed", &"hover_pressed"]:
		pille.add_theme_stylebox_override(zustand, _kasten(_masse.pille_druck))
	for farbe: StringName in [&"font_color", &"font_hover_color", &"font_focus_color"]:
		pille.add_theme_color_override(farbe, schrift)
	for farbe: StringName in [&"font_pressed_color", &"font_hover_pressed_color"]:
		pille.add_theme_color_override(farbe, _masse.pille_voll_schrift)


func _kasten(flaeche: Color) -> StyleBoxFlat:
	var k: StyleBoxFlat = StyleBoxFlat.new()
	k.bg_color = flaeche
	k.set_corner_radius_all(int(_masse.pille_radius))
	k.content_margin_left = _masse.pille_innenrand
	k.content_margin_right = _masse.pille_innenrand
	return k


func _zeichnen() -> void:
	if not is_node_ready() or not _texte.is_valid():
		return
	if _offen > 0:
		_brennpunkte.text = (_texte.call(TEXT_BRENNPUNKTE_N) as String).format({"n": _offen})
		_brennpunkte.theme_type_variation = STIL_PRIMAER
	else:
		_brennpunkte.text = _texte.call(TEXT_BRENNPUNKTE) as String
		_brennpunkte.theme_type_variation = STIL_UMRISS
	_kontor.text = _texte.call(TEXT_KONTOR) as String
	_ausschnitt.text = _texte.call(TEXT_NAH if _naechster_nah else TEXT_WELT) as String
	_stil_setzen(_brennpunkte, _offen > 0)
	_stil_setzen(_kontor, false)
	_stil_setzen(_ausschnitt, false)
	queue_sort()
