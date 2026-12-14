## Geprüfte Stellschrauben der Klasse B von Brennpunkte und Maßnahmen (Brennpunkte Story 001,
## ADR-0004 Abschnitte 5 und 6, TR-brennpunkte-010). Schreibgeschütztes Objekt: Es gibt keinen Setter,
## der `RegeldatenLader` baut es einmal aus geprüften Werten. Die übrigen Stories erhalten es per Konstruktor.
## Die Werte kommen aus `vorgaben.json` oder der aktiven `stellschrauben.json`, nie aus Literalen im Code.
class_name BrennpunkteRegeln
extends RefCounted

## Höchstzahl gemeldeter Brennpunkte je Besitzer.
var brennpunkt_max: int:
	get:
		return _brennpunkt_max
## Höchstzahl angebotener Maßnahmen je Brennpunkt.
var massnahmen_je_brennpunkt: int:
	get:
		return _massnahmen_je_brennpunkt
## Frachtberg-Schwelle in Promille einer Schiffsladung.
var frachtberg_pm: int:
	get:
		return _frachtberg_pm
## Füllung in Promille, unter der eine Linie als leer gilt.
var leer_schwelle_pm: int:
	get:
		return _leer_schwelle_pm
## Mindestzahl der Schiffe in Fahrt für „Leere Linie“.
var leer_min_schiffe: int:
	get:
		return _leer_min_schiffe

var _brennpunkt_max: int = 0
var _massnahmen_je_brennpunkt: int = 0
var _frachtberg_pm: int = 0
var _leer_schwelle_pm: int = 0
var _leer_min_schiffe: int = 0


## Baut das Objekt aus fünf geprüften Ganzzahlen. Prüfen tut der Lader, nicht dieser Konstruktor.
func _init(p_brennpunkt_max: int, p_massnahmen_je_brennpunkt: int, p_frachtberg_pm: int,
		p_leer_schwelle_pm: int, p_leer_min_schiffe: int) -> void:
	_brennpunkt_max = p_brennpunkt_max
	_massnahmen_je_brennpunkt = p_massnahmen_je_brennpunkt
	_frachtberg_pm = p_frachtberg_pm
	_leer_schwelle_pm = p_leer_schwelle_pm
	_leer_min_schiffe = p_leer_min_schiffe
