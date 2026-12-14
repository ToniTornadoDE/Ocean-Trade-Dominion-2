## Aufrufbare Schnittstelle von Ereignisse (klein) (Ereignisse Story 002, ADR-0005 §1 und §8,
## TR-ereignisse-002). Abstrakt: Aufrufer kennen nur diese Klasse, nie [Ereignisse].
##
## Die Matrix erlaubt keinem System, Ereignisse synchron aufzurufen; Ereignisse ruft nur selbst
## (Fracht, `nachfrage_faktor`). Die Lesesicht des Zustands (Regel 13) kommt mit Story 009 über das
## [LesesichtRegister], nicht über diese Klasse. Die Klasse bleibt deshalb ohne Methoden.
@abstract
class_name EreignisseApi
extends RefCounted
