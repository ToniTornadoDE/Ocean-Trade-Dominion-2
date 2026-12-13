## Status des Kerns für die Darstellung (ADR-0007 Key Interfaces, LesesichtPort.kern_status).
##
## PLATZHALTER: Felder nach der ADR-Kurzfassung; die Story des Verhaltens schärft sie.
class_name KernStatus
extends RefCounted

## &"laden", &"nachholen", &"live" oder &"pausiert".
var zustand: StringName = &"laden"
## Grund des Zustands; &"" ohne.
var grund: StringName = &""
## true, solange Nachholen, Prognose oder Kontrollverlauf offen sind.
var arbeit_offen: bool = false
## Wanduhrsekunde, seit der das Öffnen läuft; -1, wenn keines läuft.
var oeffnen_seit: int = -1
## Fortschritt in Promille, 0 bis 1000 (Ganzzahl, der Kern kennt kein Fließkomma, Story 021 AC-02).
var fortschritt: int = 0
