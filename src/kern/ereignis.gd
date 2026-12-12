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
