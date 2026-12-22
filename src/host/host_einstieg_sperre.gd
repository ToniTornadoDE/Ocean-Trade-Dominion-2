## Sperre `EINSTIEG` der Entscheidungs-Oberfläche für mehrere Nutzer (einstieg/014). Die Meldung nach dem Laden und ein
## Schritt der Führung sperren unabhängig voneinander; frei ist die Oberfläche erst, wenn keiner mehr sperrt.
class_name HostEinstiegSperre
extends RefCounted

## Sperrt für [HostMeldung].
const MELDUNG: StringName = &"meldung"
## Sperrt für einen Schritt der Führung.
const SCHRITT: StringName = &"schritt"

var _ziel: Callable
var _an: Dictionary[StringName, bool] = {}


## [param ziel] ist `func(an: bool)` und schaltet die Sperre der Oberfläche.
func _init(ziel: Callable) -> void:
	_ziel = ziel


## Setzt den Wunsch von [param wer] und schaltet die gemeinsame Sperre.
func setzen(wer: StringName, an: bool) -> void:
	_an[wer] = an
	_ziel.call(_an.values().has(true))


## `true`, solange [param wer] sperrt.
func sperrt(wer: StringName) -> bool:
	return _an.get(wer, false)
