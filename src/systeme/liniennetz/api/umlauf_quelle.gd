## Port: liefert die Umlaufzeit einer Hafenfolge (Liniennetz Story 021, ADR-0005 §8, Richtung
## "Liniennetz liest `umlauf_s` bei Schiffe", Nachtrag 2026-12-12).
##
## Das Liniennetz definiert den Port, Schiffe und Reisen setzt ihn um (Schiffe Story 035).
## Das Liniennetz kennt nur diese Klasse, nie die Umsetzung. Die Rechnung
## `umlauf_s = 2 · Σ reise_s + 2 · (haefen − 1) · halt_s` samt Reisezeit je Abschnitt, `halt_s`
## und Wahl der Bezugsklasse gehört Schiffe und Reisen. Die Methode ist eine reine Funktion:
## sie ändert keinen Zustand und lässt Zähler und Zufallsindex unberührt.
##
## Fehlerwert: [constant KEINE]. Er gilt bei weniger als 2 Häfen und bei einem unbekannten Hafen.
@abstract
class_name UmlaufQuelle
extends RefCounted

## Fehlerwert von [method umlauf_s] (gleich `KEINE` des Kerns).
const KEINE: int = -1

## Bezugsklasse "keine angegeben", etwa für eine noch nicht angelegte Linie. Die Umsetzung nimmt
## dann den Küstenfrachter (GDD Liniennetz und Takt, Bezugsklasse).
const OHNE_KLASSE: int = 0


## Umlaufzeit in Sekunden für die Hafenfolge [param haefen] mit der Klasse [param bezugsklasse]
## (Kennung der Schiffsklasse, oder [constant OHNE_KLASSE]); [constant KEINE] bei einem Fehler.
@abstract func umlauf_s(haefen: Array[int], bezugsklasse: int) -> int
