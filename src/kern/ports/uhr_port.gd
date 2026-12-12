## Port für die Wanduhr (ADR-0001 Entscheidung 1, ADR-0002 §1).
##
## Der Kern kennt keine Wanduhr, nur diese Schnittstelle. Der Host implementiert
## sie (HostUhr, dieselbe Instanz für Kern und Spielstand); Tests nutzen eine Fake-Uhr.
@abstract
class_name UhrPort
extends RefCounted


## Liefert die aktuelle Wanduhrzeit in ganzen Sekunden seit der Unix-Epoche.
@abstract func jetzt_s() -> int
