## Kennung einer Reise oder Überführung (Schiffe und Reisen Regel 1, 12; Simulationskern Regel 16).
##
## Wert aus der `quelle` des Schiffs und einem Zähler je Schiff, 0 bis 2^32−1. Ganzzahlen nur.
class_name ReiseKennung
extends RefCounted

## `quelle` des Schiffs.
var quelle: int = 0
## Zähler je Schiff.
var zaehler: int = 0


## Baut eine Kennung.
static func neu(p_quelle: int, p_zaehler: int) -> ReiseKennung:
	var k: ReiseKennung = ReiseKennung.new()
	k.quelle = p_quelle
	k.zaehler = p_zaehler
	return k


## Wahr, wenn `quelle` und Zähler im erlaubten Bereich liegen.
func gueltig() -> bool:
	return Kennungen.quelle_gueltig(quelle) and zaehler >= 0 and zaehler <= Kennungen.ZAEHLER_MAX


## Wahr, wenn beide Kennungen dieselbe Reise nennen.
func gleich(andere: ReiseKennung) -> bool:
	return quelle == andere.quelle and zaehler == andere.zaehler
