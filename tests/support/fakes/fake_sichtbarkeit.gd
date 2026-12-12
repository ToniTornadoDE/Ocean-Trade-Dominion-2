## Fake-Sichtbarkeit für Tests (ADR-0008 §3, ADR-0003 §6, Story 009).
##
## Speist "sichtbar" und "versteckt" ohne Host in den Kern ein. Der Empfänger
## ist ein Callable mit einem bool-Parameter, in der Regel
## `Kern.sichtbarkeit_setzen`. Der Fake hält keinen Kern fest und kennt dessen
## Typ nicht.
class_name FakeSichtbarkeit
extends RefCounted

## Empfänger der Meldung, bool-Parameter.
var _empfaenger: Callable = Callable()
## Alle bisher gemeldeten Werte in Reihenfolge.
var _verlauf: Array[bool] = []


## Erzeugt den Fake; [param empfaenger] darf später mit binden() gesetzt werden.
func _init(empfaenger: Callable = Callable()) -> void:
	_empfaenger = empfaenger


## Setzt den Empfänger (zum Beispiel `kern.sichtbarkeit_setzen`).
func binden(empfaenger: Callable) -> void:
	_empfaenger = empfaenger


## Meldet "Tab sichtbar".
func sichtbar_melden() -> void:
	_melden(true)


## Meldet "Tab versteckt".
func versteckt_melden() -> void:
	_melden(false)


## Liefert die bisher gemeldeten Werte (true = sichtbar).
func verlauf() -> Array[bool]:
	return _verlauf


func _melden(sichtbar: bool) -> void:
	_verlauf.append(sichtbar)
	if _empfaenger.is_valid():
		_empfaenger.call(sichtbar)
