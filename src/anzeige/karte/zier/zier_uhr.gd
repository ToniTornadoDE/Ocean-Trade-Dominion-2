## Uhr der Belebung und die eine Stelle, die je Darstellung entscheidet, ob sich Zier bewegt (Karte Regel 17, AC-49, AC-50;
## Story karte/029). Jedes Zierelement fragt nur [method Karte.zier_stand], [method Karte.zier_deckkraft] und die Phase.
##
## Die Phase rückt nur in den Bildern des Zier-Takts vor und zählt nur `delta` von Bildern, in denen sich die Zier schon
## davor bewegte. Zeit unter einem Sheet, im Lauf oder im Hintergrund zählt nicht und wird nicht nachgeholt.
class_name KarteZierUhr
extends RefCounted

## Die Zier bewegt sich mit `zier_fps`.
const BEWEGT: StringName = &"bewegt"
## Sie steht in der Phase, in der sie angehalten hat.
const STEHT: StringName = &"steht"
## Sie steht in der festen Ruhelage (reduzierte Bewegung).
const RUHELAGE: StringName = &"ruhelage"
## Sie wird nicht gezeichnet (Lauf).
const FEHLT: StringName = &"fehlt"

## Gezeigte Phase in ms.
var phase_ms: float = 0.0
## Test-Seam: Die Phase bleibt stehen, auch wenn sich die Zier bewegt (Belege mit fester Phase).
var fest: bool = false

var _rest_ms: float = 0.0
var _lief: bool = false


## Verhalten der Zier: [param lauf] Zeitraffer sichtbar, [param reduziert] reduzierte Bewegung wirksam, [param haelt_an]
## Abdeckung, offenes Sheet oder Halbblatt oder laufende Folge.
static func stand(lauf: bool, reduziert: bool, haelt_an: bool) -> StringName:
	if lauf:
		return FEHLT
	if reduziert:
		return RUHELAGE
	return STEHT if haelt_an else BEWEGT


## Zählt [param delta_ms] eines Bildes mit dem Verhalten [param verhalten]. Ab [param pause_ms] gilt das Bild als Rückkehr
## aus dem Hintergrund.
func weiter(delta_ms: float, verhalten: StringName, pause_ms: float) -> void:
	if verhalten != BEWEGT or delta_ms >= pause_ms:
		_rest_ms = 0.0
	elif _lief and not fest:
		_rest_ms += delta_ms
	_lief = verhalten == BEWEGT


## Ein Bild des Zier-Takts: Die gezeigte Phase holt die gezählte Zeit auf.
func bild() -> void:
	phase_ms += _rest_ms
	_rest_ms = 0.0
