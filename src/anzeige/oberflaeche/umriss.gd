## Zeichenhilfen der Oberfläche: Umriss mit runden Ecken in beliebiger Strichstärke ([StyleBoxFlat] kennt nur ganze
## Zahlen) und die zitierte Engpass-Raute der Karte in Titel und Liste (UX `design/ux/brennpunkt.md`).
class_name EoUmriss
extends RefCounted

## Teilstriche je Ecke.
const ECKE_TEILE: int = 10


## Zeichnet auf [param ziel] den Umriss von [param r] mit Radius [param radius] und Stärke [param breite] in
## [param farbe]; der Strich liegt ganz im Rechteck.
static func zeichnen(ziel: CanvasItem, r: Rect2, radius: float, breite: float, farbe: Color) -> void:
	var innen: Rect2 = r.grow(-breite * 0.5)
	if innen.size.x <= 0.0 or innen.size.y <= 0.0:
		return
	var rad: float = minf(maxf(radius - breite * 0.5, 0.0), minf(innen.size.x, innen.size.y) * 0.5)
	var ecken: Array[Vector2] = [innen.position + Vector2(rad, rad), Vector2(innen.end.x - rad, innen.position.y + rad),
			innen.end - Vector2(rad, rad), Vector2(innen.position.x + rad, innen.end.y - rad)]
	var punkte := PackedVector2Array()
	for i: int in ecken.size():
		for t: int in ECKE_TEILE + 1:
			punkte.append(ecken[i] + Vector2.from_angle(PI + (float(i) + float(t) / ECKE_TEILE) * PI * 0.5) * rad)
	punkte.append(punkte[0])
	ziel.draw_polyline(punkte, farbe, breite, true)


## Zeichnet auf [param ziel] die gekerbte Zinnober-Raute mit Mitte [param mitte] in der Größe von [param werte]; Farben
## und Kerbe kommen aus [param marke] (Werte der Karte).
static func raute(ziel: CanvasItem, mitte: Vector2, werte: EoFeldWerte, marke: KarteWerte) -> void:
	var kerbe: float = marke.marke_kerbe * werte.marke / marke.marke_mass
	var punkte: PackedVector2Array = EbeneEngpass.umriss(mitte, Vector2.UP, werte.marke, kerbe)
	ziel.draw_polyline(punkte, marke.knochen_1, 2.0 * werte.marke_rand, true)
	punkte.remove_at(punkte.size() - 1)
	ziel.draw_colored_polygon(punkte, marke.zinnober)
