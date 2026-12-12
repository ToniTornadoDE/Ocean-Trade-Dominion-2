## Ereignisstrom vom Kern zur Darstellung (ADR-0007 §3).
##
## Der Strom wird nie gespeichert. Nur hier gilt für Kommandoarten die Nummer
## 65 536 + Nummer; Journal und Log führen den Namen (Befund K1).
@abstract
class_name EreignisstromPort
extends RefCounted


## Meldet sich an. [param zeitraffer_us] ist lauf_ms mal 1000; 0 heißt Überspringen.
## Liefert true, wenn die Anmeldung gilt.
@abstract func abonnieren(zeitraffer_us: int) -> bool

## Meldet die Rechengrenze t_lauf (Gegendruck der Darstellung).
@abstract func t_lauf_melden(t_lauf: int) -> void

## Entnimmt höchstens [param max_n] Einträge zu je 6 Werten:
## [0] t, [1] Art (Ereignisart-ID 0..65535 oder 65536 + Kommandoart-Nummer),
## [2] quelle, [3] besitzer, [4] und [5] artabhängig, sonst 0.
@abstract func entnehmen(max_n: int) -> PackedInt64Array

## Meldet sich ab.
@abstract func abmelden() -> void
