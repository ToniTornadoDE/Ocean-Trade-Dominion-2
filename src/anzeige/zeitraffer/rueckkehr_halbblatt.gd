## Rückkehr-Halbblatt (Zeitraffer-Story 014; GDD `zeitraffer-rueckkehr-logbuch.md` Regeln 11, 12 und 14, UI
## Requirements, F8, Edge Cases „Fenster rechnet noch“ und „Liste länger als das Halbblatt“; UX-Spec
## `design/ux/zeitraffer.md`, Layout Zones „Halbblatt“). Nennt, was seit dem letzten Besuch geschah: Kopf „Seit {zeit}“,
## Unterzeile „{Abwesenheit} · {N} Fenster“, Block NACHWEIS (Ergebniskarten, „Nachweis wird gerechnet“ an ihrem Platz) und
## Block VERLAUF (Logbuch-Einträge in der übergebenen, chronologischen Reihenfolge). Ein leerer Block entfällt samt
## Überschrift. Die Liste scrollt; die Knopfzeile mit „Weiter“ steht außerhalb des Scrollbereichs.
##
## Das Blatt bekommt nur reine Daten (kein Port, kein Snapshot). Logbuch und die Folge von „Weiter“ gehören nicht hierher
## (Stories 015 und 016); für das Hochziehen gibt es nur die Schwelle [method logbuch_schwelle_erreicht], den Einstieg
## [method ziehen_beendet] und das Signal [signal logbuch_neu_verlangt]. „Weiter“ und das Wischen nach unten
## ([method nach_unten_gewischt]) senden nur [signal schliessen_verlangt]; schließen und melden tut der Zeitraffer.
##
## Knotennamen für Tests: `Kopf`, `Unterzeile`, `Liste` (ScrollContainer) mit `Inhalt`, darin `NachweisKopf`,
## `Fenster0` … `FensterN`, `VerlaufKopf`, `Eintrag0` … `EintragN` (je mit `Zeit` und `Text`); `Knopfzeile` mit `Weiter`.
class_name RueckkehrHalbblatt
extends Control

## Die Oberkante des Blatts in dp ab Bildoberkante hat sich geändert (Auto-Versatz der Karte, Karte Regel 7).
signal oberkante_geaendert(y: int)
## Das Hochziehen lag über der Schwelle: Logbuch mit Filter „Neu“ öffnen (Regel 14); [param aus_rueckkehr] ist der
## Merker für die Meldung beim Schließen (Story 015).
signal logbuch_neu_verlangt(aus_rueckkehr: bool)
## Eine Ergebniskarte mit Kerbe wurde angetippt: die Karte soll ihre Bahn zeigen (Regel 19; Nachweis, UI Requirements,
## Liste Punkt 4). [param bezug] ist der Wert `bezug` des Eintrags aus [method inhalt_setzen].
signal bahn_zeigen_verlangt(bezug: Variant)
## „Weiter“ wurde getippt oder das Blatt nach unten gewischt (Regel 13, Story 015): Halbblatt schließen und „Ende der
## Rückkehr“ melden. Das Blatt selbst schließt nicht.
signal schliessen_verlangt()

var _werte: ZeitrafferBildWerte
var _karte_werte: ErgebniskarteWerte
# Werte der Ergebniskarte in der geltenden Textgröße.
var _karte_skaliert: ErgebniskarteWerte
# Schriftfaktor in Promille (EO Regel 25).
var _schrift_pm: int = EoSchrift.NORMAL_PM
var _fenster: Array = []
var _verlauf: Array[LogbuchListe.Eintrag] = []
var _zeilen_text: Callable = Callable()
var _hoehe_pct: int = 0
var _bild: Vector2i = Vector2i.ZERO
var _hoehe: int = -1
var _oberkante: int = -1
var _kopf: Label
var _unterzeile: Label
var _liste: ScrollContainer
var _inhalt: VBoxContainer
var _knopfzeile: Control
var _weiter: Button
var _zug: BlattZug


## Höhe des Blatts (Regel 14, F8): die Inhaltshöhe [param inhalt_h], höchstens [param pct] Prozent der Bildhöhe
## [param bild_h]. Bei 844 dp und 45 % höchstens 380.
static func hoehe(inhalt_h: int, bild_h: int, pct: int) -> int:
	return mini(inhalt_h, roundi(bild_h * pct / 100.0))


## true, wenn das Hochziehen um [param zusatz_h] dp mehr als [param pct] Prozent der Blatthöhe [param blatt_h] ausmacht
## (Regel 14, strikt größer).
static func logbuch_schwelle_erreicht(zusatz_h: int, blatt_h: int, pct: int = 30) -> bool:
	return blatt_h > 0 and zusatz_h * 100 > blatt_h * pct


## Zahl der Fenster in [param fenster] (Einträge von [method inhalt_setzen]): die Einträge mit Schlüssel `kopf`; trägt
## keiner einen, jeder Eintrag.
static func fenster_anzahl(fenster: Array) -> int:
	var n: int = 0
	for f: Variant in fenster:
		if f is Dictionary and (f as Dictionary).has("kopf"):
			n += 1
	return n if n > 0 else fenster.size()


## Richtet das Blatt ein: Darstellungswerte, Werte der Ergebniskarte, Höchsthöhe [param blatt_hoehe_max] in Prozent der
## Bildhöhe (Regeldatei, [member ZeitrafferRegeln.blatt_hoehe_max]) und das Bildmaß [param bild] in dp.
func einrichten(werte: ZeitrafferBildWerte, karte_werte: ErgebniskarteWerte, blatt_hoehe_max: int, bild: Vector2i) -> void:
	_werte = werte
	_karte_werte = karte_werte
	_karte_skaliert = EoSchrift.skaliert(karte_werte, EoSchrift.FELDER_KARTE, _schrift_pm)
	_hoehe_pct = blatt_hoehe_max
	var breite_neu: bool = bild.x != _bild.x
	_bild = bild
	if _kopf == null:
		_bauen()
	elif breite_neu:
		_liste_bauen()
	_anordnen()
	_messen.call_deferred()


## Setzt den Inhalt. [param kopf_t_s] ist `neu_ab_s` (Weltzeit in s), [param abw_s] die Abwesenheit in s. [param fenster]
## hält je Ergebniskarte ein Dictionary `{daten: Ergebniskarte.Daten | null, rechnet: bool}` in Listenreihenfolge (älteres
## oben); die erste Karte eines Fensters kann `kopf: String` tragen, dann steht der Fensterkopf als eigene Zeile davor
## und die Unterzeile zählt die Einträge mit Kopf als Fenster (ohne jeden Kopf zählt jeder Eintrag); [param verlauf] die Einträge des Blocks VERLAUF, oben zuerst. [param zeilen_text] formt eine
## [LogbuchQuelle.Zeile] zum Text; ohne gültiges Callable steht ein Platzhalter „{art} · {a}“. [param abgeliefert_teu]:
## in der Abwesenheit abgelieferte TEU des Spielers (Fracht AC-63); größer 0 hängt „· abgeliefert {n} TEU“ an die
## Unterzeile, sonst entfällt der Teil.
func inhalt_setzen(kopf_t_s: int, abw_s: int, fenster: Array, verlauf: Array[LogbuchListe.Eintrag],
		zeilen_text: Callable = Callable(), abgeliefert_teu: int = -1) -> void:
	_kopf.text = _werte.text(ZeitrafferBildWerte.TEXT_SEIT).replace("{zeit}", _werte.zeit_text(kopf_t_s))
	var kurz: Array = StreifenGeometrie.gesamtzeit_kurz(abw_s, Fehlerzaehler.new())
	var gesamt: String = _werte.text(kurz[0]).replace("{n}", str(kurz[1]))
	_unterzeile.text = _werte.text(ZeitrafferBildWerte.TEXT_UNTERZEILE).replace("{gesamt}", gesamt) \
			.replace("{n}", str(fenster_anzahl(fenster)))
	if abgeliefert_teu > 0:
		_unterzeile.text += _werte.text(ZeitrafferBildWerte.TEXT_ABGELIEFERT).replace("{n}",
				StufenChips.betrag_text(abgeliefert_teu, 1, " "))
	_fenster = fenster
	_verlauf = verlauf
	_zeilen_text = zeilen_text
	_liste_bauen()
	_messen.call_deferred()


## Setzt die Textgröße [param faktor_pm] in Promille (EO Regel 25, AC-48); nach [method einrichten]. Die Schriften
## wachsen, Höchsthöhe und „Weiter“ bleiben. Vergrößert steht die Unterzeile mit Umbruch als erste Zeile in der Liste und
## scrollt mit, damit auf kleinen Bildern Platz für die Einträge bleibt.
func schrift_setzen(faktor_pm: int) -> void:
	if faktor_pm == _schrift_pm:
		return
	_schrift_pm = faktor_pm
	_karte_skaliert = EoSchrift.skaliert(_karte_werte, EoSchrift.FELDER_KARTE, faktor_pm)
	_kopf.add_theme_font_size_override(&"font_size", _dp(_werte.hb_groesse_titel))
	_unterzeile.add_theme_font_size_override(&"font_size", _dp(_werte.hb_groesse_text))
	_weiter.add_theme_font_size_override(&"font_size", _dp(_werte.hb_groesse_knopf))
	_unterzeile.get_parent().remove_child(_unterzeile)
	if _unterzeile_scrollt():
		_umbrechen(_unterzeile)
		_inhalt.add_child(_unterzeile)
	else:
		_unterzeile.autowrap_mode = TextServer.AUTOWRAP_OFF
		add_child(_unterzeile)
		move_child(_unterzeile, _kopf.get_index() + 1)
	_liste_bauen()
	_anordnen()
	_messen.call_deferred()


func _unterzeile_scrollt() -> bool:
	return _schrift_pm != EoSchrift.NORMAL_PM


func _liste_bauen() -> void:
	for kind: Node in _inhalt.get_children():
		if kind == _unterzeile:
			continue
		_inhalt.remove_child(kind)
		kind.queue_free()
	if not _fenster.is_empty():
		_inhalt.add_child(_ueberschrift(&"NachweisKopf", ZeitrafferBildWerte.TEXT_NACHWEIS))
		var n_kopf: int = 0
		for i: int in _fenster.size():
			var kopf_text: String = String((_fenster[i] as Dictionary).get("kopf", ""))
			if kopf_text != "":
				var kopf: Label = _umbrechen(_label(kopf_text, _werte.hb_knochen_zwei, _dp(_werte.hb_groesse_klein)))
				kopf.name = StringName("FensterKopf%d" % n_kopf)
				kopf.custom_minimum_size.y = _werte.hb_ueberschrift_h
				_inhalt.add_child(kopf)
				n_kopf += 1
			_inhalt.add_child(_fenster_zeile(i, _fenster[i]))
	if not _verlauf.is_empty():
		_inhalt.add_child(_ueberschrift(&"VerlaufKopf", ZeitrafferBildWerte.TEXT_VERLAUF))
		for i: int in _verlauf.size():
			_inhalt.add_child(_eintrag_zeile(i, _verlauf[i], _zeilen_text))


## Einstieg der Gesten-Verarbeitung (Stories 015 und 016) beim Loslassen nach dem Hochziehen um [param zusatz_h] dp.
## Über der Schwelle sendet das Blatt [signal logbuch_neu_verlangt] mit `aus_rueckkehr = true` und gibt true zurück.
func ziehen_beendet(zusatz_h: int) -> bool:
	if not logbuch_schwelle_erreicht(zusatz_h, _hoehe, _werte.hb_zieh_schwelle_pct):
		return false
	logbuch_neu_verlangt.emit(true)
	return true


## Einstieg der Gesten-Verarbeitung beim Wischen nach unten (Regel 13, Story 015): wirkt wie ein Tipp auf „Weiter“.
func nach_unten_gewischt() -> void:
	schliessen_verlangt.emit()


## Ersetzt die Uhr (`func() -> int`, ms) für das Tempo beim Wischen; nach [method einrichten]. Für Tests.
func uhr_setzen(uhr: Callable) -> void:
	_zug.uhr_setzen(uhr)


## Setzt den wirksamen Wert „Bewegung reduzieren“; nach [method einrichten]. Dann federt das Blatt ohne Fahrt zurück.
func bewegung_reduziert_setzen(an: bool) -> void:
	_zug.reduziert = an


## Aktuelle Blatthöhe in dp; −1 vor der ersten Messung.
func blatt_hoehe() -> int:
	return _hoehe


## Aktuelle Oberkante in dp ab Bildoberkante; −1 vor der ersten Messung.
func oberkante() -> int:
	return _oberkante


func _unhandled_input(event: InputEvent) -> void:
	# Escape wirkt wie „Weiter“ (UX-Spec, Interaction Map „Tastatur“).
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		schliessen_verlangt.emit()


func _bei_zug(nach_unten: bool) -> void:
	if nach_unten:
		nach_unten_gewischt()
	else:
		logbuch_neu_verlangt.emit(true)


func _bauen() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_kopf = _label("", _werte.knochenweiss, _dp(_werte.hb_groesse_titel))
	_kopf.name = &"Kopf"
	add_child(_kopf)
	_unterzeile = _label("", _werte.hb_knochen_zwei, _dp(_werte.hb_groesse_text))
	_unterzeile.name = &"Unterzeile"
	add_child(_unterzeile)
	_liste = ScrollContainer.new()
	_liste.name = &"Liste"
	_liste.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_liste)
	_inhalt = VBoxContainer.new()
	_inhalt.name = &"Inhalt"
	_inhalt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inhalt.add_theme_constant_override(&"separation", _werte.hb_abstand)
	_inhalt.minimum_size_changed.connect(_messen)
	_liste.add_child(_inhalt)
	_knopfzeile = Control.new()
	_knopfzeile.name = &"Knopfzeile"
	_knopfzeile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_knopfzeile)
	_weiter = Button.new()
	_weiter.name = &"Weiter"
	_weiter.text = _werte.text(ZeitrafferBildWerte.TEXT_WEITER)
	_weiter.add_theme_font_size_override(&"font_size", _dp(_werte.hb_groesse_knopf))
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = _werte.knochenweiss
	stil.set_corner_radius_all(roundi(_werte.hb_knopf_h / 2.0))
	for zustand: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		_weiter.add_theme_stylebox_override(zustand, stil)
	for farbe: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color"]:
		_weiter.add_theme_color_override(farbe, _werte.petrol)
	_weiter.pressed.connect(func() -> void: schliessen_verlangt.emit())
	_knopfzeile.add_child(_weiter)
	_zug = BlattZug.new(self, _werte, func() -> float: return _liste.position.y, true, _liste)
	_zug.versatz_geaendert.connect(func(_dy: float) -> void: _anordnen())
	_zug.ausgeloest.connect(_bei_zug)
	add_child(_zug)


func _fest_oben() -> int:
	return _werte.hb_rand + _titel_h() + (0 if _unterzeile_scrollt() else _werte.hb_unterzeile_h)


func _titel_h() -> int:
	return _zeile_h(_werte.hb_titel_h, _werte.hb_groesse_titel)


func _fuss() -> int:
	return _werte.hb_knopfzeile_h + _werte.safe_u


func _anordnen() -> void:
	var b: float = float(_bild.x)
	var r: float = float(_werte.hb_rand)
	var ruhe_h: int = maxi(_hoehe, _fest_oben() + _fuss())
	# Nach oben wächst das Blatt mit dem Finger, nach unten gleitet es; die Oberkante für die Karte bleibt die der Ruhelage.
	var dy: float = maxf(_zug.versatz(), ruhe_h - _bild.y)
	var h: float = ruhe_h - minf(dy, 0.0)
	_kopf.position = Vector2(r, r)
	_kopf.size = Vector2(b - 2.0 * r, _titel_h())
	if not _unterzeile_scrollt():
		_unterzeile.position = Vector2(r, r + _werte.hb_titel_h)
		_unterzeile.size = Vector2(b - 2.0 * r, _werte.hb_unterzeile_h)
	_liste.position = Vector2(r, _fest_oben())
	_liste.size = Vector2(b - 2.0 * r, h - _fest_oben() - _fuss())
	_knopfzeile.position = Vector2(0.0, h - _fuss())
	_knopfzeile.size = Vector2(b, _fuss())
	var knopf_h: int = _zeile_h(_werte.hb_knopf_h, _werte.hb_groesse_knopf)
	_weiter.position = Vector2(r, (_werte.hb_knopfzeile_h - knopf_h) / 2.0)
	_weiter.size = Vector2(b - 2.0 * r, knopf_h)
	position = Vector2(0.0, _bild.y - ruhe_h + dy)
	size = Vector2(b, h)
	queue_redraw()


func _messen() -> void:
	if _inhalt == null or _werte == null:
		return
	var inhalt_h: int = _fest_oben() + _fuss() + ceili(_inhalt.get_combined_minimum_size().y)
	var h: int = hoehe(inhalt_h, _bild.y, _hoehe_pct)
	if h == _hoehe:
		return
	_hoehe = h
	_anordnen()
	var y: int = _bild.y - maxi(h, _fest_oben() + _fuss())
	if y != _oberkante:
		_oberkante = y
		oberkante_geaendert.emit(y)


func _draw() -> void:
	if _werte == null:
		return
	var grund: StyleBoxFlat = StyleBoxFlat.new()
	grund.bg_color = _werte.hb_petrol_hoch
	grund.corner_radius_top_left = _werte.hb_radius
	grund.corner_radius_top_right = _werte.hb_radius
	draw_style_box(grund, Rect2(Vector2.ZERO, size))
	var griff: StyleBoxFlat = StyleBoxFlat.new()
	griff.bg_color = _werte.hb_knochen_zwei
	griff.set_corner_radius_all(roundi(_werte.hb_griff_h / 2.0))
	draw_style_box(griff, Rect2((size.x - _werte.hb_griff_b) / 2.0, _werte.hb_griff_y, _werte.hb_griff_b,
			_werte.hb_griff_h))


func _label(inhalt: String, farbe: Color, groesse: int) -> Label:
	var l: Label = Label.new()
	l.text = inhalt
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override(&"font_color", farbe)
	l.add_theme_font_size_override(&"font_size", groesse)
	return l


func _ueberschrift(knoten: StringName, schluessel: StringName) -> Label:
	var l: Label = _label(_werte.text(schluessel), _werte.hb_knochen_zwei, _dp(_werte.hb_groesse_klein))
	l.name = knoten
	l.custom_minimum_size.y = _werte.hb_ueberschrift_h
	return l


func _fenster_zeile(i: int, f: Dictionary) -> Control:
	var daten: Variant = f.get("daten")
	var zeile: Control
	if bool(f.get("rechnet", false)) or not (daten is Ergebniskarte.Daten):
		zeile = _umbrechen(_label(_werte.text(ZeitrafferBildWerte.TEXT_WIRD_GERECHNET), _werte.hb_knochen_zwei,
				_dp(_werte.hb_groesse_text)))
		zeile.custom_minimum_size.y = _werte.hb_zeile_h
	else:
		zeile = Ergebniskarte.new(_karte_skaliert, daten)
		if (daten as Ergebniskarte.Daten).kerbe:
			var bezug: Variant = f.get("bezug")
			zeile.gui_input.connect(func(event: InputEvent) -> void:
				if _zug.ist_tipp(event):
					bahn_zeigen_verlangt.emit(bezug))
	zeile.name = StringName("Fenster%d" % i)
	return zeile


func _eintrag_zeile(i: int, e: LogbuchListe.Eintrag, zeilen_text: Callable) -> Control:
	var zeit_b: int = _dp(_werte.hb_zeitspalte_b)
	var gestapelt: bool = EoSchrift.zeit_ueber_text(_bild.x - 2.0 * _werte.hb_rand - zeit_b, _dp(_werte.hb_groesse_text))
	var zeile: BoxContainer = BoxContainer.new()
	zeile.vertical = gestapelt
	zeile.alignment = BoxContainer.ALIGNMENT_CENTER if gestapelt else BoxContainer.ALIGNMENT_BEGIN
	zeile.name = StringName("Eintrag%d" % i)
	zeile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zeile.custom_minimum_size.y = _werte.hb_zeile_h
	zeile.add_theme_constant_override(&"separation", 0)
	var zeit: Label = _label("" if e.ist_hinweis() else _werte.zeit_text(e.zeile.zeit), _werte.hb_knochen_zwei,
			_dp(_werte.hb_groesse_klein))
	zeit.name = &"Zeit"
	zeit.custom_minimum_size.x = zeit_b
	zeit.visible = not gestapelt or not e.ist_hinweis()
	zeile.add_child(zeit)
	var inhalt: String
	var farbe: Color = _werte.knochenweiss
	if e.ist_hinweis():
		inhalt = _werte.text(e.text_schluessel)
		farbe = _werte.hb_knochen_zwei
	elif zeilen_text.is_valid():
		inhalt = String(zeilen_text.call(e.zeile))
	else:
		inhalt = "%d · %d" % [e.zeile.art, e.zeile.a]
	var text_l: Label = _label(inhalt, farbe, _dp(_werte.hb_groesse_text))
	text_l.name = &"Text"
	text_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Ereignistexte brechen um und werden nicht gekürzt (GDD, Listenzeilen in Halbblatt und Logbuch).
	_umbrechen(text_l)
	zeile.add_child(text_l)
	return zeile


func _dp(groesse: int) -> int:
	return EoSchrift.dp(groesse, _schrift_pm)


# Höhe einer einzeiligen Fläche mit der Grundhöhe [param basis] und der Schriftgröße [param groesse].
func _zeile_h(basis: int, groesse: int) -> int:
	return EoSchrift.zeilenhoehe(basis, groesse, _schrift_pm, get_theme_default_font())


func _umbrechen(l: Label) -> Label:
	l.custom_minimum_size.x = 1
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
