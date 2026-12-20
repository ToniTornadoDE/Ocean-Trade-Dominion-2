## `Karte-Double` der Prognose (GDD prognose.md, Doubles und Fixtures): liest die Lesesicht der Prognose wie die Karte und
## zeichnet auf, welche stehende Strichelung gemeldet wird und welche entfällt (ohne Übergang). Zeichnet nichts, hat keinen
## Ton. Per `preload` laden; kein `class_name`.
extends RefCounted

## Aktuell gemeldete Strichelungen: Eingriffs-ID auf Stufe.
var aktuell: Dictionary = {}
## Jede Meldung „Strichelung steht oder wechselt“ als `[eingriffs_id, stufe_idx]`, in der Reihenfolge der Lesungen.
var gemeldet: Array = []
## Jede Meldung „Strichelung entfällt“ als Eingriffs-ID.
var entfallen: Array[int] = []


## Liest eine Sicht und meldet die Unterschiede zur vorigen.
func lesen(sicht: PrognoseLesesicht) -> void:
	var neu: Dictionary = {}
	for s: PrognoseLesesicht.Strich in sicht.striche:
		neu[s.eingriffs_id] = s.stufe_idx
		if not aktuell.has(s.eingriffs_id) or aktuell[s.eingriffs_id] != s.stufe_idx:
			gemeldet.append([s.eingriffs_id, s.stufe_idx])
	for id: int in aktuell:
		if not neu.has(id):
			entfallen.append(id)
	aktuell = neu


## Stufe der gemeldeten Strichelung zu [param eingriffs_id]; 0, wenn keine steht.
func stufe(eingriffs_id: int) -> int:
	return int(aktuell.get(eingriffs_id, 0))
