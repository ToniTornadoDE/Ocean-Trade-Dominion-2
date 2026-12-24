## Gemeinsame Geometrie einer Zier der Karte (Karte Regel 17; Stories karte/027, 028): Rechtecke und Striche als ein
## Dreiecks-Array, das mit genau einem Aufruf `RenderingServer.canvas_item_add_triangle_array` gezeichnet wird. Alle Lagen
## in Bild-dp. Zier steht nie in der [Zeichenliste].
class_name KarteZierNetz
extends RefCounted

## Eckpunkte aller Dreiecke in dp.
var punkte: PackedVector2Array = PackedVector2Array()
## Farbe je Eckpunkt.
var farben: PackedColorArray = PackedColorArray()
## Je drei Indizes in [member punkte] bilden ein Dreieck.
var indizes: PackedInt32Array = PackedInt32Array()


## true, wenn es nichts zu zeichnen gibt.
func leer() -> bool:
	return indizes.is_empty()


## Fügt das Viereck [param a], [param b], [param c], [param d] (Umlauf) in [param farbe] an.
func viereck(a: Vector2, b: Vector2, c: Vector2, d: Vector2, farbe: Color) -> void:
	var i: int = punkte.size()
	punkte.append_array(PackedVector2Array([a, b, c, d]))
	for k: int in 4:
		farben.append(farbe)
	indizes.append_array(PackedInt32Array([i, i + 1, i + 2, i, i + 2, i + 3]))


## Fügt einen Strich von [param a] nach [param b] mit der Breite [param breite] an; ohne Länge entfällt er.
func strich(a: Vector2, b: Vector2, breite: float, farbe: Color) -> void:
	if a == b:
		return
	var n: Vector2 = (b - a).normalized().orthogonal() * breite * 0.5
	viereck(a + n, b + n, b - n, a - n, farbe)


## Fügt das achsparallele Rechteck [param r] an.
func rechteck(r: Rect2, farbe: Color) -> void:
	viereck(r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), farbe)


## Zeichnet alles auf [param ziel] (nur während dessen `draw`).
func zeichnen(ziel: CanvasItem) -> void:
	if not leer():
		RenderingServer.canvas_item_add_triangle_array(ziel.get_canvas_item(), indizes, punkte, farben)
