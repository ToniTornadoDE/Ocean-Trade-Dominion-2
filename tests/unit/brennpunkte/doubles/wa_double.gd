## `WA-Double` (Wirtschaft) für Brennpunkte: Kontostand je Besitzer. Reiner Wert, ohne Eintrag 0.
class_name BmWaDouble
extends RefCounted

var _konto: Dictionary[int, int] = {}


func kontostand_setzen(besitzer: int, betrag: int) -> void:
	_konto[besitzer] = betrag


## Kontostand des Besitzers; 0 ohne Eintrag.
func kontostand(besitzer: int) -> int:
	return _konto.get(besitzer, 0)
