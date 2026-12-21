## Zustand des Ausschnitts der Karte: Übersicht oder Nahsicht, Versatz der Nahsicht und ein laufender Wechsel (Karte
## Regeln 4, 5 und 14; States and Transitions „Ausschnitt“; Story karte/007, Grundlage für Story 010).
##
## Reiner Darstellungszustand. Story 007 braucht davon: ob die Nahsicht steht (nur dort wird gezogen), den Versatz, dem der
## Finger 1:1 folgt, und „ein Tipp während eines Übergangs springt ans Ende“. Story 010 ergänzt die Mitte der Nahsicht im
## Referenzraum: Sie bleibt bei geändertem Bildmaß, Ziehen verschiebt sie. Die Rufe `nah`/`welt` wertet [Karte] aus.
class_name KarteAusschnitt
extends RefCounted

## Ausschnitt-Zustand am Ende des laufenden bzw. letzten Wechsels: `true` Nahsicht, `false` Übersicht.
var nah: bool = false
## Bildlage der Referenz-Ecke (0, 0) in der Nahsicht in dp (Formel `nah_versatz`).
var versatz_nah: Vector2 = Vector2.ZERO
## Referenzlage in der Mitte der Kartenfläche in der Nahsicht (Regel 5; Story 010).
var mitte: Vector2 = KarteFormeln.REFERENZ * 0.5

var _dauer_ms: int = 0
var _vergangen_ms: int = 0


## Beginnt einen Wechsel auf [param ziel_nah] über [param dauer_ms] (250 ms für Nah/Welt). [member nah] steht sofort auf dem
## Ziel; [method anteil] beschreibt den Fortschritt.
func wechsel_beginnen(ziel_nah: bool, dauer_ms: int) -> void:
	nah = ziel_nah
	_dauer_ms = maxi(0, dauer_ms)
	_vergangen_ms = 0


## Lässt [param ms] sichtbare Zeit vergehen.
func fortschreiten(ms: int) -> void:
	if laeuft():
		_vergangen_ms = mini(_dauer_ms, _vergangen_ms + maxi(0, ms))


## `true`, solange ein Wechsel läuft.
func laeuft() -> bool:
	return _vergangen_ms < _dauer_ms


## Fortschritt des Wechsels in [code][0, 1][/code]; 1 ohne Wechsel.
func anteil() -> float:
	return 1.0 if not laeuft() else float(_vergangen_ms) / float(_dauer_ms)


## Springt ans Ende des laufenden Wechsels: Es steht sofort das Endbild (Edge Cases „Eingabe“, AC-22).
func ans_ende() -> void:
	_vergangen_ms = _dauer_ms


## Fortschritt mit ease-out (kubisch) für die Lage im Wechsel.
func anteil_weich() -> float:
	var a: float = anteil()
	return 1.0 - pow(1.0 - a, 3.0)
