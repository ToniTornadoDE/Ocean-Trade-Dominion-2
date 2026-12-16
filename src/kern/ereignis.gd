## Ereignis der Warteschlange des Kerns (ADR-0001 Entscheidung 1, ADR-0005 ereignis_behandeln).
##
## Die Art ist ein Name; die Ereignisart-ID kommt aus den Regeldaten und gilt nur im Ereignisstrom.
class_name Ereignis
extends RefCounted

## Spielzeit in ganzen Sekunden, zu der das Ereignis fällig ist.
var zeit: int = 0
## Ereignisart als Name, zum Beispiel &"ankunft".
var art: StringName = &""
## Quelle für die Ordnung (Zeit, Phase, Quelle, Nummer); Kommandos haben Quelle 0.
var quelle: int = 0
## Laufende Nummer für die Ordnung innerhalb von Zeit, Phase und Quelle.
var nummer: int = 0
## Artabhängige Werte (zum Beispiel Hafen), in der Reihenfolge der Art.
var werte: PackedInt64Array = PackedInt64Array()
## Wert von [member geplant_s]: nie verschoben.
const NICHT_VERSCHOBEN: int = -1
## Wert von [member geplant_s]: geplante Zeit unbekannt. Trägt jeder Eintrag, den [method KernAbschnitt.lesen]
## aus dem Zustand neu baut, denn der Abschnitt `kern` speichert die geplante Zeit nicht.
const GEPLANT_UNBEKANNT: int = -2

## Ursprünglich geplante Zeit, wenn der Lauf den Eintrag wegen der Höchstzahl je Sekunde nach hinten
## verschoben hat; [constant NICHT_VERSCHOBEN], solange er nie verschoben wurde; [constant GEPLANT_UNBEKANNT]
## nach dem Laden. Nur Diagnose. Darf nie in Spiellogik, Kommando-Auswahl oder Zustandsänderung eingehen; nach
## dem Laden unbekannt. Kein Teil von Schlüssel, Prüfsumme, Abschnitt `kern`, Spielstand oder Log.
## Lesen über [method geplante_zeit] und [method geplante_zeit_bekannt].
var geplant_s: int = NICHT_VERSCHOBEN


## Wahr, wenn [method geplante_zeit] verlässlich ist: Der Eintrag lief nie verschoben oder der Kern kennt seine
## erste geplante Zeit. Falsch für Einträge, die aus dem Zustand neu gebaut wurden (Diagnose lässt sie aus).
func geplante_zeit_bekannt() -> bool:
	return geplant_s != GEPLANT_UNBEKANNT


## Zeit, zu der der Eintrag ursprünglich fällig war: bei einer Verschiebung die erste geplante Zeit, sonst
## [member zeit]. Bei unbekannter geplanter Zeit ([method geplante_zeit_bekannt] falsch) liefert sie [member zeit]
## und darf nicht ausgewertet werden.
func geplante_zeit() -> int:
	return geplant_s if geplant_s >= 0 else zeit
