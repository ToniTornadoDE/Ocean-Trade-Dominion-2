## `PG-Double` der Tests zur Test-Messung: Flag „vollständig“ je Eingriffs-ID, wie es die Prognose-Ablage liefert.
class_name PgDouble
extends RefCounted

var _vollstaendig: Dictionary = {}


## Legt den Eintrag für [param id] mit [param vollstaendig] an.
func setzen(id: int, vollstaendig: bool) -> void:
	_vollstaendig[id] = vollstaendig


## 1 bei vollständigem Eintrag, sonst 0 (auch ohne Eintrag).
func vollstaendig(id: int) -> int:
	return 1 if _vollstaendig.get(id, false) else 0
