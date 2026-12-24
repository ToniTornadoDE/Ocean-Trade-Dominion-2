## Kopfzeile der Eröffnung (einstieg/024; UX-Spec `einstieg.md`, Layout Zones, EI-UX-AC-20, -31, -32; Muster L12): links die
## gezeigte Zeit, rechts die Kasse und nach der Ankunft der offene Erlös.
##
## Sie steht immer in einer Zeile. Reicht die Breite nicht, entfallen der Reihe nach „ · Zeitraffer“, „Kasse“ und die Zeit.
## Gemessen wird der breiteste Text der Szene, damit sich die Auswahl in ihr nicht ändert. Die Zeile bekommt fertige Texte und
## liest keine Lesesicht; Farben und Maße sind die der [EoZeitzeile], an deren Ort sie steht. Sie nimmt keine Eingabe an.
class_name EroeffnungKopfzeile
extends Control

const _ZIFFERN: String = "0123456789"
const _TRENNER: String = " "


## Fertige Texte einer Szene.
class Inhalt extends RefCounted:
	## `true` im Rückblick: Dann steht nur dieses Wort, ohne Zeit und Geld.
	var rueckblick: bool = false
	## Gezeigte Zeit, etwa „Do 00:02“.
	var zeit: String = ""
	## Zeittexte vom Anfang und vom Ende der Szene; sie tragen die Wochentage, die in der Szene vorkommen.
	var zeit_von: String = ""
	## Siehe [member zeit_von].
	var zeit_bis: String = ""
	## `true`, solange die Zeit gerafft läuft.
	var zeitraffer: bool = false
	## Kasse, etwa „100 000“.
	var kasse: String = ""
	## Offener Erlös ohne „+“, etwa „6 300“; leer, wenn die Szene keinen hat.
	var erloes: String = ""
	## `true`, sobald [member erloes] zu sehen ist; vorher ist nur sein Platz eingerechnet.
	var erloes_steht: bool = false


var _werte: EoZeitzeile.Werte = null
var _texte: EroeffnungWerte = null
var _inhalt: Inhalt = null
var _schrift_pm: int = EoSchrift.NORMAL_PM
var _breite: float = 0.0
var _oben: float = 0.0
var _unter_band: bool = false
var _halbfett: FontVariation = null
# Auswahl der Szene: was steht, und in welcher Schriftgröße.
var _mit_zeitraffer: bool = false
var _mit_wort: bool = false
var _mit_zeit: bool = false
var _groesse: int = 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## Übergibt Farben und Maße ([param werte] aus `zeitzeile.json`) und Wörter; vor dem ersten [method zeigen].
func einrichten(werte: EoZeitzeile.Werte, texte: EroeffnungWerte) -> void:
	_werte = werte
	_texte = texte
	_halbfett = FontVariation.new()
	_halbfett.base_font = get_theme_default_font()
	_halbfett.variation_embolden = werte.halbfett
	_anordnen()


## Setzt die Bildbreite und die Oberkante der Zeile in dp: die Safe Area oder, mit [param unter_band], die Unterkante des
## Hinweisbands. Ohne Band reicht die Fläche bis zum Bildrand oben.
func lage_setzen(breite: float, oben: float, unter_band: bool) -> void:
	_breite = breite
	_oben = oben
	_unter_band = unter_band
	_anordnen()


## Setzt die Textgröße in Promille (Geräte-Einstellung „Textgröße“). Passt die Schrift nicht in die Zeile, wächst die Fläche
## nach unten.
func schrift_setzen(faktor_pm: int) -> void:
	if faktor_pm == _schrift_pm:
		return
	_schrift_pm = faktor_pm
	_anordnen()


## Zeigt [param inhalt] oder verbirgt die Zeile (`null`).
func zeigen(inhalt: Inhalt) -> void:
	_inhalt = inhalt
	visible = inhalt != null
	_anordnen()


## Der gezeichnete Text links.
func links_text() -> String:
	return _verbinden(_links())


## Der gezeichnete Text rechts.
func rechts_text() -> String:
	return _verbinden(_rechts(_inhalt != null and _inhalt.erloes_steht))


## Rechteck des Texts links, lokal in dp.
func links_rechteck() -> Rect2:
	return Rect2(_werte.rand, _text_oben(), _breite_von(_links()), _text_h())


## Rechteck des Texts rechts, lokal in dp.
func rechts_rechteck() -> Rect2:
	var b: float = _breite_von(_rechts(_inhalt != null and _inhalt.erloes_steht))
	return Rect2(size.x - _werte.rand - b, _text_oben(), b, _text_h())


func _draw() -> void:
	if _werte == null or _inhalt == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), _werte.grund)
	draw_rect(Rect2(0.0, size.y - _werte.kante_px, size.x, _werte.kante_px), _werte.kante)
	_zeichnen(_links(), links_rechteck())
	_zeichnen(_rechts(_inhalt.erloes_steht), rechts_rechteck())


func _anordnen() -> void:
	if _werte == null:
		return
	if _inhalt != null:
		_auswaehlen()
	var hoehe: float = maxf(_werte.hoehe, _text_h())
	position = Vector2(0.0, _oben if _unter_band else 0.0)
	size = Vector2(_breite, hoehe if _unter_band else _oben + hoehe)
	queue_redraw()


# Lässt Teile in der Reihenfolge der UX-Spec weg, bis der breiteste Text der Szene passt. Reicht auch das nicht, wird die
# Schrift kleiner, statt ein Zeichen abzuschneiden.
func _auswaehlen() -> void:
	_groesse = EoSchrift.dp(_werte.schrift_groesse, _schrift_pm)
	_mit_zeitraffer = _inhalt.zeitraffer
	_mit_wort = true
	_mit_zeit = true
	if _mit_zeitraffer and not _passt():
		_mit_zeitraffer = false
	if not _passt():
		_mit_wort = false
	if not _passt() and not _inhalt.rueckblick:
		_mit_zeit = false
	while _groesse > 1 and not _passt():
		_groesse -= 1


func _passt() -> bool:
	var links: float = 0.0
	if _inhalt.rueckblick:
		links = _breite_von(_links())
	elif _mit_zeit:
		for zeit: String in [_inhalt.zeit, _inhalt.zeit_von, _inhalt.zeit_bis]:
			links = maxf(links, _breite_von(_links(_breiteste_ziffern(zeit))))
	var rechts: float = _breite_von(_rechts(true))
	var luecke: float = _werte.luecke if links > 0.0 and rechts > 0.0 else 0.0
	return links + luecke + rechts <= _breite - 2.0 * _werte.rand


# Dieselbe Zeit mit der breitesten Ziffer an jeder Stelle.
func _breiteste_ziffern(zeit: String) -> String:
	var breiteste: String = "0"
	for z: String in _ZIFFERN:
		if _text_breite(z, true) > _text_breite(breiteste, true):
			breiteste = z
	var aus: String = ""
	for z: String in zeit:
		aus += breiteste if _ZIFFERN.contains(z) else z
	return aus


# Teile einer Seite als [Text, halbfett]; halbfett steht in der hellen Farbe.
func _links(zeit: String = "") -> Array[Array]:
	var teile: Array[Array] = []
	if _inhalt == null:
		return teile
	if _inhalt.rueckblick:
		teile.append([_texte.rueckblick, true])
	elif _mit_zeit:
		teile.append([zeit if zeit != "" else _inhalt.zeit, true])
		if _mit_zeitraffer:
			teile.append([_texte.zeitraffer, false])
	return teile


func _rechts(mit_erloes: bool) -> Array[Array]:
	var teile: Array[Array] = []
	if _inhalt == null or _inhalt.rueckblick:
		return teile
	teile.append([(_texte.kasse + _TRENNER if _mit_wort else "") + _inhalt.kasse, true])
	if mit_erloes and _inhalt.erloes != "":
		teile.append([_TRENNER + _texte.plus.replace("{betrag}", _inhalt.erloes), false])
	return teile


func _verbinden(teile: Array[Array]) -> String:
	var aus: String = ""
	for teil: Array in teile:
		aus += String(teil[0])
	return aus


func _zeichnen(teile: Array[Array], rechteck: Rect2) -> void:
	var x: float = rechteck.position.x
	var grundlinie: float = rechteck.position.y + get_theme_default_font().get_ascent(_groesse)
	for teil: Array in teile:
		draw_string(_schrift(teil[1]), Vector2(x, grundlinie), teil[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _groesse,
				_werte.uhr_farbe if teil[1] else _werte.ereignis_farbe)
		x += _text_breite(teil[0], teil[1])


func _breite_von(teile: Array[Array]) -> float:
	var b: float = 0.0
	for teil: Array in teile:
		b += _text_breite(teil[0], teil[1])
	return b


func _text_breite(text: String, halbfett: bool) -> float:
	return _schrift(halbfett).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _groesse).x


func _schrift(halbfett: bool) -> Font:
	return _halbfett if halbfett else get_theme_default_font()


func _text_h() -> float:
	return get_theme_default_font().get_height(_groesse) if _groesse > 0 else 0.0


func _text_oben() -> float:
	var hoehe: float = maxf(_werte.hoehe, _text_h())
	return size.y - hoehe + (hoehe - _text_h()) * 0.5
