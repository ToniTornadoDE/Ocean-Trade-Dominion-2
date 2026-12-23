## Hinweisband oben der Entscheidungs-Oberfläche (EO Story 021; GDD Regel 21, AC-31; ADR-0007 §2, ADR-0009 §4;
## TR-oberflaeche-004, TR-oberflaeche-007).
##
## Welches Band steht, liest das Band über die [SpielstandLesesicht] ([method SpielstandLesesicht.band]); den Vorrang
## der Bänder legt die Lesesicht fest, nicht dieses Band und nicht der Kern. Texte, Farben und Maße kommen aus
## [HinweisbandWerte]. Die Lage folgt `safe_o` vom Host ([method bild_setzen]): die Trefferfläche beginnt direkt unter
## der Safe Area und ist `treffer_hoehe` hoch, die Pille (`pille_hoehe`) steht oben darin (UX-Spec `einstieg.md`:
## Band 47 bis 79 dp, Treffer bis 91). Wechselt der Vorrang,
## tauscht nur der Text; Lage und Größe bleiben, es gibt keine Bewegung (W1).
##
## Ein Tipp meldet [signal menue_gewuenscht] mit dem Grund für den Kopf des Menüs Spielstand, aber nur, wenn
## [method SpielstandLesesicht.tipp_wirkt] es erlaubt (keine Welt angelegt oder geladen: kein Signal, Regel 21).
## Das Öffnen als Ebene 1 übernimmt die [Oberflaeche].
class_name Hinweisband
extends Button

## Ein Tipp auf das stehende Band soll das Menü Spielstand als Ebene 1 öffnen; [param grund] ist die Kennung, die
## sein Kopf als erste Zeile nennt ([method SpielstandLesesicht.menue_grund] mit `aus_band`).
signal menue_gewuenscht(grund: StringName)

var _sicht: SpielstandLesesicht = null
var _werte: HinweisbandWerte = null
var _welt_da: bool = false
var _band: StringName = SpielstandLesesicht.BAND_KEINS
var _text: String = ""
var _bild: Dictionary = {"b": 0.0, "h": 0.0, "safe_o": 0.0, "safe_u": 0.0}


func _ready() -> void:
	flat = true
	text = ""
	focus_mode = Control.FOCUS_NONE
	visible = false
	pressed.connect(_auf_tipp)


## Übergibt die Lesesicht des Spielstands und die Werte des Bands; vor dem ersten [method aktualisieren].
func einrichten(sicht: SpielstandLesesicht, werte: HinweisbandWerte) -> void:
	_sicht = sicht
	_werte = werte
	_lage_setzen()


## Setzt das Bild ([param bild] mit `b`, `h`, `safe_o`, `safe_u` in dp, vom Host) und stellt die Lage neu.
func bild_setzen(bild: Dictionary) -> void:
	_bild = bild.duplicate()
	_lage_setzen()


## Liest einmal je Bild das Band aus der Lesesicht. [param welt_da]: eine Welt ist angelegt oder geladen; ohne Welt
## steht das Band, ein Tipp bewirkt aber nichts.
func aktualisieren(welt_da: bool) -> void:
	_welt_da = welt_da
	if _sicht == null or _werte == null:
		return
	var neu: StringName = _sicht.band()
	if neu == _band:
		return
	_band = neu
	visible = _band != SpielstandLesesicht.BAND_KEINS
	_text = _werte.text_fuer(_band)
	_lage_setzen()
	queue_redraw()


## Kennung des stehenden Bands oder [constant SpielstandLesesicht.BAND_KEINS].
func band() -> StringName:
	return _band


## Der gezeichnete Text ohne Pfeil; leer ohne Band.
func band_text() -> String:
	return _text if visible else ""


## Steht ein Band? Dann ist der gesperrte Rand oben der Karte `rand_oben_band` statt `rand_oben` (Regel 21,
## Karte Regel 14).
func steht() -> bool:
	return visible


## Unterkante der Trefferfläche in dp: `safe_o + treffer_hoehe`.
func unterkante() -> float:
	return float(_bild.get("safe_o", 0.0)) + (float(_werte.treffer_hoehe) if _werte != null else 0.0)


## Rechteck der Pille in lokalen Koordinaten.
func pillen_rechteck() -> Rect2:
	if _werte == null:
		return Rect2()
	return Rect2(0.0, 0.0, size.x, _werte.pille_hoehe)


func _draw() -> void:
	if _werte == null or not visible:
		return
	var gedrueckt: bool = is_pressed() or get_draw_mode() == DRAW_PRESSED
	var kasten: StyleBoxFlat = StyleBoxFlat.new()
	kasten.bg_color = _werte.druck_grund if gedrueckt else _werte.grund
	kasten.border_color = _werte.druck_kante if gedrueckt else _werte.kante
	kasten.set_border_width_all(_werte.druck_kante_px if gedrueckt else _werte.kante_px)
	kasten.set_corner_radius_all(_werte.radius)
	var pille: Rect2 = pillen_rechteck()
	draw_style_box(kasten, pille)
	var schrift: Font = get_theme_default_font()
	var zeile: String = _zeile()
	var breite: float = schrift.get_string_size(zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, _werte.schrift_groesse).x
	var grundlinie: float = pille.position.y + (pille.size.y + schrift.get_ascent(_werte.schrift_groesse)
			- schrift.get_descent(_werte.schrift_groesse)) * 0.5
	draw_string(schrift, Vector2((size.x - breite) * 0.5, grundlinie), zeile, HORIZONTAL_ALIGNMENT_LEFT, -1,
			_werte.schrift_groesse, _werte.schrift)


func _zeile() -> String:
	return "%s %s" % [_text, _werte.pfeil] if _werte.pfeil != "" else _text


# Trefferfläche unter der Safe Area, waagrecht mittig, so breit wie Text und Rand, höchstens Bildbreite minus Rand.
func _lage_setzen() -> void:
	if _werte == null:
		return
	var b: float = float(_bild.get("b", 0.0))
	var schrift: Font = get_theme_default_font()
	var text_b: float = schrift.get_string_size(_zeile(), HORIZONTAL_ALIGNMENT_LEFT, -1, _werte.schrift_groesse).x \
			if schrift != null else 0.0
	var breite: float = minf(text_b + 2.0 * _werte.rand, maxf(b - 2.0 * _werte.rand, 0.0))
	custom_minimum_size = Vector2.ZERO
	size = Vector2(breite, _werte.treffer_hoehe)
	position = Vector2((b - breite) * 0.5, float(_bild.get("safe_o", 0.0)))


func _auf_tipp() -> void:
	if _sicht == null or not _sicht.tipp_wirkt(_welt_da):
		return
	menue_gewuenscht.emit(_sicht.menue_grund(true))
