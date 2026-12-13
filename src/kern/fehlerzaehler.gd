## Fehlerzähler E des Kerns (GDD Regel 7, Story 002).
##
## Steigt bei Überlauf und Division durch null und sättigt bei GRENZE (2^63−1).
## Das Objekt liegt im Zustand, nicht in einer statischen Variable: jeder Fork
## bekommt einen eigenen Zähler und zählt unabhängig vom Hauptverlauf.
class_name Fehlerzaehler
extends RefCounted

## Größter Wert eines Zählers und größte Ganzzahl des Kerns, 2^63−1.
const GRENZE: int = 9223372036854775807

## Aktueller Stand von E, von 0 bis GRENZE.
var wert: int = 0


## Erhöht E um 1. Bei GRENZE bleibt E stehen (Sättigung, kein Überlauf).
func erhoehen() -> void:
	if wert < GRENZE:
		wert += 1


## Unabhängige Kopie mit gleichem Stand (Fork, Story 026).
func duplizieren() -> Fehlerzaehler:
	var kopie: Fehlerzaehler = Fehlerzaehler.new()
	kopie.wert = wert
	return kopie
