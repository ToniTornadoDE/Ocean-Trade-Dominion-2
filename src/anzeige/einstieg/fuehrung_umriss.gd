## Umriss um ein Element der Oberfläche (einstieg/014; UX-Spec `einstieg.md`, „Hervorhebung 17“, EI-UX-AC-9): geschlossene
## Linie in Knochenweiß mit festem Abstand. [signal Oberflaeche.hervorhebung_gewechselt] meldet das Ziel nur; gezeichnet wird
## der Umriss hier, über Leiste und Hinweisband.
class_name FuehrungUmriss
extends Control

var _werte: TextkarteWerte
var _ziel: Rect2 = Rect2()
var _dauer_ms: float = 0.0
var _radius: float = 0.0
var _vergangen_ms: float = 0.0


## Setzt Farbe, Strich und Abstand aus [param werte].
func einrichten(werte: TextkarteWerte) -> void:
	_werte = werte
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Fester Eckenradius [param radius] in dp; ohne Aufruf sind die Enden rund.
func radius_setzen(radius: float) -> void:
	_radius = radius
	queue_redraw()


## Der nächste Umriss blendet in [param dauer_ms] ein; 0 zeigt ihn sofort.
func einblenden(dauer_ms: float) -> void:
	_dauer_ms = dauer_ms
	_vergangen_ms = 0.0
	fortschreiben(0.0)


## Schreibt das Einblenden um [param ms] fort.
func fortschreiben(ms: float) -> void:
	_vergangen_ms = minf(_dauer_ms, _vergangen_ms + ms)
	modulate.a = _vergangen_ms / _dauer_ms if _dauer_ms > 0.0 else 1.0


## Legt den Umriss um [param rechteck] in Bildschirm-dp; ein leeres Rechteck nimmt ihn weg.
func ziel_setzen(rechteck: Rect2) -> void:
	if rechteck == _ziel:
		return
	_ziel = rechteck
	queue_redraw()


## Das umgebene Rechteck; leer ohne Umriss.
func ziel() -> Rect2:
	return _ziel


## Außenkante des Umrisses; leer ohne Umriss.
func aussen() -> Rect2:
	return _ziel.grow(_werte.umriss_abstand + _werte.umriss_strich) if _ziel.has_area() else Rect2()


func _process(delta: float) -> void:
	if _vergangen_ms < _dauer_ms:
		fortschreiben(delta * 1000.0)


func _draw() -> void:
	if not _ziel.has_area():
		return
	var kasten: StyleBoxFlat = StyleBoxFlat.new()
	kasten.draw_center = false
	kasten.border_color = _werte.umriss
	kasten.set_border_width_all(int(_werte.umriss_strich))
	# Leiste und Band haben runde Enden; der Umriss folgt ihnen im festen Abstand.
	kasten.set_corner_radius_all(int(_radius if _radius > 0.0 else aussen().size.y * 0.5))
	draw_style_box(kasten, aussen())
