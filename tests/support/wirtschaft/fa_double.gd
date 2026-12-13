## `FA-Double`: ersetzt Fracht und Nachfrage in Logic-ACs (Story 007). Plant Ereignisse der
## Art [constant ART] (Phase 30, Stelle `fracht`); jedes Ereignis ruft den Empfänger mit
## (besitzer, herkunft, ziel, menge) und wird mit Sekunde und Argumenten protokolliert.
## Der Empfänger ist später `fracht_abgeliefert` der Wirtschaft (Story 008); bis dahin ist er
## ein frei gesetzter Callable. Keine Fachlogik.
class_name FaDouble
extends TestSystemTermine

## Ereignisart des Doubles.
const ART: StringName = &"fa_double_abgeliefert"
## Phase, in der die Ereignisse laufen.
const PHASE: int = 30

## Protokoll: je Aufruf ein Eintrag mit `sekunde`, `besitzer`, `herkunft`, `ziel`, `menge`.
var protokoll: Array[Dictionary] = []
## Empfänger (besitzer: int, herkunft: int, ziel: int, menge: int) -> void; darf leer sein.
var empfaenger: Callable = Callable()

var _besitzer: int
var _herkunft: int
var _ziel: int
var _menge: int


## [param zeiten] sind die Sekunden der Ereignisse; die vier Werte sind die Argumente.
func _init(zeiten: Array[int], besitzer: int, herkunft: int, ziel: int, menge: int) -> void:
	super._init(&"fracht", ART, zeiten)
	_besitzer = besitzer
	_herkunft = herkunft
	_ziel = ziel
	_menge = menge


## Sekunden zu jeder vollen Stunde: [param anfang_s] (muss auf einer vollen Stunde liegen)
## und [param anzahl] Stück im Abstand von 3 600.
static func stuendlich(anfang_s: int, anzahl: int) -> Array[int]:
	var zeiten: Array[int] = []
	for i: int in anzahl:
		zeiten.append(anfang_s + i * 3600)
	return zeiten


## Protokolliert Sekunde und Argumente und ruft [member empfaenger].
func ereignis_behandeln(ereignis: Ereignis) -> void:
	super.ereignis_behandeln(ereignis)
	protokoll.append({&"sekunde": ereignis.zeit, &"besitzer": _besitzer,
			&"herkunft": _herkunft, &"ziel": _ziel, &"menge": _menge})
	if empfaenger.is_valid():
		empfaenger.call(_besitzer, _herkunft, _ziel, _menge)
