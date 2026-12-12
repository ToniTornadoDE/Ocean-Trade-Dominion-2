## Unveränderliche Sicht auf einen Snapshot (ADR-0005 Abschnitt 3).
##
## PLATZHALTER: Die Lesesichten der Fachsysteme erben davon.
class_name Lesesicht
extends RefCounted

## -1, wenn aus einem [LesesichtRegister] gelesen.
var snapshot_id: int = -1
var gueltig_ab_s: int = 0
