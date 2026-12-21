## Bögen der Karte als Polylinie mit Bogenlängen-Tabelle (Karte Regel 9, Formel `rumpf_ort`; Weltdaten Formel
## `kartenlaenge`; Story karte/004).
##
## Ein Bogen der Weltdaten ist eine quadratische Kurve `Q(t) = (1−t)²·A + 2(1−t)t·K + t²·B`, in `segmente` 64 gleiche
## Parameterschritte zerlegt (wie `kartenlaenge`). Die Karte rechnet Orte auf der **Bogenlänge** dieser Polylinie, nicht
## beim Kurvenparameter, damit die Fahrt gleichmäßig ist. Eigene Tabelle statt `Curve2D`: keine Back-Auflösung, bitgleich
## auf allen Plattformen. Reine Funktionen, kein Zustand.
class_name KarteBogen
extends RefCounted

## Teilstücke je Bogen (Weltdaten, constant).
const SEGMENTE: int = 64


## Polylinie eines Bogens von [param a] über den Kontrollpunkt [param k] nach [param b] mit [param segmente] Teilstücken.
static func polylinie(a: Vector2, k: Vector2, b: Vector2, segmente: int = SEGMENTE) -> PackedVector2Array:
	var aus: PackedVector2Array = PackedVector2Array()
	var n: int = maxi(1, segmente)
	aus.resize(n + 1)
	for i: int in n + 1:
		var t: float = float(i) / float(n)
		var u: float = 1.0 - t
		aus[i] = u * u * a + 2.0 * u * t * k + t * t * b
	return aus


## Gerade von [param a] nach [param b]: Rückfall, wenn Darstellungsdaten eines Paars fehlen (Edge Cases „Daten“).
static func gerade(a: Vector2, b: Vector2) -> PackedVector2Array:
	return PackedVector2Array([a, b])


## Summe der Teilstücklängen von [param punkte]; 0 bei weniger als zwei Punkten.
static func laenge(punkte: PackedVector2Array) -> float:
	var summe: float = 0.0
	for i: int in range(1, punkte.size()):
		summe += punkte[i - 1].distance_to(punkte[i])
	return summe


## Punkt bei Bogenlänge [param l] ab dem ersten Punkt, auf [code][0, laenge][/code] geklemmt. Leere Polylinie: (0, 0).
static func punkt_bei(punkte: PackedVector2Array, l: float) -> Vector2:
	if punkte.is_empty():
		return Vector2.ZERO
	var rest: float = maxf(0.0, l)
	for i: int in range(1, punkte.size()):
		var stueck: float = punkte[i - 1].distance_to(punkte[i])
		if rest <= stueck and stueck > 0.0:
			return punkte[i - 1].lerp(punkte[i], rest / stueck)
		rest -= stueck
	return punkte[punkte.size() - 1]


## Fahrtrichtung (Einheitsvektor) bei Bogenlänge [param l]; [constant Vector2.RIGHT] ohne Länge.
static func richtung_bei(punkte: PackedVector2Array, l: float) -> Vector2:
	var rest: float = maxf(0.0, l)
	var letzte: Vector2 = Vector2.RIGHT
	for i: int in range(1, punkte.size()):
		var d: Vector2 = punkte[i] - punkte[i - 1]
		var stueck: float = d.length()
		if stueck > 0.0:
			letzte = d / stueck
			if rest <= stueck:
				return letzte
		rest -= stueck
	return letzte
