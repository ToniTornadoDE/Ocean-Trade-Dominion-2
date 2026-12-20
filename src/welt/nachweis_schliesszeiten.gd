## Schließzeiten des Nachweises für die Darstellung (ADR-0013 Entscheidung 3; Klasse B, Story nachweis/001): die Haltezeit
## `schliessen_halten_ms` und die Höchstzeiten `schliessen_max_ms` für ein und für zwei Fenster. Unveränderlich nach dem Bau, nur
## Getter. Der Lader baut das Objekt aus den geltenden Werten; der Host reicht es an Einstieg und Karte, nie an Kern,
## Fachsysteme, Nachweis oder Spielstand. Die Formel der Wartezeit gehört dem Einstieg, die Schließ-Folge der Karte.
class_name NachweisSchliesszeiten
extends RefCounted

var _halten_ms: int = 0
var _max_ein_fenster_ms: int = 0
var _max_zwei_fenster_ms: int = 0


func _init(p_halten_ms: int, p_max_ein_fenster_ms: int, p_max_zwei_fenster_ms: int) -> void:
	_halten_ms = p_halten_ms
	_max_ein_fenster_ms = p_max_ein_fenster_ms
	_max_zwei_fenster_ms = p_max_zwei_fenster_ms


## Haltezeit der geschlossenen Striche in Millisekunden (250 bis 600, Start 400).
func halten_ms() -> int:
	return _halten_ms


## Höchstzeit des Schließens bei einem Fenster in Millisekunden (700 bis 1 600, Start 1 000).
func max_ein_fenster_ms() -> int:
	return _max_ein_fenster_ms


## Höchstzeit des Schließens bei zwei Fenstern in Millisekunden (1 200 bis 2 400, Start 1 600).
func max_zwei_fenster_ms() -> int:
	return _max_zwei_fenster_ms
