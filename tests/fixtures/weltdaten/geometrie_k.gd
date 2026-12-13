## Fixture `K` der Weltdaten: eine Landmasse als Rechteck von (100,100) bis (200,500) mit den
## Häfen 1 (100,200), 2 (100,400), 3 (50,300) und 4 (250,300) (Weltdaten GDD, Acceptance
## Criteria, Fixtures; Story 016, weiterverwendet von Story 017). Konstante Daten, kein
## Dateizugriff, jeder Aufruf baut neu.
class_name GeometrieK
extends RefCounted

## Name der Landmasse.
const LANDMASSE: String = "K"
## Hafenlagen nach Kennung.
const HAFEN_1: Vector2i = Vector2i(100, 200)
const HAFEN_2: Vector2i = Vector2i(100, 400)
const HAFEN_3: Vector2i = Vector2i(50, 300)
const HAFEN_4: Vector2i = Vector2i(250, 300)


## Kurvenstück [A, K, B] mit dem Kontrollpunkt in der Mitte der Strecke (gerade Kante).
static func gerade(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var stueck: Array[Vector2i] = [a, (a + b) / 2, b]
	return stueck


## Der geschlossene Umriss der Landmasse als Dictionary mit `name` und `stuecke`,
## im Uhrzeigersinn von (100,100) aus.
static func umriss() -> Dictionary:
	var e1: Vector2i = Vector2i(100, 100)
	var e2: Vector2i = Vector2i(200, 100)
	var e3: Vector2i = Vector2i(200, 500)
	var e4: Vector2i = Vector2i(100, 500)
	return {
		"name": LANDMASSE,
		"stuecke": [gerade(e1, e2), gerade(e2, e3), gerade(e3, e4), gerade(e4, e1)],
	}


## Hafenlagen als Dictionary Kennung -> Position.
static func haefen() -> Dictionary:
	return {1: HAFEN_1, 2: HAFEN_2, 3: HAFEN_3, 4: HAFEN_4}
