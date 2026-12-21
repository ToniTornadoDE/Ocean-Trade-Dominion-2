## Platzhalter des `Stufen-Double` (GDD Entscheidungs-Oberfläche, Acceptance Criteria, Fixtures; Prognose, Acceptance Criteria):
## protokolliert Anforderungen und Verwerfen. Stufe, „lohnt ab“ und Zustand je Kandidat ergänzt die erste Prognose-Story der EO.
class_name EoFakePrognose
extends PrognosePort

## Anforderungen in Reihenfolge: `[quelle, kandidaten, anlass]`.
var anforderungen: Array[Array] = []
## Anlässe der Verwerfen-Aufrufe in Reihenfolge.
var verworfen: Array[StringName] = []


func lauf_anfordern(quelle: StringName, kandidaten: Array[Kommando], anlass: StringName) -> int:
	anforderungen.append([quelle, kandidaten, anlass])
	return anforderungen.size()


func lauf_verwerfen(anlass: StringName) -> void:
	verworfen.append(anlass)
