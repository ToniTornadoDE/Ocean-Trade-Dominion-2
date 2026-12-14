## Test-Prognoserechner (Story 039): verbraucht das ganze angebotene Budget, meldet die Erstanzeige
## nach einer einstellbaren Zahl Aufrufe und zählt Aufrufe, Budget und Verwerfen.
class_name TestPrognoseRechner
extends RechenPlaner.PrognoseRechner

## Zahl der Aufrufe von [method rechnen], nach denen [method erstanzeige] wahr wird; 0 = sofort.
var erstanzeige_nach: int = 1
## Zahl der Aufrufe von [method rechnen].
var aufrufe: int = 0
## Summe des angebotenen Budgets.
var budget_summe_us: int = 0
## Wahr nach [method verwerfen].
var verworfen: bool = false
## Anteil des Budgets, den [method rechnen] verbraucht (Prozent).
var verbrauch_prozent: int = 100


func hat_arbeit() -> bool:
	return not verworfen


func rechnen(budget_us: int) -> int:
	aufrufe += 1
	budget_summe_us += budget_us
	return budget_us * verbrauch_prozent / 100


func erstanzeige() -> bool:
	return aufrufe >= erstanzeige_nach


func verwerfen() -> void:
	verworfen = true
