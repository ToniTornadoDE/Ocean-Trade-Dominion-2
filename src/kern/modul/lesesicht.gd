## Unveränderliche Sicht auf einen Snapshot (ADR-0005 Abschnitt 3).
##
## Die Lesesichten der Fachsysteme erben davon; das [LesesichtRegister] baut sie über [method Fachsystem.lesesicht].
class_name Lesesicht
extends RefCounted

## -1, wenn aus einem [LesesichtRegister] gelesen.
var snapshot_id: int = -1
var gueltig_ab_s: int = 0
