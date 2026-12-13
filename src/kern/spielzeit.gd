## Spielzeit des Kerns in ganzen Sekunden ab UTC-Epoche (Kern Regeln 1 bis 3).
##
## Die Spielzeit läuft nie rückwärts. Die Zielzeit ist das Maximum aus Spielzeit und Uhr,
## die Abwesenheit ist [code]max(0, uhr - spielzeit)[/code]. Eine ungültige Uhr (negativ oder
## über [constant MAX_S]) liefert Spielzeit als Zielzeit und Abwesenheit 0; ob der Kern dann
## rechnet, entscheidet [Kern]. Die Klasse liest keine Uhr selbst: der Wert kommt als Parameter.
class_name Spielzeit
extends RefCounted

## Größte gültige Sekunde: 2^33 - 1 (reicht bis ins Jahr 2242).
const MAX_S: int = 8589934591

var _t: int = 0


## Startet bei [param start_s]; ein Wert außerhalb von 0 bis [constant MAX_S] wird zu 0.
func _init(start_s: int = 0) -> void:
	_t = start_s if ist_gueltig(start_s) else 0


## Gibt true zurück, wenn [param sekunde] im Bereich 0 bis [constant MAX_S] liegt.
static func ist_gueltig(sekunde: int) -> bool:
	return sekunde >= 0 and sekunde <= MAX_S


## Aktuelle Spielzeit in Sekunden.
func sekunden() -> int:
	return _t


## Setzt die Spielzeit aus einem geladenen Stand. Gibt false zurück und ändert nichts, wenn
## [param sekunde] außerhalb des Bereichs liegt oder hinter der Spielzeit zurückläge.
func uebernehmen(sekunde: int) -> bool:
	if not ist_gueltig(sekunde) or sekunde < _t:
		return false
	_t = sekunde
	return true


## Zielzeit: Maximum aus Spielzeit und [param uhr_s]; bei ungültiger Uhr die Spielzeit.
func zielzeit(uhr_s: int) -> int:
	if not ist_gueltig(uhr_s):
		return _t
	return maxi(_t, uhr_s)


## Abwesenheit in Sekunden: [code]max(0, uhr_s - spielzeit)[/code]; 0 bei ungültiger Uhr.
func abwesenheit(uhr_s: int) -> int:
	if not ist_gueltig(uhr_s):
		return 0
	return maxi(0, uhr_s - _t)


## Rückt die Spielzeit auf [param sekunde] vor. Ein kleinerer oder gleicher oder ungültiger
## Wert ändert nichts (nie rückwärts). Gibt true zurück, wenn die Spielzeit stieg.
func vorruecken_auf(sekunde: int) -> bool:
	if not ist_gueltig(sekunde) or sekunde <= _t:
		return false
	_t = sekunde
	return true


## Unabhängige Kopie mit gleichem Stand (Fork, Story 026).
func duplizieren() -> Spielzeit:
	return Spielzeit.new(_t)


## Setzt die Spielzeit auf [param start_s] zurück; nur für die Gründung einer neuen Welt, die
## die alte verwirft (Story 042). Ein ungültiger Wert wird zu 0, wie im Konstruktor.
func zuruecksetzen(start_s: int) -> void:
	_t = start_s if ist_gueltig(start_s) else 0
