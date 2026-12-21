## Höchstzahlen der Test-Messung (GDD `test-messung.md`, Tuning Knobs; Klasse B). Unveränderlich nach dem Bau.
class_name MessungGrenzen
extends RefCounted

## Höchstzahl Besuchssätze (Regel 10).
var besuche_max: int = 0
## Höchstzahl Eingriffssätze (Regel 10).
var eingriffe_max: int = 0
## Höchstzahl Build-Kennungen samt dem Platz „überzählig“ (Regel 9).
var builds_max: int = 0
## Höchstzahl Weltwechsel im Kopf (Edge Cases).
var weltwechsel_max: int = 0


## Neue Grenzen; die Werte kommen aus der Klasse B.
func _init(besuche_max_: int, eingriffe_max_: int, builds_max_: int, weltwechsel_max_: int) -> void:
	besuche_max = besuche_max_
	eingriffe_max = eingriffe_max_
	builds_max = builds_max_
	weltwechsel_max = weltwechsel_max_
