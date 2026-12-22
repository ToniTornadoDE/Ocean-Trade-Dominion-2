## Meldebildschirm nach „Laden gescheitert“, L4 bis L7 (einstieg/011; GDD Einstieg Regel 2; UX-Spec `einstieg.md`,
## Wireframe 7, EI-UX-AC-23).
##
## Sheet am unteren Rand über dem Ladebildschirm-Grund mit Schriftzug, ohne Griff: Nur die Knöpfe führen weg. Titel, Grund und
## Satz kommen je Code aus [MeldebildschirmWerte], die Knöpfe aus der [Verteilung]. Der Export liegt als Eintrag direkt auf
## der Knopfzeile; beide stehen fest über der Safe Area, bei Platzmangel scrollt nur der Kopf. Der Bildschirm entscheidet
## nichts und ruft keinen Dienst: Jeder Tipp geht als [signal knopf_getippt] hinaus.
class_name Meldebildschirm
extends Control

## Der Spieler tippte [param knopf]: `&"export"`, `&"rohexport"`, `&"neue_welt"` oder `&"neu_laden"`.
signal knopf_getippt(knopf: StringName)

## Knöpfe, die als Eintrag über der Knopfzeile stehen.
const EINTRAEGE: Array[StringName] = [&"export", &"rohexport"]
## Knöpfe der Knopfzeile von links nach rechts.
const KNOPFZEILE: Array[StringName] = [&"neue_welt", &"neu_laden"]

var _werte: MeldebildschirmWerte = null
var _sheet: Panel = null
var _rolle: ScrollContainer = null
var _kopf: Control = null
var _titel: Label = null
var _grund: Label = null
var _satz: Label = null
var _knoepfe: Dictionary[StringName, Button] = {}
var _safe_o: float = 0.0
var _safe_u: float = 0.0
var _fahrt: Tween = null
# Weg nach unten in dp, den das Sheet in der Einfahrt noch vor sich hat.
var _versatz: float = 0.0


## Baut Grund, Schriftzug und leeres Sheet. Einmal rufen, vor [method zeigen].
func einrichten(werte: MeldebildschirmWerte, lade_werte: LadebildschirmWerte) -> void:
	_werte = werte
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Derselbe Bildschirm wie beim Laden; ohne Ladeergebnis bleibt er stehen.
	var grund: Ladebildschirm = Ladebildschirm.new()
	grund.name = "Ladebildschirm"
	grund.einrichten(lade_werte)
	add_child(grund)
	_sheet = Panel.new()
	_sheet.name = "Sheet"
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = werte.sheet_grund
	stil.corner_radius_top_left = int(werte.radius)
	stil.corner_radius_top_right = int(werte.radius)
	_sheet.add_theme_stylebox_override(&"panel", stil)
	add_child(_sheet)
	_rolle = ScrollContainer.new()
	_rolle.name = "Rolle"
	_rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_sheet.add_child(_rolle)
	_kopf = Control.new()
	_kopf.name = "Kopf"
	_kopf.mouse_filter = Control.MOUSE_FILTER_PASS
	_rolle.add_child(_kopf)
	_titel = _label("Titel", werte.groesse_titel, true)
	_grund = _label("GrundZeile", werte.groesse_feld, true)
	_satz = _label("Satz", werte.groesse_feld, false)
	_satz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_satz.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_satz.add_theme_constant_override(&"line_spacing",
			int(roundf(werte.zeile_h - ThemeDB.fallback_font.get_height(int(werte.groesse_feld)))))
	resized.connect(_anordnen)


## Zeigt die Meldung [param code] mit genau den Knöpfen [param knoepfe] ([member Verteilung.Wahl.knoepfe]). Mit
## [param bewegt] fährt das Sheet von unten ein, sonst steht es sofort.
func zeigen(code: StringName, knoepfe: Array[StringName], bewegt: bool) -> void:
	_titel.text = _werte.text(code, "titel")
	_grund.text = _werte.text(code, "grund")
	_satz.text = _werte.text(code, "satz")
	_sheet.accessibility_name = _titel.text
	knoepfe_setzen(knoepfe)
	_rolle.scroll_vertical = 0
	if _fahrt != null:
		_fahrt.kill()
	_versatz_setzen(0.0)
	if bewegt and is_inside_tree():
		_versatz_setzen(_sheet.size.y)
		_fahrt = create_tween()
		_fahrt.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		_fahrt.tween_method(_versatz_setzen, _versatz, 0.0, _werte.einfahrt_ms / 1000.0)


## Setzt die Knöpfe neu, etwa wenn erst später feststeht, dass es etwas zu exportieren gibt.
func knoepfe_setzen(knoepfe: Array[StringName]) -> void:
	for alt: Button in _knoepfe.values():
		_sheet.remove_child(alt)
		alt.queue_free()
	_knoepfe.clear()
	for name_: StringName in knoepfe:
		var b: Button = _eintrag(name_) if EINTRAEGE.has(name_) else _knopf(name_)
		b.pressed.connect(func() -> void: knopf_getippt.emit(name_))
		_sheet.add_child(b)
		_knoepfe[name_] = b
	_anordnen()


## Setzt die Safe Area oben und unten in dp.
func safe_area_setzen(oben: float, unten: float) -> void:
	_safe_o = oben
	_safe_u = unten
	_anordnen()


## Das Sheet mit Kopf und Knöpfen; ausgeblendet, solange ein anderes Sheet darüber steht.
func sheet() -> Panel:
	return _sheet


## Der Knopf [param name_]; `null`, wenn die Meldung ihn nicht hat.
func knopf(name_: StringName) -> Button:
	return _knoepfe.get(name_)


## Namen der gezeigten Knöpfe.
func knoepfe() -> Array[StringName]:
	return _knoepfe.keys()


func _versatz_setzen(wert: float) -> void:
	_versatz = wert
	_anordnen()


# Von unten: Rand, Knopfzeile, Eintrag. Der Kopf beginnt an der Oberkante und scrollt, wenn er nicht mehr passt.
func _anordnen() -> void:
	if _werte == null:
		return
	var breite: float = size.x - 2.0 * _werte.rand
	if breite <= 0.0:
		return
	var satz_oben: float = _werte.titel_h + _werte.grund_h
	_titel.position = Vector2.ZERO
	_titel.size = Vector2(breite, _werte.titel_h)
	_grund.position = Vector2(0.0, _werte.titel_h)
	_grund.size = Vector2(breite, _werte.grund_h)
	_satz.position = Vector2(0.0, satz_oben)
	_satz.size = Vector2(breite, 0.0)
	var kopf_h: float = satz_oben + _satz.get_line_count() * _werte.zeile_h
	_kopf.custom_minimum_size = Vector2(0.0, kopf_h)
	var eintrag: Button = null
	var reihe: Array[Button] = []
	for name_: StringName in EINTRAEGE:
		if _knoepfe.has(name_):
			eintrag = _knoepfe[name_]
	for name_: StringName in KNOPFZEILE:
		if _knoepfe.has(name_):
			reihe.append(_knoepfe[name_])
	var bedien_h: float = _werte.rand_unten + (_werte.knopf_h if not reihe.is_empty() else 0.0) \
			+ (_werte.eintrag_h if eintrag != null else 0.0)
	# Ganze dp: Sonst rundet der Renderer Sheet und Knöpfe verschieden.
	var hoehe: float = ceilf(maxf(_werte.sheet_min, minf(kopf_h + _werte.luft + bedien_h,
			size.y - _safe_u - _safe_o - _werte.oben_frei)))
	_sheet.size = Vector2(size.x, hoehe + _safe_u)
	_sheet.position = Vector2(0.0, size.y - _safe_u - hoehe + _versatz)
	_rolle.position = Vector2(_werte.rand, 0.0)
	_rolle.size = Vector2(breite, hoehe - bedien_h - _werte.luft)
	if eintrag != null:
		eintrag.position = Vector2(_werte.rand, hoehe - bedien_h)
		eintrag.size = Vector2(breite, _werte.eintrag_h)
	var knopf_b: float = (breite - _werte.luecke * (reihe.size() - 1)) / maxi(reihe.size(), 1)
	for i: int in reihe.size():
		reihe[i].position = Vector2(_werte.rand + i * (knopf_b + _werte.luecke), hoehe - _werte.rand_unten - _werte.knopf_h)
		reihe[i].size = Vector2(knopf_b, _werte.knopf_h)


func _label(knoten: String, groesse: float, fett: bool) -> Label:
	var l: Label = Label.new()
	l.name = knoten
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override(&"font_size", int(groesse))
	l.add_theme_color_override(&"font_color", _werte.schrift)
	if fett:
		l.add_theme_font_override(&"font", _halbfett())
	_kopf.add_child(l)
	return l


func _halbfett() -> FontVariation:
	var schrift: FontVariation = FontVariation.new()
	schrift.base_font = ThemeDB.fallback_font
	schrift.variation_embolden = _werte.halbfett
	return schrift


func _grundknopf(name_: StringName, schrift: Color) -> Button:
	var b: Button = Button.new()
	b.name = String(name_)
	b.text = _werte.knopf_text(name_)
	b.accessibility_name = b.text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override(&"font_size", int(_werte.groesse_feld))
	for farbe: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		b.add_theme_color_override(farbe, schrift)
	return b


func _eintrag(name_: StringName) -> Button:
	var b: Button = _grundknopf(name_, _werte.schrift)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var linie: Color = Color(_werte.leise, _werte.trennlinie_deckkraft)
	_stile_setzen(b, _eintrag_stil(Color.TRANSPARENT, linie), _eintrag_stil(linie, linie))
	var pfeil: Label = Label.new()
	pfeil.name = "Pfeil"
	pfeil.text = _werte.pfeil
	pfeil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pfeil.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pfeil.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pfeil.add_theme_font_size_override(&"font_size", int(_werte.groesse_feld))
	pfeil.add_theme_color_override(&"font_color", _werte.schrift)
	pfeil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(pfeil)
	return b


func _eintrag_stil(flaeche: Color, linie: Color) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = flaeche
	stil.border_color = linie
	stil.border_width_top = 1
	return stil


# „Neu laden“ ist der Primärknopf mit Fläche, jeder andere ein Umriss.
func _knopf(name_: StringName) -> Button:
	var primaer: bool = name_ == &"neu_laden"
	var b: Button = _grundknopf(name_, _werte.dunkel if primaer else _werte.schrift)
	if primaer:
		b.add_theme_font_override(&"font", _halbfett())
		_stile_setzen(b, _knopf_stil(_werte.schrift, 0), _knopf_stil(_werte.leise, 0))
		return b
	_stile_setzen(b, _knopf_stil(Color.TRANSPARENT, int(_werte.knopf_umriss)), _knopf_stil(_werte.leise, 0))
	for farbe: StringName in [&"font_pressed_color", &"font_hover_pressed_color"]:
		b.add_theme_color_override(farbe, _werte.dunkel)
	return b


func _knopf_stil(flaeche: Color, umriss: int) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = flaeche
	stil.border_color = _werte.leise
	stil.set_border_width_all(umriss)
	stil.set_corner_radius_all(int(_werte.knopf_radius))
	return stil


func _stile_setzen(b: Button, ruhe: StyleBoxFlat, gedrueckt: StyleBoxFlat) -> void:
	for zustand: StringName in [&"normal", &"hover"]:
		b.add_theme_stylebox_override(zustand, ruhe)
	for zustand: StringName in [&"pressed", &"hover_pressed"]:
		b.add_theme_stylebox_override(zustand, gedrueckt)
