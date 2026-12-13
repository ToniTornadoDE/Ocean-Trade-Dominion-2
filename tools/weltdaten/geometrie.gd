## Reine Geometrie-Funktionen des Bauwerkzeugs (Weltdaten Story 014, GDD Formeln
## Kartenlänge und Startwert einer Distanz). Läuft nie auf dem Gerät.
##
## Fließkomma ist hier zulässig: IEEE-754-Double, nur + - * / und sqrt, feste
## Summationsreihenfolge, einmaliges Runden am Ende. Kein `Vector2` (Single).
class_name Geometrie
extends RefCounted


## Rundet auf die nächste Ganzzahl, Halbe aufwärts: floor(x + 0,5).
static func runden(x: float) -> int:
	return int(floor(x + 0.5))


## Ungerundete Länge eines quadratischen Bézier-Bogens [A, K, B] in dp,
## als Summe von `segmente` Sehnen. Summe von i = 0 aufwärts.
## Bei `segmente` unter 1 meldet `push_error`, und das Ergebnis ist 0.
static func roh_laenge(bogen: Array[Vector2i], segmente: int) -> float:
	if segmente < 1:
		push_error("Geometrie: segmente muss mindestens 1 sein")
		return 0.0
	var ax: float = float(bogen[0].x)
	var ay: float = float(bogen[0].y)
	var kx: float = float(bogen[1].x)
	var ky: float = float(bogen[1].y)
	var bx: float = float(bogen[2].x)
	var by: float = float(bogen[2].y)
	var summe: float = 0.0
	var px: float = ax
	var py: float = ay
	for i: int in range(1, segmente + 1):
		var t: float = float(i) / float(segmente)
		var u: float = 1.0 - t
		var w0: float = u * u
		var w1: float = 2.0 * u * t
		var w2: float = t * t
		var qx: float = w0 * ax + w1 * kx + w2 * bx
		var qy: float = w0 * ay + w1 * ky + w2 * by
		var dx: float = qx - px
		var dy: float = qy - py
		summe += sqrt(dx * dx + dy * dy)
		px = qx
		py = qy
	return summe


## Kartenlänge eines Pfads aus einem oder zwei Bögen in 0,01 dp.
## `boegen` ist ein Array aus Bögen, jeder ein `Array[Vector2i]` [A, K, B].
## Die Bogenlängen werden addiert und erst danach einmal gerundet.
static func kartenlaenge(boegen: Array, segmente: int) -> int:
	var summe: float = 0.0
	for eintrag: Variant in boegen:
		var bogen: Array[Vector2i] = []
		bogen.assign(eintrag as Array)
		summe += roh_laenge(bogen, segmente)
	return runden(100.0 * summe)


## Startwert einer Distanz in sm: rund_div(sm_je_dp * kartenlaenge, 100),
## Halbe von null weg (bei positiven Werten also aufwärts). Die Handarbeit
## (Runden auf 5, Dreiecksregel) gehört nicht hierher.
static func distanz_start(kartenlaenge_wert: int, sm_je_dp: int) -> int:
	return Festkomma.rund_div(sm_je_dp * kartenlaenge_wert, 100, Fehlerzaehler.new())
