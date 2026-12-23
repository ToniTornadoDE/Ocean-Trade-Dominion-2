## Installationsanleitung im Tab (einstieg/008; GDD Einstieg Regel 3; UX-Spec `einstieg.md`, Wireframe 2, Variante Start).
##
## Sheet „Als App installieren“ am unteren Rand über dem Ladebildschirm mit Schriftzug: Satz zur Sicherheit, drei
## nummerierte Schritte, Hinweis zur Haltbarkeit und genau ein Umriss-Knopf „Im Browser probieren“. Einen Install-Knopf gibt es nicht (iOS bietet keine
## Install-Aufforderung). Alle Texte kommen aus [EinstiegTexte]; ob der iOS- oder der allgemeine Text steht, bestimmt
## der Aufrufer ([param ios] von [method einrichten], aus der Erkennung des Hosts, ADR-0009 §6). Die Anleitung ruft
## weder Kern noch Browser-Brücke; der Tipp geht nur als [signal probieren_getippt] hinaus.
class_name Anleitung
extends Control

## Der Spieler tippte „Im Browser probieren“.
signal probieren_getippt

var _ios: bool = false
var _werte: AnleitungWerte = null
var _titel: Label = null
var _sicherheit: Label = null
var _schritte: Array[Label] = []
var _haltbarkeit: Label = null
var _knopf: Button = null
var _stil: StyleBoxFlat = null
var _hintergrund: Ladebildschirm = null
var _sheet: PanelContainer = null
var _safe_o: float = 0.0


## Baut das Sheet aus [param texte] und [param werte]; [param ios] wählt die iOS-Schritte, sonst die allgemeinen.
## Mit [param lade_werte] steht hinter dem Sheet derselbe Bildschirm wie beim Laden, ohne sie nur der Grund. Einmal rufen.
func einrichten(texte: EinstiegTexte, werte: AnleitungWerte, ios: bool, lade_werte: LadebildschirmWerte = null) -> void:
	_ios = ios
	_werte = werte
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var grund: ColorRect = ColorRect.new()
	grund.name = "Grund"
	grund.color = _werte.grund
	grund.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grund.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(grund)
	if lade_werte != null:
		_hintergrund = Ladebildschirm.new()
		_hintergrund.name = "Ladebildschirm"
		_hintergrund.einrichten(lade_werte)
		add_child(_hintergrund)
	var sheet: PanelContainer = PanelContainer.new()
	_sheet = sheet
	sheet.item_rect_changed.connect(_schriftzug_legen)
	sheet.name = "Sheet"
	sheet.accessibility_name = texte.anleitung_titel
	sheet.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	sheet.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = _werte.sheet_grund
	stil.corner_radius_top_left = _werte.radius
	stil.corner_radius_top_right = _werte.radius
	stil.content_margin_left = _werte.rand
	stil.content_margin_right = _werte.rand
	stil.content_margin_top = _werte.rand
	stil.content_margin_bottom = _werte.rand
	_stil = stil
	sheet.add_theme_stylebox_override(&"panel", stil)
	add_child(sheet)
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.add_theme_constant_override(&"separation", _werte.abstand)
	sheet.add_child(spalte)
	_titel = _label(texte.anleitung_titel, _werte.groesse_titel, _werte.schrift, "Titel")
	spalte.add_child(_titel)
	_sicherheit = _label(texte.anleitung_sicherheit, _werte.groesse_feld, _werte.schrift, "Sicherheit")
	spalte.add_child(_sicherheit)
	var liste: Array[String] = texte.anleitung_schritte_ios if ios else texte.anleitung_schritte_allgemein
	for i: int in liste.size():
		var zeile: HBoxContainer = HBoxContainer.new()
		zeile.add_theme_constant_override(&"separation", _werte.schritt_abstand)
		zeile.add_child(_kreis(i + 1))
		var text: Label = _label(liste[i], _werte.groesse_feld, _werte.schrift, "Schritt%d" % (i + 1))
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		zeile.add_child(text)
		spalte.add_child(zeile)
		_schritte.append(text)
	_haltbarkeit = _label(texte.anleitung_haltbarkeit, _werte.groesse_neben, _werte.schrift_leise, "Haltbarkeit")
	spalte.add_child(_haltbarkeit)
	_knopf = Button.new()
	_knopf.name = "Probieren"
	_knopf.text = texte.anleitung_knopf
	_knopf.accessibility_name = texte.anleitung_knopf
	_knopf.custom_minimum_size = Vector2(0, _werte.knopf_hoehe)
	_knopf.focus_mode = Control.FOCUS_NONE
	_knopf.add_theme_font_size_override(&"font_size", _werte.groesse_feld)
	_knopf.add_theme_color_override(&"font_color", _werte.schrift)
	_knopf.add_theme_color_override(&"font_hover_color", _werte.schrift)
	_knopf.add_theme_color_override(&"font_pressed_color", _werte.schrift)
	_knopf.add_theme_stylebox_override(&"normal", _umriss(false))
	_knopf.add_theme_stylebox_override(&"hover", _umriss(false))
	_knopf.add_theme_stylebox_override(&"pressed", _umriss(true))
	_knopf.pressed.connect(func() -> void: probieren_getippt.emit())
	spalte.add_child(_knopf)


## Hält den Knopf über der Safe Area unten von [param plattform] und folgt ihren Änderungen; der Grund reicht weiter bis
## zum Bildrand. Nach [method einrichten] rufen.
func plattform_verbinden(plattform: PlattformPort) -> void:
	plattform.lage_geaendert.connect(_auf_lage)
	_auf_lage(plattform.lage())


func _auf_lage(lage: PlattformLage) -> void:
	_stil.content_margin_bottom = _werte.rand + lage.safe_u
	_safe_o = lage.safe_o
	_schriftzug_legen()


# Der Schriftzug bleibt in der Bildmitte wie beim Laden. Reicht das Sheet auf kleinen Bildern bis dorthin, steht er mittig
# im freien Teil darüber; ohne Platz fehlt er, statt angeschnitten zu sein.
func _schriftzug_legen() -> void:
	var s: Label = schriftzug()
	if s == null or not is_inside_tree():
		return
	var hoehe: float = float(s.get_line_count() * s.get_line_height())
	var frei_unten: float = _sheet.position.y
	var verdeckt: bool = frei_unten < (size.y + hoehe) * 0.5
	s.offset_top = _safe_o if verdeckt else 0.0
	s.offset_bottom = frei_unten - size.y if verdeckt else 0.0
	s.visible = not verdeckt or frei_unten - _safe_o >= hoehe


## Der Schriftzug hinter dem Sheet; `null` ohne Werte des Ladebildschirms.
func schriftzug() -> Label:
	return _hintergrund.schriftzug() if _hintergrund != null else null


## Titel des Sheets.
func titel() -> String:
	return _titel.text


## Satz zur Sicherheit.
func sicherheit() -> String:
	return _sicherheit.text


## Die drei Schritttexte in Reihenfolge.
func schritte() -> Array[String]:
	var liste: Array[String] = []
	for l: Label in _schritte:
		liste.append(l.text)
	return liste


## Hinweis zur Haltbarkeit.
func haltbarkeit() -> String:
	return _haltbarkeit.text


## Alle Knöpfe des Sheets (immer genau einer: „Im Browser probieren“).
func knoepfe() -> Array[Button]:
	var liste: Array[Button] = []
	for k: Node in find_children("*", "Button", true, false):
		liste.append(k as Button)
	return liste


## `ios` oder `allgemein`: welcher Text steht.
func variante() -> String:
	return "ios" if _ios else "allgemein"


func _label(text: String, groesse: int, farbe: Color, knotenname: String) -> Label:
	var l: Label = Label.new()
	l.name = knotenname
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", farbe)
	return l


func _kreis(ziffer: int) -> Control:
	var kreis: PanelContainer = PanelContainer.new()
	kreis.custom_minimum_size = Vector2(_werte.kreis, _werte.kreis)
	kreis.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	kreis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = Color(0, 0, 0, 0)
	stil.set_border_width_all(1)
	stil.border_color = _werte.schrift_leise
	stil.set_corner_radius_all(_werte.kreis / 2)
	kreis.add_theme_stylebox_override(&"panel", stil)
	var z: Label = _label(str(ziffer), _werte.groesse_neben, _werte.schrift_leise, "Ziffer%d" % ziffer)
	z.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	z.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	z.autowrap_mode = TextServer.AUTOWRAP_OFF
	kreis.add_child(z)
	return kreis


func _umriss(gedrueckt: bool) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = Color(_werte.schrift, 0.12) if gedrueckt else Color(0, 0, 0, 0)
	stil.set_border_width_all(1)
	stil.border_color = _werte.schrift
	stil.set_corner_radius_all(_werte.knopf_radius)
	return stil
