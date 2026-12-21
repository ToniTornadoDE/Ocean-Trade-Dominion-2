## Kern-Double für das Grundsätze-Blatt (EO Story 015; Engpass AC-27, AC-40, AC-42). Lehnt `grundsatz_setzen` auf die
## geltende Wahl beim Prüfen mit `wahl_unveraendert` ab, wie Engpass und Grundsätze; sonst wie [EoFakeKernJournal].
class_name EoFakeKernGrundsatz
extends EoFakeKernJournal

## Geltende Wahl je Fach (`{fach: wahl}`).
var geltende: Dictionary = {}


func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var e: PruefErgebnis = super.kommando_pruefen(kommando)
	if e.angenommen and geltende.get(kommando.nutzdaten.get("fach", ""), "") == kommando.nutzdaten.get("wahl", ""):
		e.angenommen = false
		e.grund = &"wahl_unveraendert"
	return e
