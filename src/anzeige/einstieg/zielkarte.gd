## Zielkarte (einstieg/026; GDD Einstieg Regel 16; UX-Spec `einstieg.md`, Wireframes 9 und 10, Layout Zones; Muster L8 bis L11).
##
## Eine [Textkarte] ohne Eingabesperre: Titel, Segmente, Text, nur bei einem Ziel mit Preis Lesezeile und Balken, bis zu zwei
## Knöpfe. „Später“ und „Zur Karte“ klappen sie zur [Zielzeile] ein, ein Tipp auf die Zeile klappt sie wieder aus. Beide Formen
## teilen sich eine Fläche mit fester Unterkante; nur diese Fläche nimmt Tipps an. Der Baustein bekommt den fertigen Inhalt,
## liest keine Lesesicht und öffnet nichts: Alle anderen Knöpfe meldet [signal aktion_getippt].
class_name Zielkarte
extends Textkarte

## Ein Knopf mit einer Aktion aus [constant ZielkarteWerte.AKTIONEN] wurde getippt, außer den beiden, die einklappen.
signal aktion_getippt(aktion: StringName)
## Die Form hat gewechselt; [param eingeklappt] ist `true` bei der Zielzeile.
signal form_gewechselt(eingeklappt: bool)

## Geräte-Einstellung „Bewegung reduzieren“: Erscheinen und Wechsel ohne Übergang.
var bewegung_reduziert: bool = false

var _ziel_werte: ZielkarteWerte
var _inhalt: ZielkarteWerte.Inhalt = null
# Alles, was zur Form „Karte“ gehört; blendet beim Wechsel gegen die Zeile über.
var _seite: Control
var _segmente: Balken
var _lesezeile: Label
var _balken: Balken
var _zeile: Zielzeile
var _nahsicht: bool = false
var _eingeklappt: bool = false
var _erscheint: bool = false
# Form zu Beginn der Bewegung: 1 Karte, 0 Zeile.
var _form_von: float = 1.0


## Gleich breite Balken nebeneinander, je gefüllt oder als Umriss (Muster L10); mit einem Anteil der Fortschrittsbalken (L11).
class Balken extends Control:
	var _anteile: Array[float] = []
	var _abstand: float = 0.0
	var _strich: float = 0.0
	var _farbe: Color = Color.BLACK


	func _init(farbe: Color, strich: float, abstand: float) -> void:
		_farbe = farbe
		_strich = strich
		_abstand = abstand
		mouse_filter = Control.MOUSE_FILTER_IGNORE


	## Setzt die Füllung je Balken, 0 bis 1.
	func setzen(anteile: Array[float]) -> void:
		_anteile = anteile
		queue_redraw()


	## Füllung je Balken (Tests).
	func anteile() -> Array[float]:
		return _anteile.duplicate()


	func _draw() -> void:
		var n: int = _anteile.size()
		var breite: float = (size.x - _abstand * (n - 1)) / maxi(n, 1)
		for i: int in n:
			var r: Rect2 = Rect2(i * (breite + _abstand), 0.0, breite, size.y)
			draw_rect(Rect2(r.position, Vector2(breite * _anteile[i], size.y)), _farbe)
			if _anteile[i] < 1.0:
				draw_rect(r.grow(-0.5 * _strich), _farbe, false, _strich)


## Baut beide Formen mit [param ziel_werte] und den Maßen der Textkarte [param werte]. Einmal rufen, vor [method ziel_zeigen].
func ziel_einrichten(werte: TextkarteWerte, ziel_werte: ZielkarteWerte) -> void:
	_ziel_werte = ziel_werte
	super.einrichten(werte)
	_flaeche.clip_contents = true
	_seite = Control.new()
	_seite.name = "Seite"
	_seite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for teil: Node in _flaeche.get_children():
		teil.reparent(_seite, false)
	_flaeche.add_child(_seite)
	_segmente = Balken.new(werte.schrift, ziel_werte.strich, ziel_werte.segment_abstand)
	_segmente.name = "Segmente"
	_seite.add_child(_segmente)
	_lesezeile = _label("Lesezeile", werte.groesse_zaehler, werte.schrift)
	_lesezeile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_seite.add_child(_lesezeile)
	_balken = Balken.new(werte.schrift, ziel_werte.strich, 0.0)
	_balken.name = "Balken"
	_seite.add_child(_balken)
	_zeile = Zielzeile.new()
	_zeile.name = "Zielzeile"
	_zeile.einrichten(ziel_werte, werte)
	_zeile.pressed.connect(ausklappen)
	_flaeche.add_child(_zeile)
	# Die Mindestbreite aus der vorigen Schriftgröße darf den Knopf nicht über den Rand schieben; _knopf_schrift passt sie ein.
	_links.clip_text = true
	_rechts.clip_text = true
	ueberspringen_getippt.connect(func() -> void: _tippen(_inhalt.links))
	weiter_getippt.connect(func() -> void: _tippen(_inhalt.rechts))


## Zeigt [param inhalt] als Karte oder, mit [param eingeklappt], als Zielzeile. Steht die Anzeige schon in dieser Form,
## wechselt nur der Inhalt. Ein Inhalt ohne Zielzeile (Erfüllt-Text, Schlusstext) steht immer als Karte.
func ziel_zeigen(inhalt: ZielkarteWerte.Inhalt, eingeklappt: bool = false) -> void:
	var neu: bool = _inhalt == null or _geht
	var gleicher_text: bool = not neu and inhalt.titel == _inhalt.titel and inhalt.text == _inhalt.text
	_inhalt = inhalt
	_geht = false
	_flaeche.modulate.a = 1.0
	_titel.text = inhalt.titel
	_text.text = inhalt.text
	_aufschrift(_links, inhalt.links_text)
	_aufschrift(_rechts, inhalt.rechts_text)
	var anteile: Array[float] = []
	for gefuellt: bool in inhalt.segmente:
		anteile.append(1.0 if gefuellt else 0.0)
	_segmente.setzen(anteile)
	_segmente.visible = not anteile.is_empty()
	var mit_balken: bool = inhalt.fortschritt_pm != EinstiegZiele.KEIN_WERT
	_balken.visible = mit_balken
	_lesezeile.visible = mit_balken
	_lesezeile.text = inhalt.lesezeile
	var fuellung: Array[float] = []
	if mit_balken:
		fuellung.append(inhalt.fortschritt_pm / 1000.0)
	_balken.setzen(fuellung)
	_zeile.zeigen(inhalt.zeile, inhalt.stand)
	if not gleicher_text:
		_rolle.scroll_vertical = 0
	var form: bool = eingeklappt and inhalt.zeile != ""
	if neu:
		_eingeklappt = form
		_form_von = _form_ziel()
		_erscheint = true
		_bewegen()
	else:
		_form_setzen(form)
	_sichtbar_setzen()
	_anordnen()


## Klappt die Karte zur Zielzeile ein.
func einklappen() -> void:
	_form_setzen(true)


## Klappt die Zielzeile zur Karte aus.
func ausklappen() -> void:
	_form_setzen(false)


## `true`, solange die Zielzeile steht oder die Karte zu ihr wird.
func ist_eingeklappt() -> bool:
	return _eingeklappt


## In der Nahsicht der Karte ist die Zielzeile ausgeblendet; eine offene Zielkarte bleibt stehen.
func nahsicht_setzen(an: bool) -> void:
	_nahsicht = an
	_sichtbar_setzen()


## Nimmt die Anzeige weg (alle Ziele erfüllt, oder etwas anderes steht vorn).
func verbergen(sofort: bool = true) -> void:
	_inhalt = null
	super.verbergen(sofort)


## Die eingeklappte Form.
func zielzeile() -> Zielzeile:
	return _zeile


## Setzt die Textgröße in Promille; Zielzeile und Lesezeile wachsen mit.
func schrift_setzen(faktor_pm: int) -> void:
	_lesezeile.add_theme_font_size_override(&"font_size", roundi(_werte.groesse_zaehler * faktor_pm / 1000.0))
	_zeile.schrift_setzen(faktor_pm / 1000.0)
	super.schrift_setzen(faktor_pm)
	_anordnen()


## Schreibt Erscheinen, Wechsel oder Ausblenden um [param ms] fort.
func fortschreiben(ms: float) -> void:
	if _geht:
		super.fortschreiben(ms)
		return
	_vergangen_ms = minf(_dauer_ms, _vergangen_ms + ms)
	set_process(_vergangen_ms < _dauer_ms)
	_anordnen()


func _tippen(aktion: StringName) -> void:
	if aktion == ZielkarteWerte.SPAETER or aktion == ZielkarteWerte.ZUR_KARTE:
		einklappen()
	else:
		aktion_getippt.emit(aktion)


func _form_setzen(eingeklappt: bool) -> void:
	if _inhalt == null or eingeklappt == _eingeklappt or (eingeklappt and _inhalt.zeile == ""):
		return
	_form_von = _form()
	_eingeklappt = eingeklappt
	_erscheint = false
	_bewegen()
	_sichtbar_setzen()
	_anordnen()
	form_gewechselt.emit(eingeklappt)


func _bewegen() -> void:
	_vergangen_ms = 0.0
	_dauer_ms = 0.0 if bewegung_reduziert else _ziel_werte.wechsel_ms
	set_process(_dauer_ms > 0.0)


func _sichtbar_setzen() -> void:
	if not _geht:
		_flaeche.visible = _inhalt != null and not (_eingeklappt and _nahsicht)


func _form_ziel() -> float:
	return 0.0 if _eingeklappt else 1.0


# Anteil der Bewegung, 0 bis 1 (ease-out).
func _anteil() -> float:
	if _vergangen_ms >= _dauer_ms:
		return 1.0
	var rest: float = 1.0 - _vergangen_ms / _dauer_ms
	return 1.0 - rest * rest


func _form() -> float:
	return lerpf(_form_von, _form_ziel(), _anteil())


# Karte von oben: Rand, Titel, Segmente, Text, Lesezeile, Balken, Luft, Knöpfe, Rand. Zeile und Karte enden an derselben
# Unterkante; während des Wechsels wächst oder schrumpft die Fläche nach oben.
func _anordnen() -> void:
	if _werte == null or _zeile == null or size.x <= 0.0:
		return
	var rand: float = _werte.innenrand
	var breite: float = size.x - 2.0 * _werte.aussenrand
	var innen: float = breite - 2.0 * rand
	_titel.size.x = innen
	_titel.position = Vector2(rand, rand)
	# Nicht `_titel.size` lesen: Das Label hebt sie auf seine Mindesthöhe an.
	var titel_h: float = _werte.titel_h * _faktor * _titel.get_line_count()
	_titel.size = Vector2(innen, titel_h)
	var y: float = rand + titel_h + _ziel_werte.titel_luft
	if _segmente.visible:
		_segmente.position = Vector2(rand, y)
		_segmente.size = Vector2(innen, _ziel_werte.segment_h)
		y += _ziel_werte.segment_h + _ziel_werte.segment_luft
	_text.custom_minimum_size.x = innen
	_text.size.x = innen
	var zeilen: float = _text.get_line_count()
	var text_h: float = minf(zeilen, _werte.zeilen_max) * _werte.zeile_h * _faktor
	var lese_h: float = 0.0
	var balken_h: float = 0.0
	if _balken.visible:
		_lesezeile.size.x = innen
		lese_h = _ziel_werte.lesezeile_h * _faktor * _lesezeile.get_line_count()
		balken_h = _ziel_werte.lesezeile_oben + lese_h + _ziel_werte.balken_oben + _ziel_werte.segment_h
	var platz: float = _unterkante - _oberkante_min - y - balken_h - _werte.text_luft - _werte.knopf_h - rand
	var scrollt: bool = zeilen > _werte.zeilen_max or text_h > platz + 0.5
	text_h = clampf(platz, _werte.zeile_h * _faktor, text_h)
	_rolle.position = Vector2(rand, y)
	_rolle.size = Vector2(innen, text_h)
	_rolle.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if scrollt \
			else ScrollContainer.SCROLL_MODE_SHOW_NEVER
	y += text_h
	if _balken.visible:
		_lesezeile.position = Vector2(rand, y + _ziel_werte.lesezeile_oben)
		_lesezeile.size = Vector2(innen, lese_h)
		_balken.position = Vector2(rand, _lesezeile.position.y + lese_h + _ziel_werte.balken_oben)
		_balken.size = Vector2(innen, _ziel_werte.segment_h)
		y += balken_h
	y += _werte.text_luft
	_links.position = Vector2(rand, y)
	_links.size = Vector2(innen * 0.5, _werte.knopf_h)
	_rechts.position = Vector2(rand + innen * 0.5, y)
	_rechts.size = Vector2(innen * 0.5, _werte.knopf_h)
	_knopf_schrift(_links)
	_knopf_schrift(_rechts)
	_flaeche_setzen(Vector2(breite, y + _werte.knopf_h + rand))


# Fläche, Überblendung und Bedienbarkeit zur Form des Augenblicks. Bedienbar ist sofort die Form, zu der die Anzeige wird.
func _flaeche_setzen(karte: Vector2) -> void:
	var form: float = _form()
	var hoehe: float = lerpf(_ziel_werte.zeile_h, karte.y, form)
	_flaeche.position = Vector2(_werte.aussenrand, _unterkante - hoehe)
	_flaeche.size = Vector2(karte.x, hoehe)
	_seite.size = karte
	_seite.modulate.a = form
	_seite.visible = form > 0.0
	_zeile.size = Vector2(karte.x, _ziel_werte.zeile_h)
	_zeile.position = Vector2(0.0, hoehe - _ziel_werte.zeile_h)
	_zeile.modulate.a = 1.0 - form
	_zeile.visible = form < 1.0
	_zeile.mouse_filter = Control.MOUSE_FILTER_STOP if _eingeklappt else Control.MOUSE_FILTER_IGNORE
	_links.disabled = _eingeklappt
	_rechts.disabled = _eingeklappt
	_flaeche.accessibility_name = _zeile.accessibility_name if _eingeklappt else _titel.text
	if not _geht:
		_flaeche.modulate.a = _anteil() if _erscheint else 1.0
