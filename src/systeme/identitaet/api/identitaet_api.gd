## Abstrakte Schnittstelle der Reederei-Identität für andere Systeme (Story 001, ADR-0005 §1 und §8,
## GDD Interactions with Other Systems). Der Kern gibt das Objekt über [method Kern.api_anmelden] unter
## der Rolle `IdentitaetApi` heraus. Keine Signatur trägt Tags oder Ereignisse.
@abstract
class_name IdentitaetApi
extends RefCounted


## Name, Hausfarbe, Heimathafen und Heimatregion von Besitzer 1 als neue Kopie. Vor der Anlage der Welt
## sind Name und Hausfarbe leer und Heimathafen und Heimatregion 0.
@abstract func identitaet_lesen() -> IdentitaetLesesicht
