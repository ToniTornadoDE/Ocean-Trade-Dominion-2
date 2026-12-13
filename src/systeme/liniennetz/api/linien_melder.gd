## Ausgang der Meldungen des Liniennetzes an Fracht und Nachfrage (Liniennetz Story 007,
## ADR-0005 §8, TR-liniennetz-006). Abstrakt: das Liniennetz kennt nur diese Schmalstelle.
##
## VORLÄUFIG: `FrachtApi` (Fracht Story 002) fehlt noch. Bis dahin steht dieser Port an ihrer
## Stelle; der Host oder Fracht Story 002 verdrahtet ihn auf die `FrachtApi`. Meldungen sind
## direkte, synchrone Aufrufe und keine Ereignisarten.
@abstract
class_name LinienMelder
extends RefCounted


## Eine aktive Linie ist angelegt; [param linie] ist ihre `quelle`.
@abstract func linie_angelegt(linie: int) -> void
