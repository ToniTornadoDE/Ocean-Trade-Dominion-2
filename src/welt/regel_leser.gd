## Schnittstelle der Leser eines Abschnitts der Regeldaten (ADR-0004 Key Interfaces, ADR-0005).
## Ein Leser hat nur lesende Methoden. Er gibt Ganzzahlen, `StringName` oder frische Kopien zurück,
## nie eine Referenz auf einen internen Container, und durchläuft aufsteigend nach Kennung.
@abstract
class_name RegelLeser
extends RefCounted


## Schlüssel des Abschnitts in den Regeldaten, etwa `&"welt"`.
@abstract func schluessel() -> StringName
