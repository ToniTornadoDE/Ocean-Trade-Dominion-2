## Inhalt des Sheets „Was ist neu“ (einstieg/022; GDD Einstieg Regel 14, Entscheidungs-Oberfläche Regel 8; EI-UX-AC-30).
##
## Nur Lesetext: Titel, je Version Nummer und Tag, die neuen Dinge und darunter „Behoben“. Nur der Titel steht fest; die
## Zeile der Version scrollt mit, damit bei 200 % Text genug Platz zum Lesen bleibt. „Weiter“ steht nur auf Ebene 1
## ([param weiter] gültig) fest am unteren Rand. Wortlaute, Farben und Größen kommen aus [Abrechnungsbogen.Werte].
class_name EoNeuigkeitenBlatt
extends VBoxContainer

var _werte: Abrechnungsbogen.Werte
var _weiter: Callable
var _weiter_knopf: Button = null
var _rolle: RollBereich


## [param versionen] neueste zuerst, nicht leer; [param werte] in der geltenden Textgröße; [param weiter] `func()` oder
## ungültig ohne Knopfzeile.
func _init(versionen: Array[Neuigkeiten.Version], werte: Abrechnungsbogen.Werte, weiter: Callable) -> void:
	name = "WasIstNeu"
	_werte = werte
	_weiter = weiter
	add_theme_constant_override(&"separation", int(werte.zeilen_rand))
	var titel: Label = _label(self, werte.f("neuigkeiten"), werte.knochenweiss)
	titel.name = EoEbenenKopf.TITEL
	# Zwischen den Absätzen doppelt so viel Luft wie sonst zwischen Zeilen, damit jede Überschrift zu ihrem Text gehört.
	_rolle = RollBereich.new(int(werte.zeilen_rand) * 2)
	add_child(_rolle)
	for v: Neuigkeiten.Version in versionen:
		if v != versionen[0]:
			_linie()
		_label(_rolle.inhalt(), _versionszeile(v), werte.knochen_zwei, werte.schrift_zeile)
		_version_zeigen(v)
	if weiter.is_valid():
		_weiter_bauen()


## Hülle im Sheet-Stapel; [param mit_weiter] auf Ebene 1.
static func huelle(mit_weiter: bool) -> Sheet:
	var h := Sheet.new(Oberflaeche.NEUIGKEITEN)
	h.mit_knopfzeile = mit_weiter
	h.knoepfe = 1 if mit_weiter else 0
	return h


## Höhe aller Teile zwischen Titel und Knopf ohne Scrollen, für [member Sheet.kopf_lesezeilen].
func lesehoehe() -> float:
	var summe: float = 0.0
	for kind: Node in get_children():
		var c := kind as Control
		if c == _rolle:
			summe += _rolle.inhalt().get_combined_minimum_size().y + _werte.zeilen_rand
		elif c != _weiter_knopf and c.name != EoEbenenKopf.TITEL:
			summe += c.get_combined_minimum_size().y + _werte.zeilen_rand
	return summe


## Der scrollende Teil.
func rolle() -> RollBereich:
	return _rolle


## Der Knopf „Weiter“; `null` auf Ebene 2.
func weiter_knopf() -> Button:
	return _weiter_knopf


func _versionszeile(v: Neuigkeiten.Version) -> String:
	return _werte.f("neuigkeiten_datum", {"version": v.nummer, "tag": v.tag, "monat": _werte.monate[v.monat - 1],
			"jahr": v.jahr})


func _version_zeigen(v: Neuigkeiten.Version) -> void:
	for punkt: PackedStringArray in v.neu:
		var block: VBoxContainer = _absatz(0)
		_fett(_label(block, punkt[0], _werte.knochenweiss, _werte.schrift_feld))
		_label(block, punkt[1], _werte.knochen_zwei, _werte.schrift_zeile)
	if v.behoben.is_empty():
		return
	if not v.neu.is_empty():
		_linie()
	var liste: VBoxContainer = _absatz(int(_werte.zeilen_rand))
	_fett(_label(liste, _werte.f("neuigkeiten_behoben"), _werte.knochenweiss, _werte.schrift_feld))
	for satz: String in v.behoben:
		_label(liste, satz, _werte.knochen_zwei, _werte.schrift_zeile)


func _absatz(abstand: int) -> VBoxContainer:
	var a := VBoxContainer.new()
	a.mouse_filter = Control.MOUSE_FILTER_PASS
	a.add_theme_constant_override(&"separation", abstand)
	_rolle.inhalt().add_child(a)
	return a


# [param groesse] 0: Größe des Themes, wie die Titel der anderen Blätter.
func _label(eltern: Control, text: String, farbe: Color, groesse: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override(&"font_color", farbe)
	l.add_theme_constant_override(&"line_spacing", 0)
	if groesse > 0:
		l.add_theme_font_size_override(&"font_size", groesse)
	eltern.add_child(l)
	return l


func _fett(c: Control) -> void:
	var schrift := FontVariation.new()
	schrift.base_font = ThemeDB.fallback_font
	schrift.variation_embolden = _werte.halbfett
	c.add_theme_font_override(&"font", schrift)


func _linie() -> void:
	var l := ColorRect.new()
	l.color = _werte.kueste
	l.custom_minimum_size.y = _werte.nulllinie
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rolle.inhalt().add_child(l)


# „Weiter“ als Pille in Knochenweiß wie der Primärknopf E6.
func _weiter_bauen() -> void:
	_weiter_knopf = Button.new()
	_weiter_knopf.name = "Weiter"
	_weiter_knopf.text = _werte.f("weiter")
	_weiter_knopf.custom_minimum_size.y = _werte.knopf_h
	_fett(_weiter_knopf)
	for zustand: StringName in [&"normal", &"hover", &"focus", &"pressed", &"hover_pressed"]:
		var pille := StyleBoxFlat.new()
		pille.bg_color = _werte.knochen_zwei if zustand in [&"pressed", &"hover_pressed"] else _werte.knochenweiss
		pille.set_corner_radius_all(int(_werte.knopf_h / 2.0))
		_weiter_knopf.add_theme_stylebox_override(zustand, pille)
	for zustand: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color",
			&"font_hover_pressed_color"]:
		_weiter_knopf.add_theme_color_override(zustand, _werte.petrol)
	_weiter_knopf.pressed.connect(func() -> void: _weiter.call())
	add_child(_weiter_knopf)
