## Eine Invariante über Systemgrenzen (ADR-0005 §9).
##
## PLATZHALTER: Die Story zur Invarianten-Prüfung (ADR-0005 §9) legt die Form fest. Hier nur
## so viel, dass [method Fachsystem.invarianten] typisiert ist. Die Prüfung liest nur Lesesichten.
class_name Invariante
extends RefCounted

## Name der Invariante für Protokoll und Bericht.
var name: StringName = &""
## Prüfung: [code]func(lesesichten: LesesichtRegister) -> bool[/code], true wenn erfüllt.
var pruefung: Callable = Callable()
