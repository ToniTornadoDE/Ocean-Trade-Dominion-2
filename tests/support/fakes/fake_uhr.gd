## Fake-Uhr für Tests (ADR-0008 §3, Story 009).
##
## Liefert eine vom Test gesetzte ganzzahlige Sekunde. Sie kennt keine echte
## Zeit und springt auf Wunsch vorwärts, rückwärts und auf ungültige Werte
## (zum Beispiel -1 und 2^33; Kern AC-01, AC-25, AC-26).
class_name FakeUhr
extends UhrPort

## Aktuelle Sekunde, die jetzt_s() liefert.
var _sekunde: int = 0
## Anzahl der Aufrufe von jetzt_s(); Tests prüfen damit, ob der Kern die Uhr liest.
var _aufrufe: int = 0


## Erzeugt eine Uhr, die auf [param start_s] steht.
func _init(start_s: int = 0) -> void:
	_sekunde = start_s


## Liefert die gesetzte Sekunde und zählt den Aufruf.
func jetzt_s() -> int:
	_aufrufe += 1
	return _sekunde


## Setzt die Sekunde auf einen beliebigen Wert, auch ungültige (-1, 2^33).
func setzen(sekunde: int) -> void:
	_sekunde = sekunde


## Springt um [param delta_s] Sekunden vorwärts.
func vorwaerts(delta_s: int) -> void:
	_sekunde += delta_s


## Springt um [param delta_s] Sekunden rückwärts.
func rueckwaerts(delta_s: int) -> void:
	_sekunde -= delta_s


## Liefert, wie oft jetzt_s() aufgerufen wurde.
func aufrufe() -> int:
	return _aufrufe
