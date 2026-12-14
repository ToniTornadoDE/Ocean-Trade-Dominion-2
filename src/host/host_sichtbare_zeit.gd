## Zähler der sichtbaren Zeit und Lücken-Erkennung des Hosts (ADR-0003 §6, Nachtrag V7; Host-Story 014).
##
## Der Zähler steigt je Iteration um den Abstand zur vorigen, aber nur bei sichtbarem Tab und nur, wenn
## der Abstand höchstens `sichtbar_luecke_ms` beträgt. Ein größerer Abstand ist eine Lücke: Er zählt nicht,
## und [method iteration] meldet sie, damit der Host sie wie Versteckt und wieder Sichtbar behandelt. Die
## Uhr ist injizierbar (`func() -> int` in ms; im Spiel `Time.get_ticks_msec`). Der Stand wird nicht gespeichert.
class_name HostSichtbareZeit
extends RefCounted

var _luecke_ms: int
var _uhr: Callable
var _summe_ms: int = 0
## Zeitstempel der vorigen Iteration; -1 bis zur ersten Messung und nach einem Wechsel der Sichtbarkeit.
var _letzt_ms: int = -1


## [param luecke_ms]: Abstand, über dem eine Lücke vorliegt; 0 schaltet die Erkennung aus.
## [param uhr]: `func() -> int` in ms; ungültig heißt `Time.get_ticks_msec`.
func _init(luecke_ms: int, uhr: Callable = Callable()) -> void:
	_luecke_ms = luecke_ms
	_uhr = uhr


## Schwelle der Lücke in ms.
func luecke_ms() -> int:
	return _luecke_ms


## Stand der sichtbaren Zeit in ms, beginnend bei 0.
func stand_ms() -> int:
	return _summe_ms


## Misst eine Iteration. [param sichtbar] ist der Zustand des Tabs. Liefert `true`, wenn der Abstand zur
## vorigen Messung eine Lücke ist; das gilt nie im Zustand Versteckt (kein zweites Versteckt).
func iteration(sichtbar: bool) -> bool:
	var jetzt: int = _uhr.call() if _uhr.is_valid() else Time.get_ticks_msec()
	var vorher: int = _letzt_ms
	_letzt_ms = jetzt
	if vorher < 0 or not sichtbar:
		return false
	var abstand: int = maxi(0, jetzt - vorher)
	if _luecke_ms > 0 and abstand > _luecke_ms:
		return true
	_summe_ms += abstand
	return false


## Ein Wechsel der Sichtbarkeit beendet die Messstrecke: Der nächste Abstand zählt nicht und ist keine Lücke.
func wechsel_melden() -> void:
	_letzt_ms = -1
