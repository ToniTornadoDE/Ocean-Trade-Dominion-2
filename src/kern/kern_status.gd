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
## Fortschritt 0.0 bis 1.0.
var fortschritt: float = 0.0
