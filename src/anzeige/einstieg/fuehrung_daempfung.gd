## Dämpfung des Brennpunkt-Sheets in T2-2 (einstieg/019; UX-Spec `einstieg.md`, „Sheet in T2-2 gedämpft“, EI-UX-AC-11): eine
## halb deckende Fläche über dem Sheet mit einem freien Rechteck um die hervorgehobene Zeile, ohne weichen Rand.
class_name FuehrungDaempfung
extends Control

var _farbe: Color
var _flaeche: Rect2 = Rect2()
var _frei: Rect2 = Rect2()


## Setzt Farbe samt Deckkraft aus [param werte].
func einrichten(werte: TextkarteWerte) -> void:
	_farbe = Color(werte.schrift, werte.sheet_deckkraft)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Deckt [param flaeche] bis auf [param frei]; eine leere Fläche nimmt die Dämpfung weg.
func setzen(flaeche: Rect2, frei: Rect2) -> void:
	if flaeche == _flaeche and frei == _frei:
		return
	_flaeche = flaeche
	_frei = frei
	queue_redraw()


## Die gedeckten Rechtecke, ohne Überlappung.
func teile() -> Array[Rect2]:
	var alle: Array[Rect2] = []
	var loch: Rect2 = _flaeche.intersection(_frei)
	if not loch.has_area():
		alle = [_flaeche]
	else:
		alle = [
			Rect2(_flaeche.position, Vector2(_flaeche.size.x, loch.position.y - _flaeche.position.y)),
			Rect2(_flaeche.position.x, loch.position.y, loch.position.x - _flaeche.position.x, loch.size.y),
			Rect2(loch.end.x, loch.position.y, _flaeche.end.x - loch.end.x, loch.size.y),
			Rect2(_flaeche.position.x, loch.end.y, _flaeche.size.x, _flaeche.end.y - loch.end.y),
		]
	return alle.filter(func(r: Rect2) -> bool: return r.has_area())


func _draw() -> void:
	for r: Rect2 in teile():
		draw_rect(r, _farbe)
