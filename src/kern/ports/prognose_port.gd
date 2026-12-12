## Steuerweg der Entscheidungs-Oberfläche in die Prognose (ADR-0006 §2).
##
## Ändert keinen Simulationszustand; schreibt nie in Log, Journal oder Ereignisstrom.
## Anforderungen wirken zu Beginn des nächsten Bildes des Kerns.
@abstract
class_name PrognosePort
extends RefCounted


## Fordert einen Lauf an. [param quelle]: &"brennpunkt", &"grundsaetze", &"linie" oder
## &"nach_schiffskauf". [param kandidaten]: geprüfte Kommandos in Anzeigereihenfolge.
## [param anlass]: &"oeffnen", &"wahl", &"zurueck" oder &"katalog_neu".
## Liefert die Anforderungsnummer: eine neu vergebene, größer als jede frühere; bei einer
## unterdrückten Anforderung die Nummer des selbst gestarteten Laufs.
@abstract func lauf_anfordern(quelle: StringName, kandidaten: Array[Kommando], anlass: StringName) -> int

## Verwirft den Lauf. [param anlass]: &"schliessen" oder &"ueberdeckt". Laufende
## Abschlüsse bleiben unberührt; vergibt keine Nummer.
@abstract func lauf_verwerfen(anlass: StringName) -> void
