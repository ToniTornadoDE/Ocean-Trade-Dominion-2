## Ergebniskarte des Nachweises (Entscheidungs-Oberfläche Stories 029 und 030; GDD nachweis.md Regeln 8 bis 12, UI
## Requirements, Visual/Audio „Die Ergebniskarte“, Game Feel „Ergebniskarten erscheinen“). Zeigt einen Eintrag der
## Nachweis-Lesesicht als [Daten]: Pille mit Stufenwort, Vergleich, Satz, Zusätze und darunter klein den Betrag; als Rest
## „Zusammenspiel/Markt“ mit gestricheltem Rand und der Zeile „zusammen“; als „nicht ermittelt“ nur Wort und Grund.
##
## Die Karte kennt weder Nachweis noch Kern und rechnet nichts: Texte kommen fertig formatiert, die Stufe dient nur der
## Form der Pille (Vorzeichen, keine Schwellen). Sie steht mit Endwerten da (kein Hochzählen, kein Tween, kein
## `_process`) und spielt keinen Ton. Antippbar ist sie nur mit Kerbe ([member Daten.kerbe]); das Tipp-Verhalten setzt die
## Liste (Story 028), die Karte lässt Tipps ohne Kerbe durch.
##
## Knotennamen für Liste und Tests: `Pille`, `Vergleich`, `NichtErmittelt`, `Satz`, `Zusatz0` … `ZusatzN`, `Betrag`,
## `Zusammen` mit `ZusammenWort`, `ZusammenPille` und `ZusammenBetrag`. Jede Pille trägt ihr Wort im Kind `Wort`.
class_name Ergebniskarte
extends PanelContainer

## Kartenart (GDD Visual/Audio, Tabelle „Kartenart“).
enum Art {
	## Ergebnis eines Eingriffs mit Stufe und Betrag.
	EINGRIFF,
	## Rest „Zusammenspiel/Markt“ mit der Zeile „zusammen“.
	REST,
	## „Nicht ermittelt“: Wort und Grund, keine Pille, kein Betrag.
	NICHT_ERMITTELT,
}

## Form einer Pille, abgeleitet nur aus dem Vorzeichen der Stufe (GDD Visual/Audio, Zeile „Stufe“).
enum Pillenform {
	## Positiv: gefüllt in Knochenweiß, Schrift Petrol-Grund.
	GEFUELLT,
	## Negativ: Umriss und Schrift in Knochenweiß.
	UMRISS,
	## Stufe 0: Umriss und Schrift in Knochen-Zwei.
	UMRISS_LEISE,
}


## Ein Eintrag der Lesesicht, fertig für die Anzeige. Alle Texte kommen aus der String-Tabelle `nachweis.*` und sind
## vom Aufrufer formatiert (Geld, Dauer, Satz); leere Texte erzeugen keine Zeile.
class Daten extends RefCounted:
	## Kartenart.
	var art: Art = Art.EINGRIFF
	## Stufen-Index des Ergebnisses (−3 bis +3); bestimmt nur die Form der Pille.
	var stufe: int = 0
	## Stufenwort in der Pille, etwa „Plus · groß“.
	var stufe_text: String = ""
	## Vergleich mit der Prognose, etwa „stärker als prognostiziert“; leer beim Rest.
	var vergleich_text: String = ""
	## Wort „nicht ermittelt“ an der Stelle der Pille (nur [constant Art.NICHT_ERMITTELT]).
	var nicht_ermittelt_text: String = ""
	## Kartenzeile mit Ziel und Takt, etwa „Linie Nord · Takt 8 h“ (Mockup zeitraffer.html); leer: keine Zeile.
	var bezug_text: String = ""
	## Satz (Was und Warum) bzw. bei „nicht ermittelt“ der Grund als Satz.
	var satz: String = ""
	## Zusätze, je einer in eigener Zeile: „kürzer als ein Umlauf …“, „aufgelöst“, „Fenster 48 h“.
	var zusaetze: Array[String] = []
	## Betragszeile, etwa „+6 300,00 Geld in 8 h“.
	var betrag_text: String = ""
	## Zeile „Einmalig gezahlt: {Geld}“ direkt unter dem Betrag bei Linien- und Kaikauf (Nachweis Regel 14); leer: keine Zeile.
	var einmalig_text: String = ""
	## Wort der Zeile „zusammen“ (nur Rest).
	var zusammen_text: String = ""
	## Stufen-Index der Gesamtwirkung (nur Rest).
	var zusammen_stufe: int = 0
	## Stufenwort der kleinen Pille der Zeile „zusammen“.
	var zusammen_stufe_text: String = ""
	## Betrag der Gesamtwirkung, etwa „0,00 Geld“.
	var zusammen_betrag_text: String = ""
	## Wahr, wenn auf der Karte eine Kerbe steht; nur dann ist die Karte antippbar (GDD UI Requirements, Liste Punkt 4).
	var kerbe: bool = false
	## Linie für „Zur Linie“ im Sheet der Kerbe (Regel 17); [constant SchiffsPanel.LINIE_KEINE]: kein Knopf. Die Karte selbst
	## zeigt sie nicht.
	var linie_id: int = SchiffsPanel.LINIE_KEINE
	## Eingriffs-ID der Nachweis-Zeile, zu der „Liste → Karte“ die Bahn zeigt (Nachweis Regel 4); -1 ohne. Die Karte selbst
	## zeigt sie nicht.
	var bezug: int = -1


var _werte: ErgebniskarteWerte
var _daten: Daten


## Baut die Karte aus [param werte] und [param daten]; danach ändert sie sich nicht mehr.
func _init(werte: ErgebniskarteWerte, daten: Daten) -> void:
	_werte = werte
	_daten = daten
	name = &"Ergebniskarte"
	mouse_filter = Control.MOUSE_FILTER_PASS if daten.kerbe else Control.MOUSE_FILTER_IGNORE
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = werte.grund
	stil.set_corner_radius_all(werte.radius)
	stil.set_content_margin_all(werte.rand)
	add_theme_stylebox_override(&"panel", stil)
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.name = &"Spalte"
	spalte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spalte.add_theme_constant_override(&"separation", werte.abstand)
	add_child(spalte)
	if not daten.bezug_text.is_empty():
		spalte.add_child(_text(&"Bezug", daten.bezug_text, werte.schrift_leise, werte.groesse_klein))
	var kopf: HFlowContainer = _zeile(&"Kopf")
	spalte.add_child(kopf)
	if daten.art == Art.NICHT_ERMITTELT:
		kopf.add_child(_text(&"NichtErmittelt", daten.nicht_ermittelt_text, werte.schrift_leise, werte.groesse_pille))
	else:
		kopf.add_child(_pille(&"Pille", daten.stufe, daten.stufe_text, werte.pille_hoehe))
		if not daten.vergleich_text.is_empty():
			kopf.add_child(_wortbreit(_text(&"Vergleich", daten.vergleich_text, werte.schrift_leise, werte.groesse_pille)))
	spalte.add_child(_text(&"Satz", daten.satz, werte.schrift, werte.groesse_satz))
	for i: int in daten.zusaetze.size():
		spalte.add_child(_text(StringName("Zusatz%d" % i), daten.zusaetze[i], werte.schrift_leise, werte.groesse_klein))
	if daten.art == Art.NICHT_ERMITTELT:
		return
	spalte.add_child(_text(&"Betrag", daten.betrag_text, werte.schrift_leise, werte.groesse_klein))
	if not daten.einmalig_text.is_empty():
		spalte.add_child(_text(&"Einmalig", daten.einmalig_text, werte.schrift_leise, werte.groesse_klein))
	if daten.art == Art.REST:
		var zusammen: HFlowContainer = _zeile(&"Zusammen")
		var wort: Label = _text(&"ZusammenWort", daten.zusammen_text, werte.schrift_leise, werte.groesse_klein)
		wort.autowrap_mode = TextServer.AUTOWRAP_OFF
		wort.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		zusammen.add_child(wort)
		zusammen.add_child(_pille(&"ZusammenPille", daten.zusammen_stufe, daten.zusammen_stufe_text, werte.pille_klein_hoehe))
		zusammen.add_child(_wortbreit(_text(&"ZusammenBetrag", daten.zusammen_betrag_text, werte.schrift_leise,
				werte.groesse_klein)))
		spalte.add_child(zusammen)


## Kartenart der angezeigten Daten.
func art() -> Art:
	return _daten.art


## Wahr, wenn die Karte auf einen Tipp reagiert (nur mit Kerbe; GDD UI Requirements, Liste Punkt 4).
func ist_antippbar() -> bool:
	return _daten.kerbe


## Eingriffs-ID der Zeile dieser Karte ([member Daten.bezug]).
func bezug() -> int:
	return _daten.bezug


# Ein Wischer, der auf der Karte beginnt, gehört dem Scrollbereich darüber: Bis zu seinem Ende bekommt die Karte kein
# Ereignis mehr, sonst zählte sein Loslassen als Tipp.
func _notification(was: int) -> void:
	if _daten == null or not _daten.kerbe:
		return
	if was == NOTIFICATION_SCROLL_BEGIN:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	elif was == NOTIFICATION_SCROLL_END:
		mouse_filter = Control.MOUSE_FILTER_PASS


## Form einer Pille zur Stufe [param stufe]: nur das Vorzeichen zählt.
static func pillenform(stufe: int) -> Pillenform:
	if stufe > 0:
		return Pillenform.GEFUELLT
	if stufe < 0:
		return Pillenform.UMRISS
	return Pillenform.UMRISS_LEISE


func _draw() -> void:
	if _daten.art != Art.REST:
		return
	# Gestrichelter Rand der Rest-Karte (GDD Kartenart „Rest“: 3 an, 3 aus, Knochen-Zwei), entlang der gerundeten Kante.
	var halb: float = _werte.rest_strich / 2.0
	var r: float = minf(float(_werte.radius), minf(size.x, size.y) / 2.0)
	var innen: Rect2 = Rect2(Vector2(halb, halb), size - Vector2(_werte.rest_strich, _werte.rest_strich))
	var punkte: PackedVector2Array = []
	var ecken: Array[Vector2] = [
		innen.position + Vector2(innen.size.x - r, r), innen.end - Vector2(r, r),
		innen.position + Vector2(r, innen.size.y - r), innen.position + Vector2(r, r),
	]
	const SCHRITTE: int = 8
	for e: int in ecken.size():
		for s: int in SCHRITTE + 1:
			var winkel: float = -PI / 2.0 + (float(e) + float(s) / SCHRITTE) * PI / 2.0
			punkte.append(ecken[e] + Vector2(cos(winkel), sin(winkel)) * maxf(r - halb, 0.0))
	punkte.append(punkte[0])
	var periode: float = _werte.rest_an + _werte.rest_aus
	var lauf: float = 0.0
	for i: int in punkte.size() - 1:
		var a: Vector2 = punkte[i]
		var b: Vector2 = punkte[i + 1]
		var laenge: float = a.distance_to(b)
		var t: float = 0.0
		while t < laenge:
			var phase: float = fmod(lauf + t, periode)
			var bis: float = minf(laenge, t + ((_werte.rest_an - phase) if phase < _werte.rest_an else (periode - phase)))
			if phase < _werte.rest_an:
				draw_line(a.lerp(b, t / laenge), a.lerp(b, bis / laenge), _werte.schrift_leise, _werte.rest_strich, true)
			t = bis
		lauf += laenge


# Reihe, die in eine zweite Zeile umbricht, wenn ein Kind neben den anderen keinen Platz hat (EO Regel 25).
func _zeile(knoten: StringName) -> HFlowContainer:
	var zeile: HFlowContainer = HFlowContainer.new()
	zeile.name = knoten
	zeile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zeile.add_theme_constant_override(&"h_separation", _werte.spalt)
	zeile.add_theme_constant_override(&"v_separation", _werte.abstand)
	return zeile


# Hält [param l] mindestens so breit wie sein längstes Wort, damit kein Wort zerbricht.
func _wortbreit(l: Label) -> Label:
	var schrift: Font = l.get_theme_default_font()
	var groesse: int = l.get_theme_font_size(&"font_size")
	for wort: String in l.text.split(" "):
		l.custom_minimum_size.x = maxf(l.custom_minimum_size.x,
				ceilf(schrift.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x))
	return l


func _text(knoten: StringName, inhalt: String, farbe: Color, groesse: int) -> Label:
	var l: Label = Label.new()
	l.name = knoten
	l.text = inhalt
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# Satz und Grund werden nie gekürzt (GDD UI Requirements, Zugänglichkeit): Umbruch statt Abschneiden.
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	l.add_theme_color_override(&"font_color", farbe)
	l.add_theme_font_size_override(&"font_size", groesse)
	return l


func _pille(knoten: StringName, stufe: int, inhalt: String, hoehe: int) -> PanelContainer:
	var form: Pillenform = pillenform(stufe)
	var linie: Color = _werte.schrift_leise if form == Pillenform.UMRISS_LEISE else _werte.schrift
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.draw_center = form == Pillenform.GEFUELLT
	stil.bg_color = _werte.schrift
	stil.border_color = linie
	stil.set_border_width_all(0 if form == Pillenform.GEFUELLT else _werte.pille_umriss)
	stil.set_corner_radius_all(ceili(hoehe / 2.0))
	stil.content_margin_left = _werte.pille_innen
	stil.content_margin_right = _werte.pille_innen
	var pille: PanelContainer = PanelContainer.new()
	pille.name = knoten
	pille.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pille.custom_minimum_size = Vector2(_werte.pille_breite, hoehe)
	pille.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	pille.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pille.add_theme_stylebox_override(&"panel", stil)
	var wort: Label = _text(&"Wort", inhalt, _werte.schrift_auf_pille if form == Pillenform.GEFUELLT else linie,
			_werte.groesse_pille)
	wort.autowrap_mode = TextServer.AUTOWRAP_OFF
	wort.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wort.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pille.add_child(wort)
	return pille
