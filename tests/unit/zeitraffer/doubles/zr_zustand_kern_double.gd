## Fake-Kern für die Zustandsmaschine des Zeitraffers (Zeitraffer-Story 004): ein [LesesichtPort] ohne Kern.
## Hält genau eine [KernStatus]-Instanz und ändert sie, wie [method Kern.kern_status] dieselbe Instanz liefert.
## [method sichtbar_werden] bildet Simulationskern Regel 17 nach: Ein „Öffnen“ gibt es erst nach einer Pause
## ≥ `besuch_pause_s` seit `zuletzt_aktiv`. Per `preload` laden; kein `class_name`, weil parallele Stories im selben
## Ordner eigene Doubles anlegen.
extends LesesichtPort

## Spielzeit des Stands in s, die [method snapshot] liefert.
var spielzeit_s: int = 0
## `zuletzt_aktiv` des Spielstands in Wanduhrsekunden.
var zuletzt_aktiv_s: int = 0
## Mindestpause bis zum „Öffnen“ in s (Klasse-B-Wert des Kerns).
var besuch_pause_s: int = 0

var _status: KernStatus = KernStatus.new()
var _naechste_id: int = 1


## Startet in [param zustand] ohne Öffnen.
func _init(zustand: StringName = &"live") -> void:
	_status.zustand = zustand


## Setzt den Kern-Zustand (&"laden", &"nachholen", &"live", &"pausiert").
func zustand_setzen(zustand: StringName) -> void:
	_status.zustand = zustand


## Setzt [member KernStatus.oeffnen_seit] direkt (-1 = kein Öffnen).
func oeffnen_setzen(seit_s: int) -> void:
	_status.oeffnen_seit = seit_s


## Der Tab wird zur Wanduhrsekunde [param uhr_s] sichtbar: Öffnen nur bei `uhr_s − zuletzt_aktiv_s` ≥ `besuch_pause_s`.
## Danach gilt `zuletzt_aktiv_s` = [param uhr_s].
func sichtbar_werden(uhr_s: int) -> void:
	if uhr_s - zuletzt_aktiv_s >= besuch_pause_s:
		_status.oeffnen_seit = uhr_s
	zuletzt_aktiv_s = uhr_s


## Neuer Snapshot mit streng steigender ID und [member spielzeit_s].
func snapshot() -> Snapshot:
	var s: Snapshot = Snapshot.new()
	s.snapshot_id = _naechste_id
	_naechste_id += 1
	s.spielzeit_s = spielzeit_s
	return s


## Immer dieselbe Status-Instanz.
func kern_status() -> KernStatus:
	return _status


## Kein Log.
func log_lesen(_ab_index: int, _max_n: int) -> Array[LogEintrag]:
	var leer: Array[LogEintrag] = []
	return leer


## Keine Logbuch-Zusammenfassungen (zeitraffer/018).
func zusammenfassungen_lesen(_ab_folge: int, _max_n: int) -> PackedInt64Array:
	return PackedInt64Array()


## Keine Logbuch-Zusammenfassungen: 0.
func zusammenfassungen_ende() -> int:
	return 0


## Keine Logbuch-Zusammenfassungen: 0.
func zusammenfassungen_verworfen() -> int:
	return 0
