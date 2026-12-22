## Textkarte der Führung (einstieg/013; UX-Spec `einstieg.md`, Component Inventory „Textkarte“, Layout Zones, EI-UX-AC-5).
##
## Titel und Schrittanzeige, darunter der Text, unten links „Überspringen“ und rechts „Weiter ›“ oder das Schlusswort. Die
## Karte endet über der Leiste und wächst mit den Zeilen nach oben; ab `zeilen_max` scrollt der Text, die Knöpfe bleiben
## stehen. Sie kennt keinen Ablauf: Ein Schritt steht, bis der Aufrufer den nächsten zeigt. Zu Beginn gleitet die Karte von
## unten herein, sobald die Abdeckung steht; am Ende blendet sie mit ihr aus (einstieg/017).
class_name Textkarte
extends Control

## Der rechte Knopf wurde getippt.
signal weiter_getippt
## „Überspringen“ wurde getippt.
signal ueberspringen_getippt

var _werte: TextkarteWerte
var _unterkante: float = 0.0
var _oberkante_min: float = 0.0
var _flaeche: Panel
var _titel: Label
var _zaehler: Label
var _rolle: ScrollContainer
var _text: Label
var _links: Button
var _rechts: Button
var _faktor: float = 1.0
# Fortschritt der Bewegung; am Ende steht die Karte an ihrem Ort oder ist weg.
var _vergangen_ms: float = 0.0
var _dauer_ms: float = 0.0
var _geht: bool = false


## Baut die Karte mit [param werte]. Einmal rufen, vor [method zeigen].
func einrichten(werte: TextkarteWerte) -> void:
	_werte = werte
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
	_flaeche = Panel.new()
	_flaeche.name = "Flaeche"
	_flaeche.add_theme_stylebox_override(&"panel", _kasten(werte.grund, werte.radius))
	_flaeche.visible = false
	add_child(_flaeche)
	_titel = _label("Titel", werte.groesse_text, werte.schrift)
	_titel.add_theme_font_override(&"font", _halbfett())
	_titel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_flaeche.add_child(_titel)
	_zaehler = _label("Zaehler", werte.groesse_zaehler, Color(werte.schrift, werte.zaehler_deckkraft))
	_zaehler.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_flaeche.add_child(_zaehler)
	_rolle = ScrollContainer.new()
	_rolle.name = "Rolle"
	_rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_flaeche.add_child(_rolle)
	_text = _label("Text", werte.groesse_text, werte.schrift)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_zeilenabstand_setzen()
	_rolle.add_child(_text)
	_links = _knopf("Ueberspringen", werte.schrift, Color.TRANSPARENT, werte.druck)
	_links.pressed.connect(ueberspringen_getippt.emit)
	_rechts = _knopf("Weiter", werte.grund, werte.schrift, werte.druck)
	_rechts.add_theme_font_override(&"font", _halbfett())
	_rechts.pressed.connect(weiter_getippt.emit)
	resized.connect(_anordnen)


## Zeigt [param schritt]. Steht noch keine Karte, gleitet sie herein; mit [param sofort] steht sie gleich am Ort.
func zeigen(schritt: EinstiegTeil1.Schritt, sofort: bool = true) -> void:
	if sofort:
		_dauer_ms = 0.0
		_vergangen_ms = 0.0
	elif not _flaeche.visible or _geht:
		_dauer_ms = _werte.karte_warten_ms + _werte.karte_ein_ms
		_vergangen_ms = 0.0
	_geht = false
	_flaeche.modulate.a = 1.0
	_links.disabled = false
	_rechts.disabled = false
	set_process(_vergangen_ms < _dauer_ms)
	_titel.text = schritt.titel
	_zaehler.text = schritt.zaehler
	_text.text = schritt.text
	_aufschrift(_links, schritt.links)
	_aufschrift(_rechts, schritt.rechts)
	_flaeche.accessibility_name = schritt.titel
	_flaeche.visible = true
	_rolle.scroll_vertical = 0
	_anordnen()


## Nimmt die Karte weg. Ihre Knöpfe wirken ab jetzt nicht mehr; ohne [param sofort] blendet sie aus.
func verbergen(sofort: bool = true) -> void:
	if sofort:
		_geht = false
		_vergangen_ms = _dauer_ms
		_flaeche.visible = false
		set_process(false)
		return
	_geht = true
	_dauer_ms = _werte.karte_aus_ms
	_vergangen_ms = 0.0
	_links.disabled = true
	_rechts.disabled = true
	set_process(true)
	_anordnen()


## Schreibt die Bewegung um [param ms] fort.
func fortschreiben(ms: float) -> void:
	_vergangen_ms = minf(_dauer_ms, _vergangen_ms + ms)
	set_process(_vergangen_ms < _dauer_ms)
	if not _geht:
		_anordnen()
		return
	_flaeche.modulate.a = 1.0 - _vergangen_ms / _dauer_ms
	if _vergangen_ms >= _dauer_ms:
		_geht = false
		_flaeche.visible = false


## Setzt die Textgröße in Promille (Geräte-Einstellung „Textgröße“). Text, Titel und Anzeige wachsen mit, die Knöpfe behalten
## Ort und Höhe; ihre Schrift wächst nur so weit, wie die Aufschrift ungekürzt hineinpasst.
func schrift_setzen(faktor_pm: int) -> void:
	var neu: float = faktor_pm / 1000.0
	if is_equal_approx(neu, _faktor):
		return
	_faktor = neu
	for l: Label in [_titel, _text]:
		l.add_theme_font_size_override(&"font_size", roundi(_werte.groesse_text * _faktor))
	_zaehler.add_theme_font_size_override(&"font_size", roundi(_werte.groesse_zaehler * _faktor))
	_zeilenabstand_setzen()
	_anordnen()


## Setzt die Unterkante der Karte in dp, vom Bildrand oben gezählt.
func unterkante_setzen(y: float) -> void:
	if is_equal_approx(y, _unterkante):
		return
	_unterkante = y
	_anordnen()


## Kleinste sinnvolle Höhe der Karte: eine Titelzeile, zwei Zeilen Text und die Knöpfe.
func mindesthoehe() -> float:
	return 2.0 * _werte.innenrand + (_werte.titel_h + 2.0 * _werte.zeile_h) * _faktor + _werte.titel_luft \
			+ _werte.text_luft + _werte.knopf_h


## Hält die Oberkante der Karte unter [param y]; reicht der Platz nicht, scrollt der Text.
func oberkante_min_setzen(y: float) -> void:
	if is_equal_approx(y, _oberkante_min):
		return
	_oberkante_min = y
	_anordnen()


## Die sichtbare Fläche der Karte.
func flaeche() -> Panel:
	return _flaeche


## Knopf „Überspringen“.
func knopf_links() -> Button:
	return _links


## Knopf „Weiter ›“ oder Schlusswort.
func knopf_rechts() -> Button:
	return _rechts


# Läuft nur während einer Bewegung.
func _process(delta: float) -> void:
	fortschreiben(delta * 1000.0)


func _zeilenabstand_setzen() -> void:
	var schrift_h: float = ThemeDB.fallback_font.get_height(roundi(_werte.groesse_text * _faktor))
	_text.add_theme_constant_override(&"line_spacing", roundi(_werte.zeile_h * _faktor - schrift_h))
	_titel.add_theme_constant_override(&"line_spacing", roundi(_werte.titel_h * _faktor - schrift_h))


# Versatz der Karte nach unten: erst wartet sie unter dem Bildrand auf die Abdeckung, dann gleitet sie herauf (ease-out).
func _versatz() -> float:
	if _geht or _vergangen_ms >= _dauer_ms:
		return 0.0
	var rest: float = 1.0 - clampf((_vergangen_ms - _werte.karte_warten_ms) / _werte.karte_ein_ms, 0.0, 1.0)
	return rest * rest


func _knopf_schrift(knopf: Button) -> void:
	var groesse: int = roundi(_werte.groesse_text * _faktor)
	var platz: float = knopf.size.x - _werte.innenrand
	var schrift: Font = knopf.get_theme_font(&"font")
	while groesse > int(_werte.groesse_text) \
			and schrift.get_string_size(knopf.text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x > platz:
		groesse -= 1
	knopf.add_theme_font_size_override(&"font_size", groesse)


# Von oben: Rand, Titelzeile, Luft, Text, Luft, Knöpfe, Rand.
func _anordnen() -> void:
	if _werte == null or size.x <= 0.0:
		return
	var rand: float = _werte.innenrand
	var breite: float = size.x - 2.0 * _werte.aussenrand
	var innen: float = breite - 2.0 * rand
	_text.custom_minimum_size.x = innen
	_text.size.x = innen
	var zeilen: float = _text.get_line_count()
	var text_h: float = minf(zeilen, _werte.zeilen_max) * _werte.zeile_h * _faktor
	# Bei großer Schrift bricht der Titel neben der Anzeige um.
	var titel_b: float = innen - _zaehler.get_minimum_size().x - _werte.titel_luft
	_titel.size.x = titel_b
	var titel_h: float = _werte.titel_h * _faktor * _titel.get_line_count()
	var text_oben: float = rand + titel_h + _werte.titel_luft
	var platz: float = _unterkante - _oberkante_min - text_oben - _werte.text_luft - _werte.knopf_h - rand
	var scrollt: bool = zeilen > _werte.zeilen_max or text_h > platz + 0.5
	text_h = clampf(platz, _werte.zeile_h * _faktor, text_h)
	var knopf_oben: float = text_oben + text_h + _werte.text_luft
	var hoehe: float = knopf_oben + _werte.knopf_h + rand
	var oben: float = _unterkante - hoehe
	_flaeche.position = Vector2(_werte.aussenrand, oben + _versatz() * (size.y - oben))
	_flaeche.size = Vector2(breite, hoehe)
	_titel.position = Vector2(rand, rand)
	_titel.size = Vector2(titel_b, titel_h)
	_zaehler.position = Vector2(rand, rand)
	_zaehler.size = Vector2(innen, _werte.titel_h * _faktor)
	_rolle.position = Vector2(rand, text_oben)
	_rolle.size = Vector2(innen, text_h)
	# Passt der Text, bleibt der Rollbalken weg, auch wenn die Schrift um Bruchteile höher misst.
	_rolle.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if scrollt \
			else ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_links.position = Vector2(rand, knopf_oben)
	_links.size = Vector2(innen * 0.5, _werte.knopf_h)
	_rechts.position = Vector2(rand + innen * 0.5, knopf_oben)
	_rechts.size = Vector2(innen * 0.5, _werte.knopf_h)
	_knopf_schrift(_links)
	_knopf_schrift(_rechts)


func _aufschrift(knopf: Button, text: String) -> void:
	knopf.text = text
	knopf.accessibility_name = text
	knopf.visible = text != ""


func _label(knoten: String, groesse: float, farbe: Color) -> Label:
	var l: Label = Label.new()
	l.name = knoten
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override(&"font_size", int(groesse))
	l.add_theme_color_override(&"font_color", farbe)
	return l


func _knopf(knoten: String, schrift: Color, flaeche_: Color, druck: Color) -> Button:
	var b: Button = Button.new()
	b.name = knoten
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override(&"font_size", int(_werte.groesse_text))
	for farbe: StringName in [&"font_color", &"font_hover_color"]:
		b.add_theme_color_override(farbe, schrift)
	# Gedrückt liegt beide Male Petrol auf der hellen Druckfläche.
	for farbe: StringName in [&"font_pressed_color", &"font_hover_pressed_color"]:
		b.add_theme_color_override(farbe, _werte.schrift)
	b.add_theme_stylebox_override(&"normal", _kasten(flaeche_, _werte.knopf_radius))
	b.add_theme_stylebox_override(&"hover", _kasten(flaeche_, _werte.knopf_radius))
	b.add_theme_stylebox_override(&"pressed", _kasten(druck, _werte.knopf_radius))
	# Gesperrt ist der Knopf nur beim Ausblenden; er sieht dabei aus wie zuvor.
	b.add_theme_stylebox_override(&"disabled", _kasten(flaeche_, _werte.knopf_radius))
	b.add_theme_color_override(&"font_disabled_color", schrift)
	_flaeche.add_child(b)
	return b


func _halbfett() -> FontVariation:
	var schrift: FontVariation = FontVariation.new()
	schrift.base_font = ThemeDB.fallback_font
	schrift.variation_embolden = _werte.halbfett
	return schrift


func _kasten(farbe: Color, ecke: float) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = farbe
	stil.set_corner_radius_all(int(ecke))
	return stil
