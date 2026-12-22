## Kopfdaten, die der Kern beim Schreiben eines Platzes übergibt (ADR-0002 §7, Key Interfaces).
##
## VORLÄUFIG: Weder ADR-0002 noch eine Story legt die Felder fest. Die ADR sagt nur,
## dass der Kern die Sicherungszeit nicht übergibt (ADR-0002 §1); Generation,
## Sicherungsnummer, Länge und Prüfsumme setzt der Spielstand selbst. Diese Felder
## sind die Werte des Kopfes LWSS, die allein der Kern kennt. Die Spielstand-Stories
## (spielstand/story-012) und die Kern-Stories 029/042 schärfen oder ändern sie.
class_name PlatzKopf
extends RefCounted

## Spielzeit des Platzes in Sekunden.
var spielzeit_s: int = 0
## Spielzeit der Gründung in Unix-Sekunden (Spielstand Regel 4); 0 heißt „unbekannt“.
var gruendungszeit_s: int = 0
## Version des Schemas der Abschnitte.
var schema_version: int = 0
## Version der Regeldaten (Abdruck-Version, ADR-0004).
var regeldaten_version: int = 0
## Generation, ab der die Journal-Einträge nach diesem Platz gelten (ADR-0002 §1, §16; bei der Gründung die neue Generation).
var journal_basis: int = 0
