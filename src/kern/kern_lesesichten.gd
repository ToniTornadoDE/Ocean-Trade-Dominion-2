## Lesesicht-Register des Kerns: meldet die Spielzeit des Verlaufs als [method laufzeit_s].
##
## Fachsysteme planen beim Gründen ihre ersten Ereignisse relativ zur Laufzeit (fracht/026 AC-B2). Das
## Basisregister liefert 0; dann lägen die Ereignisse weit vor der Spielzeit.
class_name KernLesesichten
extends LesesichtRegister

var _spielzeit: Spielzeit


## [param spielzeit] ist die Spielzeit des Verlaufs; der Kern behält sie.
func _init(spielzeit: Spielzeit = null) -> void:
	_spielzeit = spielzeit


## Spielzeit des Verlaufs in Sekunden; 0 ohne Spielzeit.
func laufzeit_s() -> int:
	return _spielzeit.sekunden() if _spielzeit != null else 0
