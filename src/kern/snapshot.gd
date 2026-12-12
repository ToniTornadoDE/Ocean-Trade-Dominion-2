## Unveränderlicher Stand eines Verlaufs am Ende einer Scheibe (ADR-0007 Key Interfaces).
##
## PLATZHALTER: Nur die Felder der ADR. Die Story, die den Snapshot baut
## (Simulationskern Story 025), ergänzt die Lesesichten.
class_name Snapshot
extends RefCounted

## Streng steigend je Verlauf; nie -1.
var snapshot_id: int = 0
## Spielzeit des Stands in Sekunden.
var spielzeit_s: int = 0
