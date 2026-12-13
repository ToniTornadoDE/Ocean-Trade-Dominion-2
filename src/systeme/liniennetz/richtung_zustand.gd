## Zustand einer Linie in einer Richtung (Liniennetz Story 003, GDD Core Rule 1 und 8).
##
## Hält `letzte_abfahrt` (Spielzeit der letzten Reservierung) und `letzte_gefahren` (Spielzeit der
## letzten tatsächlich gefahrenen Abfahrt), beide [constant KEINE] bis zur ersten, sowie das Fenster
## `abstaende` gefahrener Abstände in Sekunden. Die Länge des Fensters begrenzt Story 013.
class_name RichtungZustand
extends RefCounted

## Wert für "noch nie" bei Zeitfeldern; nie als Literal im Code verwenden.
const KEINE: int = -1

## Spielzeit der letzten Reservierung, sonst [constant KEINE].
var letzte_abfahrt: int = KEINE
## Spielzeit der letzten gefahrenen Abfahrt, sonst [constant KEINE].
var letzte_gefahren: int = KEINE
## Abstände gefahrener Abfahrten in Sekunden, älteste zuerst.
var abstaende: Array[int] = []


## Liefert eine unabhängige Kopie. Das Fenster hat nur `int`-Elemente, `duplicate()` genügt.
func kopieren() -> RichtungZustand:
	var kopie: RichtungZustand = RichtungZustand.new()
	kopie.letzte_abfahrt = letzte_abfahrt
	kopie.letzte_gefahren = letzte_gefahren
	kopie.abstaende = abstaende.duplicate()
	return kopie
