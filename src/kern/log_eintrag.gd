## Kopie eines angenommenen Spielerkommandos im Kommando-Log (ADR-0005 Abschnitt 7, Log-Lesesicht).
##
## Die Art steht als Name (Befund K1), nie als Nummer.
class_name LogEintrag
extends RefCounted

## Position im Kommando-Log.
var log_index: int = 0
## Spielzeit in Sekunden.
var zeit: int = 0
## Kommandoart als Name.
var art: StringName = &""
var besitzer: int = 0
var eingriff_id: int = 0
## Gezahlter Betrag.
var betrag: int = 0
