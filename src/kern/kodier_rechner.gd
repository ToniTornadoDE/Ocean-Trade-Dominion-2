## Rechner für das Kodieren eines Platzes in Scheiben (Spielstand-Story 048, ADR-0002 §10): Der [RechenPlaner] ruft ihn
## je Durchlauf nach Live und vor der Prognose mit dem Restbudget auf. Der Rechner reicht das Budget an den
## [SpeicherPort] weiter; die Scheibe selbst deckelt der Kodierer auf `c_max_us`. Er ändert keinen Kernzustand.
class_name KodierRechner
extends RechenPlaner.Rechner

var _speicher: SpeicherPort
var _scheiben: ScheibenPort


func _init(speicher: SpeicherPort, scheiben: ScheibenPort) -> void:
	_speicher = speicher
	_scheiben = scheiben


## Wahr, solange der Speicher einen Platz in Scheiben kodiert.
func hat_arbeit() -> bool:
	return _speicher.kodieren_offen()


## Kodiert eine Scheibe aus [param budget_us] und gibt die gemessenen Mikrosekunden zurück.
func rechnen(budget_us: int) -> int:
	var anfang_us: int = _scheiben.messen_us()
	_speicher.kodieren_scheibe(_scheiben, budget_us)
	return maxi(0, _scheiben.messen_us() - anfang_us)
