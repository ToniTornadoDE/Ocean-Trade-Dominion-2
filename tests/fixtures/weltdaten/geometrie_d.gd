## Fixture `D` der Weltdaten: drei Häfen auf einer Geraden mit geraden Bögen (Weltdaten GDD,
## Acceptance Criteria, Fixtures; Story 015). Konstante Daten, kein Dateizugriff.
## Die Sehnen betragen 185, 220 und 405 dp, also Längen 18500, 22000 und 40500; die
## Distanzen 185, 220, 405 und 406 liegen alle im Band bei `toleranz_pm` 150.
class_name GeometrieD
extends RefCounted

const HAFEN_1: Vector2i = Vector2i(100, 100)
const HAFEN_2: Vector2i = Vector2i(100, 285)
const HAFEN_3: Vector2i = Vector2i(100, 505)


## Hafenlagen als Dictionary Kennung -> Position.
static func haefen() -> Dictionary:
	return {1: HAFEN_1, 2: HAFEN_2, 3: HAFEN_3}


## Kartenlängen je Paar (Vector2i(min, max) -> 0,01 dp), aus geraden Bögen gerechnet.
static func laengen() -> Dictionary:
	var h: Dictionary = haefen()
	var ergebnis: Dictionary = {}
	for paar: Vector2i in [Vector2i(1, 2), Vector2i(2, 3), Vector2i(1, 3)]:
		var a: Vector2i = h[paar.x] as Vector2i
		var b: Vector2i = h[paar.y] as Vector2i
		var bogen: Array[Vector2i] = [a, (a + b) / 2, b]
		ergebnis[paar] = Geometrie.kartenlaenge([bogen], 64)
	return ergebnis


## Distanzen mit d(1,2) = 185, d(2,3) = 220 und d(1,3) = `d13`.
static func distanzen(d13: int) -> Dictionary:
	return {Vector2i(1, 2): 185, Vector2i(2, 3): 220, Vector2i(1, 3): d13}
