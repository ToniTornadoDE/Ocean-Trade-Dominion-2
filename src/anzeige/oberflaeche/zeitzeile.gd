## Zeitzeile oben auf der Karte (EO Story 033; GDD Regel 26, AC-49; UX-Spec `hauptbildschirm.md`, HB-14 bis HB-17):
## links Wochentag und Uhrzeit, rechts das nächste Ereignis der eigenen Flotte.
##
## Die Fläche ist deckend und reicht vom Bildrand bis `safe_o + hoehe`, damit Land und Küstenlinie nie unter dem Text
## liegen; `hoehe` ist der `rand_oben` der Karte. Die Zeile nimmt keine Eingabe an. Sie liest und zeichnet nur, wenn sie
## erscheint oder die Spielminute wechselt; die Karte zeichnet ihretwegen nicht neu (ADR-0007 §5).
class_name EoZeitzeile
extends Control

const _PUNKTE: String = "…"


## Farben und Maße aus `zeitzeile.json`.
class Werte extends RefCounted:
	var grund: Color = Color.BLACK
	var kante: Color = Color.BLACK
	var kante_px: int = 0
	var uhr_farbe: Color = Color.WHITE
	var ereignis_farbe: Color = Color.WHITE
	var schrift_groesse: int = 0
	## Verdickung der Uhrzeit ([member FontVariation.variation_embolden]).
	var halbfett: float = 0.0
	## Seitlicher Rand in dp.
	var rand: int = 0
	## Kleinster Abstand zwischen Uhrzeit und Ereignis in dp.
	var luecke: int = 0
	## Höhe unter der Safe Area in dp, gleich `rand_oben` der Karte.
	var hoehe: int = 0

	## Liest [param roh]; `null` bei ungültigem JSON, fehlendem oder falschem Feld.
	static func aus_text(roh: String) -> Werte:
		var daten: Variant = JSON.parse_string(roh)
		if not (daten is Dictionary):
			return null
		var d: Dictionary = daten
		var w: Werte = Werte.new()
		for feld: String in ["grund", "kante", "uhr_farbe", "ereignis_farbe"]:
			if not (d.get(feld) is String) or not Color.html_is_valid(d[feld]):
				return null
			w.set(feld, Color.html(d[feld]))
		for feld: String in ["kante_px", "schrift_groesse", "halbfett", "rand", "luecke", "hoehe"]:
			if not (d.get(feld) is float) or float(d[feld]) < 0.0:
				return null
			w.set(feld, d[feld])
		return w if w.schrift_groesse > 0 and w.hoehe > 0 else null


var _werte: Werte = null
var _quellen: ZeitzeileText.Quellen = null
var _bild: Dictionary = {"b": 0.0, "h": 0.0, "safe_o": 0.0, "safe_u": 0.0}
var _text: ZeitzeileText = null
var _minute: int = -1
var _uhr_schrift: FontVariation = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## Übergibt Werte und Quellen; vor dem ersten [method aktualisieren].
func einrichten(werte: Werte, quellen: ZeitzeileText.Quellen) -> void:
	_werte = werte
	_quellen = quellen
	_uhr_schrift = FontVariation.new()
	_uhr_schrift.base_font = get_theme_default_font()
	_uhr_schrift.variation_embolden = werte.halbfett
	_lage_setzen()


## Setzt das Bild ([param bild] mit `b`, `h`, `safe_o`, `safe_u` in dp, vom Host).
func bild_setzen(bild: Dictionary) -> void:
	_bild = bild.duplicate()
	_lage_setzen()


## Je Bild: zeigt oder verbirgt die Zeile und bildet den Text beim Erscheinen und je neuer Spielminute von
## [param jetzt_s] neu.
func aktualisieren(snapshot: Snapshot, jetzt_s: int, zeigen: bool) -> void:
	if _werte == null or _quellen == null:
		return
	var erschienen: bool = zeigen and not visible
	visible = zeigen
	var minute: int = ZeitzeileText.minute(jetzt_s)
	if not zeigen or (not erschienen and minute == _minute):
		return
	_minute = minute
	_text = ZeitzeileText.bilden(_quellen, snapshot, jetzt_s)
	queue_redraw()


## Die gezeichnete Uhrzeit; leer, solange die Zeile nicht steht.
func uhr_text() -> String:
	return _text.uhr if visible and _text != null else ""


## Das gezeichnete Ereignis, passend zur Breite: mit Klasse, ohne Klasse, zuletzt mit gekürztem Hafennamen.
func ereignis_text() -> String:
	if not visible or _text == null:
		return ""
	var platz: float = ereignis_platz()
	if _breite(_text.lang) <= platz:
		return _text.lang
	if _breite(_text.kurz) <= platz or _text.hafen == "":
		return _text.kurz
	for n: int in range(_text.hafen.length() - 1, 0, -1):
		var gekuerzt: String = _text.kurz_mit(_text.hafen.left(n).strip_edges() + _PUNKTE)
		if _breite(gekuerzt) <= platz:
			return gekuerzt
	return _text.kurz_mit(_PUNKTE)


## Breite des gezeichneten Ereignisses in dp.
func ereignis_breite() -> float:
	return _breite(ereignis_text())


## Platz für das Ereignis neben der Uhrzeit in dp.
func ereignis_platz() -> float:
	return size.x - 2.0 * _werte.rand - _werte.luecke - _uhr_breite()


## Textzeile im Rand unter der Safe Area (lokal).
func text_rechteck() -> Rect2:
	var hoehe: float = get_theme_default_font().get_height(_werte.schrift_groesse)
	var oben: float = float(_bild.get("safe_o", 0.0)) + (_werte.hoehe - hoehe) * 0.5
	return Rect2(_werte.rand, oben, size.x - 2.0 * _werte.rand, hoehe)


func _draw() -> void:
	if _werte == null or _text == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), _werte.grund)
	draw_rect(Rect2(0.0, size.y - _werte.kante_px, size.x, _werte.kante_px), _werte.kante)
	var zeile: Rect2 = text_rechteck()
	var schrift: Font = get_theme_default_font()
	var grundlinie: float = zeile.position.y + schrift.get_ascent(_werte.schrift_groesse)
	draw_string(_uhr_schrift, Vector2(zeile.position.x, grundlinie), _text.uhr, HORIZONTAL_ALIGNMENT_LEFT, -1,
			_werte.schrift_groesse, _werte.uhr_farbe)
	draw_string(schrift, Vector2(zeile.end.x - ereignis_breite(), grundlinie), ereignis_text(),
			HORIZONTAL_ALIGNMENT_LEFT, -1, _werte.schrift_groesse, _werte.ereignis_farbe)


func _breite(text: String) -> float:
	return get_theme_default_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _werte.schrift_groesse).x


func _uhr_breite() -> float:
	return _uhr_schrift.get_string_size(uhr_text(), HORIZONTAL_ALIGNMENT_LEFT, -1, _werte.schrift_groesse).x


func _lage_setzen() -> void:
	if _werte == null:
		return
	position = Vector2.ZERO
	size = Vector2(float(_bild.get("b", 0.0)), float(_bild.get("safe_o", 0.0)) + _werte.hoehe)
	queue_redraw()
