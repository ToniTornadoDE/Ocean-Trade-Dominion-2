## `Prognose-Double`: Unterklasse von [PrognosePort], die nur die übergebenen Kommandos protokolliert.
## Protokolleintrag: `aufruf`, `quelle`, `kandidaten` (Kopie der Liste, dieselben Kommandos), `anlass`.
class_name BmPrognoseDouble
extends PrognosePort

var protokoll: Array[Dictionary] = []
var _nummer: int = 0


func lauf_anfordern(quelle: StringName, kandidaten: Array[Kommando], anlass: StringName) -> int:
	_nummer += 1
	protokoll.append({&"aufruf": &"lauf_anfordern", &"quelle": quelle,
		&"kandidaten": kandidaten.duplicate(), &"anlass": anlass})
	return _nummer


func lauf_verwerfen(anlass: StringName) -> void:
	protokoll.append({&"aufruf": &"lauf_verwerfen", &"anlass": anlass})
