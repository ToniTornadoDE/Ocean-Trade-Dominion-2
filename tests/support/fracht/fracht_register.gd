## Lesesicht-Register für Fracht-Integrationstests: die Spielzeit setzt der Test selbst.
class_name FrachtRegister
extends LesesichtRegister

## Spielzeit in Sekunden, die [method laufzeit_s] meldet.
var zeit: int = 0


func laufzeit_s() -> int:
	return zeit
