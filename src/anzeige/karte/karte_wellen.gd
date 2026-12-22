## Gemeinsame Geometrie aller Heckwellen eines Bildes (Story 018, Schiffe AC-62: Draw-Calls je Bild steigen mit Heckwelle
## um höchstens 1). Die Marken bleiben einzelne Einträge der [Zeichenliste] (Abdeckung, Treffer und Zählung je Rumpf); erst
## beim Zeichnen fasst [method bauen] sie zu einem Dreiecks-Array zusammen, das die Karte mit genau einem Aufruf
## `RenderingServer.canvas_item_add_triangle_array` zeichnet. Ein Strich ist dasselbe Rechteck wie `draw_line` mit Breite
## `strich`, ein Punkt ein Kreis mit Durchmesser `groesse`. Die Farbe je Marke ist die des Eintrags mit derselben
## Abdeckungs-Mischung wie bei einzelnen Einträgen (Regel 12).
class_name KarteWellen
extends RefCounted

## Ecken eines Punkts der Heckwelle (Kreis von 2 dp; mehr Ecken ändern kein Bildpixel).
const PUNKT_ECKEN: int = 16

## Eckpunkte aller Dreiecke in dp.
var punkte: PackedVector2Array = PackedVector2Array()
## Farbe je Eckpunkt.
var farben: PackedColorArray = PackedColorArray()
## Je drei Indizes in [member punkte] bilden ein Dreieck.
var indizes: PackedInt32Array = PackedInt32Array()
## Zahl der aufgenommenen Marken.
var marken: int = 0


## true für die Formen der Heckwelle ([constant Zeichenliste.FORM_WELLE_STRICH], [constant Zeichenliste.FORM_WELLE_PUNKT]).
static func ist_welle(form: StringName) -> bool:
	return form == Zeichenliste.FORM_WELLE_STRICH or form == Zeichenliste.FORM_WELLE_PUNKT


## Baut die gemeinsame Geometrie aus allen Wellen-Einträgen von [param eintraege] (andere Formen bleiben außen vor).
## [param petrol] ist der Grund, mit dem die Abdeckung eines Eintrags mischt.
static func bauen(eintraege: Array[Zeichenliste.Eintrag], petrol: Color) -> KarteWellen:
	var g: KarteWellen = KarteWellen.new()
	for e: Zeichenliste.Eintrag in eintraege:
		if not ist_welle(e.form) or e.punkte.size() < 2:
			continue
		var farbe: Color = e.farbe
		if e.abdeckung > 0.0:
			farbe = Color(e.farbe.lerp(petrol, e.abdeckung), e.farbe.a)
		var mitte: Vector2 = e.punkte[0] + e.punkte[1]
		if e.form == Zeichenliste.FORM_WELLE_STRICH:
			if e.punkte[1] == Vector2.ZERO:
				continue
			g._strich(mitte, e.punkte[1].normalized(), e.groesse, e.strich, farbe)
		else:
			g._punkt(mitte, e.groesse * 0.5, farbe)
		g.marken += 1
	return g


## true, wenn es nichts zu zeichnen gibt.
func leer() -> bool:
	return indizes.is_empty()


# Rechteck der Länge [param laenge] entlang [param richtung] und der Breite [param breite] um [param mitte].
func _strich(mitte: Vector2, richtung: Vector2, laenge: float, breite: float, farbe: Color) -> void:
	var l: Vector2 = richtung * laenge * 0.5
	var b: Vector2 = richtung.orthogonal() * breite * 0.5
	var i: int = punkte.size()
	punkte.append_array(PackedVector2Array([mitte - l + b, mitte + l + b, mitte + l - b, mitte - l - b]))
	for k: int in 4:
		farben.append(farbe)
	indizes.append_array(PackedInt32Array([i, i + 1, i + 2, i, i + 2, i + 3]))


# Kreis als Fächer um [param mitte] mit Halbmesser [param r].
func _punkt(mitte: Vector2, r: float, farbe: Color) -> void:
	var i: int = punkte.size()
	punkte.append(mitte)
	farben.append(farbe)
	for k: int in PUNKT_ECKEN:
		var w: float = TAU * float(k) / float(PUNKT_ECKEN)
		punkte.append(mitte + Vector2(cos(w), sin(w)) * r)
		farben.append(farbe)
	for k: int in PUNKT_ECKEN:
		indizes.append_array(PackedInt32Array([i, i + 1 + k, i + 1 + (k + 1) % PUNKT_ECKEN]))
