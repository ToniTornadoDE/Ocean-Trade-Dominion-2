## Logstreifen im Lauf mit Warte-Pille und Aufholen-Decke (Zeitraffer-Story 011; GDD `zeitraffer-rueckkehr-logbuch.md`,
## Regeln 3, 5, 6 und 7, Visual/Audio Requirements, Edge Case „Bildmaß ändert sich“; UX-Spec `design/ux/zeitraffer.md`;
## ADR-0007 §1, §3: Render-on-Demand).
##
## Füllt das ganze Bild, zeichnet aber nur den Streifen (x 0 bis [constant ZeitrafferRegeln.STREIFEN_B]), das Etikett,
## die Pillen und die Decke; die Karte darunter gehört dem Epic Karte. Gezeichnet wird nur nach einer Änderung
## (`queue_redraw()` in den Settern und bei Größenänderung), nie dauernd; Animationen sind die 150-ms-Blende von
## Warte-Pille und Decke und das Hinausfahren am Ende des Laufs ([method hinausfahren], Story 013). Eingaben nimmt der Knoten nicht an (Story 012). Die Zeichen rechnet [LogstreifenZeichen].
class_name Logstreifen
extends Control

## Reduzierte Bewegung: Blenden dauern 0 ms (UX-Spec, Transitions).
var reduzierte_bewegung: bool = false

var _werte: ZeitrafferBildWerte
var _punkt_abstand_dp: int = 0
var _zeichen: LogstreifenZeichen = LogstreifenZeichen.new()
var _fehler: Fehlerzaehler = Fehlerzaehler.new()
var _schrift_fett: FontVariation
var _blende: Dictionary = {LogstreifenZeichen.KANAL_PILLE: 0.0, LogstreifenZeichen.KANAL_DECKE: 0.0}
var _tweens: Dictionary = {}
var _uhr: Callable = Callable()
# Uhrstand in ms beim Beginn des Hinausfahrens; −1, solange der Streifen nicht hinausfährt.
var _hinaus_ab_ms: int = -1
# Planungsnummer k je Klammer, gleich lang wie die Klammer-Felder in [member _zeichen]; paart Beginn und Ende.
var _klammer_kennungen: PackedInt64Array = PackedInt64Array()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_schrift_fett = FontVariation.new()
	_schrift_fett.base_font = ThemeDB.fallback_font
	_schrift_fett.variation_embolden = 0.8


## Setzt die Darstellungswerte [param werte] und den F4-Abstand [param punkt_abstand_dp]
## ([member ZeitrafferRegeln.punkt_abstand_dp]).
func einrichten(werte: ZeitrafferBildWerte, punkt_abstand_dp: int) -> void:
	_werte = werte
	_punkt_abstand_dp = punkt_abstand_dp
	queue_redraw()


## Beginnt einen Lauf ab [param t0] über [param abw_s] s mit den Zeichen-Zeiten (s Weltzeit): [param ankuenfte]
## aufsteigend, Ereignisse als [param beginne] und [param enden] (offen: `t0 + abw_s`), [param stichtage].
## Zustand Lauf, Läufer auf `t0`. Weitere Zeichen kommen je Bild mit [method zeichen_anhaengen] dazu.
func lauf_setzen(t0: int, abw_s: int, ankuenfte: PackedInt64Array, beginne: PackedInt64Array,
		enden: PackedInt64Array, stichtage: PackedInt64Array) -> void:
	_hinaus_beenden()
	_zeichen.t0 = t0
	_zeichen.abw_s = abw_s
	_zeichen.t_lauf = t0
	_zeichen.ankuenfte = ankuenfte
	_zeichen.klammer_beginne = beginne
	_zeichen.klammer_enden = enden
	_zeichen.stichtage = stichtage
	_klammer_kennungen = PackedInt64Array()
	_klammer_kennungen.resize(beginne.size())
	_klammer_kennungen.fill(-1)
	_zeichen.hinweis = false
	_zeichen.bild = LogstreifenZeichen.Bild.LAUF
	_blenden(LogstreifenZeichen.KANAL_PILLE, 0.0, 0)
	_blenden(LogstreifenZeichen.KANAL_DECKE, 0.0, 0)
	queue_redraw()


## Hängt die Zeichen-Zeiten aus [param teil] an den laufenden Lauf an (Regel 6: Zeichen kommen je Bild aus dem
## Ereignisstrom). Läufer, Bildzustand und Blenden bleiben, wie sie sind; die Zeichen erscheinen ohne Einblenden, sobald
## der Läufer sie erreicht (Game Feel „Zeichen erreicht“). Ein Ereignis-Beginn öffnet eine Klammer bis `t0 + abw_s`;
## das Ende mit derselben Planungsnummer schließt sie. Ein Ende ohne Beginn in diesem Lauf (das Ereignis begann vor
## `t0`) gibt eine Klammer ab `t0`. Welche Klammern Spuren bekommen, rechnet [method StreifenGeometrie.klammer_spuren].
func zeichen_anhaengen(teil: StreifenZeichenQuelle.Teil) -> void:
	if teil == null or teil.leer():
		return
	var ankuenfte: PackedInt64Array = _zeichen.ankuenfte
	ankuenfte.append_array(teil.ankuenfte)
	_zeichen.ankuenfte = ankuenfte
	var stichtage: PackedInt64Array = _zeichen.stichtage
	stichtage.append_array(teil.stichtage)
	_zeichen.stichtage = stichtage
	var beginne: PackedInt64Array = _zeichen.klammer_beginne
	var enden: PackedInt64Array = _zeichen.klammer_enden
	var offen_bis: int = _zeichen.t0 + _zeichen.abw_s
	for i: int in teil.beginne.size():
		beginne.append(teil.beginne[i])
		enden.append(offen_bis)
		_klammer_kennungen.append(teil.beginn_kennungen[i])
	for i: int in teil.enden.size():
		var t: int = clampi(teil.enden[i], _zeichen.t0, offen_bis)
		var j: int = _klammer_kennungen.find(teil.ende_kennungen[i])
		if j >= 0:
			enden[j] = maxi(t, beginne[j])
		else:
			beginne.append(_zeichen.t0)
			enden.append(t)
			_klammer_kennungen.append(teil.ende_kennungen[i])
	_zeichen.klammer_beginne = beginne
	_zeichen.klammer_enden = enden
	queue_redraw()


## Stand je Bild: [param t_lauf], [param wartet] und [param hinweis]. Zeichnet nur neu, wenn sich etwas ändert.
func stand_setzen(t_lauf: int, wartet: bool, hinweis: bool) -> void:
	var bild: LogstreifenZeichen.Bild = LogstreifenZeichen.Bild.WARTEN if wartet else LogstreifenZeichen.Bild.LAUF
	if _zeichen.t_lauf == t_lauf and _zeichen.bild == bild and _zeichen.hinweis == hinweis:
		return
	if hinweis != _zeichen.hinweis:
		_blenden(LogstreifenZeichen.KANAL_PILLE, 1.0 if hinweis else 0.0, _werte.pille_ein_ms if hinweis else 0)
	_zeichen.t_lauf = t_lauf
	_zeichen.bild = bild
	_zeichen.hinweis = hinweis
	queue_redraw()


## Stand je Bild aus der Lauf-Uhr [param uhr] (Story 002).
func stand_von(uhr: LaufUhr) -> void:
	stand_setzen(uhr.t_lauf(), uhr.wartet(), uhr.hinweis_sichtbar())


## Zustand Aufholen mit den beiden Weltzeiten der Pille: [param gerechnet_s] und [param ziel_s]. Kein Streifen.
func aufholen_setzen(gerechnet_s: int, ziel_s: int) -> void:
	_hinaus_beenden()
	if _zeichen.bild == LogstreifenZeichen.Bild.AUFHOLEN and _zeichen.gerechnet_s == gerechnet_s \
			and _zeichen.ziel_s == ziel_s:
		return
	if _zeichen.bild != LogstreifenZeichen.Bild.AUFHOLEN:
		_blenden(LogstreifenZeichen.KANAL_DECKE, 1.0, _werte.decke_ein_ms)
	_zeichen.bild = LogstreifenZeichen.Bild.AUFHOLEN
	_zeichen.gerechnet_s = gerechnet_s
	_zeichen.ziel_s = ziel_s
	queue_redraw()


## Zustand Aufholen mit den Pillen-Zeiten aus [param abnehmer] (Story 005).
func aufholen_von(abnehmer: ZeitrafferAbnehmer) -> void:
	aufholen_setzen(abnehmer.pille_gerechnet_s(), abnehmer.pille_zielzeit_s())


## Nichts zeichnen (Ruhe), sofort und ohne Hinausfahren.
func aus() -> void:
	_hinaus_ab_ms = -1
	set_process(false)
	_zeichen.bild = LogstreifenZeichen.Bild.AUS
	queue_redraw()


## Setzt die Wanduhr [param uhr] (`func() -> int` in ms) für das Hinausfahren; ungültig heißt `Time.get_ticks_msec`.
func uhr_setzen(uhr: Callable) -> void:
	_uhr = uhr


## Ende des Laufs (Regel 10, Story 013): Der Streifen fährt in [member ZeitrafferBildWerte.streifen_aus_ms] nach links
## hinaus, danach gilt [method aus]. Bei reduzierter Bewegung oder Dauer 0 sofort aus. Der Fortschritt folgt der Uhr aus
## [method uhr_setzen], nicht einem Tween, damit er sich mit einer injizierten Uhr prüfen lässt.
func hinausfahren() -> void:
	if reduzierte_bewegung or _werte == null or _werte.streifen_aus_ms <= 0:
		aus()
		return
	_hinaus_ab_ms = _jetzt_ms()
	set_process(true)
	queue_redraw()


## Schreibt das Hinausfahren auf den Uhrstand fort; nach Ablauf der Dauer [method aus]. Ohne Hinausfahren ohne Wirkung.
## Läuft im Baum je Bild von selbst; der besitzende Knoten darf es zusätzlich rufen.
func hinaus_fortschreiben() -> void:
	if _hinaus_ab_ms < 0:
		return
	if hinaus_anteil() >= 1.0:
		aus()
	else:
		queue_redraw()


## true, solange der Streifen hinausfährt.
func faehrt_hinaus() -> bool:
	return _hinaus_ab_ms >= 0


## Anteil des Hinausfahrens von 0 bis 1 am aktuellen Uhrstand; 0 ohne Hinausfahren.
func hinaus_anteil() -> float:
	if _hinaus_ab_ms < 0 or _werte == null or _werte.streifen_aus_ms <= 0:
		return 0.0
	return clampf(float(_jetzt_ms() - _hinaus_ab_ms) / float(_werte.streifen_aus_ms), 0.0, 1.0)


## Aktueller Bildzustand.
func bild() -> LogstreifenZeichen.Bild:
	return _zeichen.bild


## Zeichen-Befehle für die aktuelle Größe; leer ohne [method einrichten].
func zeichen() -> Array[Dictionary]:
	if _werte == null:
		return []
	return _zeichen.rechnen(_werte, _punkt_abstand_dp, int(size.x), int(size.y), _fehler)


func _ready() -> void:
	set_process(_hinaus_ab_ms >= 0)


func _process(_delta: float) -> void:
	hinaus_fortschreiben()


# Ein neuer Lauf oder Aufholen bricht ein laufendes Hinausfahren ab (neues „Öffnen“ ohne Übergang).
func _hinaus_beenden() -> void:
	_hinaus_ab_ms = -1
	set_process(false)


func _jetzt_ms() -> int:
	return int(_uhr.call()) if _uhr.is_valid() else Time.get_ticks_msec()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	# Achsparallele Striche als draw_rect, nicht draw_line (4.7: 2D-Linien ohne Antialiasing-Saum).
	# Beim Hinausfahren verschiebt sich das ganze Bild nach links, bis es die volle Breite hinter sich hat.
	draw_set_transform(Vector2(-hinaus_anteil() * maxf(size.x, float(ZeitrafferRegeln.STREIFEN_B)), 0.0))
	for b: Dictionary in zeichen():
		var deck: float = _blende.get(b.kanal, 1.0)
		if deck <= 0.0:
			continue
		var farbe: Color = b.farbe
		farbe.a *= deck
		match b.art:
			LogstreifenZeichen.ART_RECHTECK:
				draw_rect(b.rect, farbe)
			LogstreifenZeichen.ART_KREIS:
				draw_circle(b.mitte, b.radius, farbe, true, -1.0, true)
			LogstreifenZeichen.ART_TEXT:
				var pos: Vector2 = b.pos + Vector2(0, _schrift_fett.get_ascent(b.groesse))
				draw_string(_schrift_fett, pos, b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.groesse, farbe)
			LogstreifenZeichen.ART_PILLE:
				_pille_zeichnen(b, farbe, deck)


func _pille_zeichnen(b: Dictionary, farbe: Color, deck: float) -> void:
	var groesse: int = b.groesse
	var breite: float = _schrift_fett.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x + 2 * b.innen
	var x: float = b.anker_x - breite / 2.0 if b.mittig else b.anker_x
	var hoehe: float = b.hoehe
	var y: float = b.y
	# Eine Fläche statt Rechteck und zwei Kreisen: Beim Einblenden wären deren Überlappungen sonst heller.
	var kasten: StyleBoxFlat = StyleBoxFlat.new()
	kasten.bg_color = farbe
	kasten.set_corner_radius_all(ceili(hoehe / 2.0))
	draw_style_box(kasten, Rect2(x, y, breite, hoehe))
	var schrift: Color = b.schrift
	schrift.a *= deck
	var grund: float = y + (hoehe - _schrift_fett.get_height(groesse)) / 2.0 + _schrift_fett.get_ascent(groesse)
	draw_string(_schrift_fett, Vector2(x + b.innen, grund), b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, schrift)


func _blenden(kanal: StringName, ziel: float, dauer_ms: int) -> void:
	var alt: Tween = _tweens.get(kanal)
	if alt != null and alt.is_valid():
		alt.kill()
	if reduzierte_bewegung or dauer_ms <= 0 or not is_inside_tree():
		_blende[kanal] = ziel
		queue_redraw()
		return
	var tween: Tween = create_tween()
	tween.tween_method(func(a: float) -> void:
		_blende[kanal] = a
		queue_redraw(), _blende[kanal], ziel, dauer_ms / 1000.0)
	_tweens[kanal] = tween
