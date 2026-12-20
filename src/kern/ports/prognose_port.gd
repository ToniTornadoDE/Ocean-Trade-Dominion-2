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


## Verarbeitet die eingereihten Anforderungen in Aufrufreihenfolge. Der Kern ruft das zu Beginn jedes Bildes in Live
## vor der Scheibe des Hauptverlaufs; [param kern] ist der Kern, aus dessen Stand die Forks entstehen. Der Standard tut
## nichts.
func anforderungen_verarbeiten(_kern: Kern) -> void:
	return


## Der Kern meldet, dass er [param kommando] angenommen hat (ADR-0006 §2 „Bestätigen“, ADR-0005 §7). Die Prognose gleicht
## es gegen die Kandidaten des Laufs ab und startet bei offenen Kandidaten den neuen Lauf selbst. Schreibt nie in Log,
## Journal oder Ereignisstrom. Der Standard tut nichts.
func kommando_angenommen(_kommando: Kommando) -> void:
	return


## Der Kern ist nach Pausiert gegangen: Alle Läufe und ihre Forks fallen weg (ADR-0006 §2 „Verwerfen“). Der Standard tut
## nichts.
func pausiert() -> void:
	return


## Wahr, solange Anforderungen auf das nächste Bild warten. Der Standard meldet keine.
func anforderungen_offen() -> bool:
	return false


## Der Rechner der Prognose für den [RechenPlaner]; null ohne Rechner. Der Kern setzt ihn nach jedem Neubau des Planers
## und nach einem Rückfall aus Nachholen (der Planer wirft ihn dort weg) erneut.
func rechner() -> RechenPlaner.PrognoseRechner:
	return null


## Die Lesesicht der Prognose zum aktuellen Stand (ADR-0006 §2, ADR-0005 §7 Zeile Prognose): je Kandidat Stufe und
## „lohnt ab“, Zustand des Laufs und Anforderungsnummer. Die Prognose ist kein Fachsystem und steht nicht im
## [LesesichtRegister]; die Darstellung liest sie über [method LesesichtPort.prognose_lesen]. Der Standard liefert keine Sicht.
func lesesicht() -> Lesesicht:
	return null
