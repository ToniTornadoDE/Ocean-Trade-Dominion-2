## Summe seit Spielbeginn je Art (Story 006, GDD Regel 11).
##
## Hält je Art einen Betrag und die TEU. Das Falten alter Perioden hinein baut
## Story 015; hier liegt nur der Zustand und das sättigende Addieren.
class_name SummeSeitBeginn
extends RefCounted

## Betrag je Art, Index ist [enum HauptbuchZeile.Art].
var betraege: Array[int] = []
## Abgelieferte TEU seit Spielbeginn.
var teu: int = 0


func _init() -> void:
	betraege.resize(HauptbuchZeile.ART_ANZAHL)
	betraege.fill(0)


## Addiert `betrag` und `teu_zugang` einer Zeile. Ungültige Art oder Betrag ≤ 0
## ändern nichts und liefern false. Überläufe sättigen und werden über `senke` (FehlerPort) gemeldet.
func addieren(art: int, betrag: int, teu_zugang: int, senke: FehlerPort) -> bool:
	if not HauptbuchZeile.art_gueltig(art) or betrag <= 0:
		return false
	betraege[art] = GeldRechnung.geld_addieren(betraege[art], betrag, senke)
	if teu_zugang > 0:
		teu = GeldRechnung.geld_addieren(teu, teu_zugang, senke)
	return true


## Tiefe Kopie.
func kopie() -> SummeSeitBeginn:
	var s: SummeSeitBeginn = SummeSeitBeginn.new()
	s.betraege = betraege.duplicate(true)
	s.teu = teu
	return s
