## Log-Double der Tests zur Test-Messung: Kopien von Log-Einträgen wie [method LesesichtPort.log_lesen], mit Zähler der
## gelesenen Einträge.
class_name LogDouble
extends RefCounted

## Zahl der über [method log_lesen] gelieferten Einträge (alle Aufrufe zusammen).
var gelesen: int = 0
## Zahl der Aufrufe von [method log_lesen].
var aufrufe: int = 0

var _eintraege: Array[LogEintrag] = []


## Hängt einen Eintrag an; der Log-Index ist die Stelle.
func anhaengen(zeit: int, art: StringName, eingriff_id: int, besitzer: int = 1) -> void:
	var e: LogEintrag = LogEintrag.new()
	e.log_index = _eintraege.size()
	e.zeit = zeit
	e.art = art
	e.eingriff_id = eingriff_id
	e.besitzer = besitzer
	_eintraege.append(e)


## Kopien ab [param ab_index], höchstens [param max_n].
func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
	aufrufe += 1
	var aus: Array[LogEintrag] = []
	for i: int in range(maxi(ab_index, 0), mini(ab_index + max_n, _eintraege.size())):
		var k: LogEintrag = LogEintrag.new()
		var e: LogEintrag = _eintraege[i]
		k.log_index = e.log_index
		k.zeit = e.zeit
		k.art = e.art
		k.eingriff_id = e.eingriff_id
		k.besitzer = e.besitzer
		aus.append(k)
	gelesen += aus.size()
	return aus
