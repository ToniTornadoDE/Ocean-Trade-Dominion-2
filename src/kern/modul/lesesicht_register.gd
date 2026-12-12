## Lesesichten aller Fachsysteme eines Verlaufs (ADR-0005 Abschnitt 3).
##
## PLATZHALTER: Die Story zum Register (Simulationskern Story 008 ff.) füllt es.
## Kein Snapshot, kein Zwischenspeicher.
class_name LesesichtRegister
extends RefCounted


## Lesesicht des Fachsystems mit diesem Zustandsschlüssel; null, solange keines angemeldet ist.
func sicht(_schluessel: StringName) -> Lesesicht:
	return null


## Laufzeit des Verlaufs in Spielsekunden.
func laufzeit_s() -> int:
	return 0
