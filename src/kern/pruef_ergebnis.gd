## Ergebnis der Prüfung oder Annahme eines Kommandos (ADR-0005 Abschnitt 4).
class_name PruefErgebnis
extends RefCounted

## true, wenn das Kommando angenommen wird bzw. wurde.
var angenommen: bool = false
## Bei Ablehnung der erste Grund in Tabellenreihenfolge; sonst &"".
var grund: StringName = &""
## Nur nach kommando_senden und Annahme: Log-Index des Kommandos; sonst -1.
var log_index: int = -1
## Nur nach kommando_senden und Annahme eines Spielerkommandos: vom Kern vergebene Eingriffs-ID; sonst 0.
var eingriff_id: int = 0
## Nur nach kommando_senden eines Spielerkommandos: true, solange die Bestätigung des Journals aussteht.
## Das Kommando ist dann weder angenommen noch abgelehnt; der Dienst meldet das Ende später.
var offen: bool = false
