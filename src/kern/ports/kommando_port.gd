## Einziger Weg, der den Simulationszustand ändert (ADR-0001 Entscheidung 2).
##
## Der Kern implementiert ihn; der Hauptverlauf und jeder Fork haben je eine eigene Instanz.
## Nur die Oberfläche und die KI senden (ADR-0005 Abschnitt 4).
@abstract
class_name KommandoPort
extends RefCounted


## Prüft ein Kommando, ohne Zähler, Zufallsindex, Fehlerzähler oder Ereignisse zu ändern.
## Liefert Annahme oder den ersten Grund in Tabellenreihenfolge.
@abstract func kommando_pruefen(kommando: Kommando) -> PruefErgebnis

## Prüft, vergibt Log-Index und Eingriffs-ID und nimmt das Kommando an. Das Journal
## schreibt vor der Wirkung. Das Ergebnis trägt Annahme, Grund, Log-Index und Eingriffs-ID.
@abstract func kommando_senden(kommando: Kommando) -> PruefErgebnis
