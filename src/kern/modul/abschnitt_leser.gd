## Liest einen Zustandsabschnitt in der Reihenfolge, in der der Schreiber ihn schrieb (ADR-0005 §2).
##
## Eine falsche Art oder zu wenige Werte liefern den Nullwert der Art und setzen [method ok]
## dauerhaft auf false; das System gibt dann aus [method Fachsystem.abschnitt_lesen] false zurück.
class_name AbschnittLeser
extends RefCounted

var _werte: Array
var _position: int = 0
var _ok: bool = true


## [param werte] sind die Werte des Abschnitts in Schreibreihenfolge (zum Beispiel aus dem Dekodierer).
func _init(werte: Array) -> void:
	_werte = werte


## Liest eine Ganzzahl.
func ganzzahl() -> int:
	return _nehmen(TYPE_INT, 0)


## Liest einen Text.
func text() -> String:
	return _nehmen(TYPE_STRING, "")


## Liest Bytes.
func bytes() -> PackedByteArray:
	return _nehmen(TYPE_PACKED_BYTE_ARRAY, PackedByteArray())


## Liest eine Liste.
func liste() -> Array:
	return _nehmen(TYPE_ARRAY, [])


## Liest eine Tabelle.
func tabelle() -> Dictionary:
	return _nehmen(TYPE_DICTIONARY, {})


## false, sobald ein Lesen scheiterte.
func ok() -> bool:
	return _ok


## true, wenn alle Werte gelesen wurden.
func am_ende() -> bool:
	return _position >= _werte.size()


func _nehmen(art: int, leer: Variant) -> Variant:
	if not _ok or _position >= _werte.size() or typeof(_werte[_position]) != art:
		_ok = false
		return leer
	var wert: Variant = _werte[_position]
	_position += 1
	return wert
