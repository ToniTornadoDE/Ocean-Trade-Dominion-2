## Lade-Regeln je (Besitzer, Hafen), die Fracht in `ladung_holen` anwendet (Engpass Story 003,
## GDD Regel 12, TR-engpass-004). Genau drei Felder; Streichen gebremster Ladung und Ordnung macht
## Fracht selbst. Reiner Wert ohne Verhalten.
class_name LadeRegeln
extends RefCounted

## Wahl Beim Laden (GDD Grundsätze).
enum Wahl { AELTESTE, DIREKT, WERTVOLL }
## Höchstmenge bei fehlender Begrenzung.
const KEINE: int = -1

## Geltende Wahl Beim Laden.
var wahl: Wahl = Wahl.AELTESTE
## Höchstmenge in TEU (`kurz_teu`) oder [constant KEINE].
var hoechstmenge_teu: int = KEINE
## Wartende Ladung in TEU, ab der die Umsteige-Bremse greift.
var umstieg_grenze_teu: int = 0
