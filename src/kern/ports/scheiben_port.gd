## Port für Rechenbudget, Zeitmessung und Drosselzustand (ADR-0001 Entscheidung 1).
##
## Der Host implementiert ihn (ADR-0003); Tests nutzen einen Fake. Alle
## Mikrosekundenwerte sind Wanduhr-Mikrosekunden des Hauptthreads.
@abstract
class_name ScheibenPort
extends RefCounted


## Liefert das Rechenbudget dieses Bildes in Mikrosekunden.
@abstract func budget_us() -> int

## Liefert eine monotone Wanduhrmessung in Mikrosekunden; Differenzen messen Arbeit.
@abstract func messen_us() -> int

## Liefert true, wenn der Host den Zustand "gedrosselt" meldet (ADR-0003).
@abstract func gedrosselt() -> bool
