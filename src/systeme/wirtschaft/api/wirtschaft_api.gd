## Abstrakte Schnittstelle von Wirtschaft und Abrechnung für andere Systeme (Story 008,
## ADR-0005 §1 und §8, GDD Interactions with Other Systems).
##
## Andere Systeme (Fracht, Investitionen, Engpass) sehen Wirtschaft nur in dieser Form. Keine
## Signatur trägt Tags oder Ereignisse. Die Fachlogik liefern die Stories 009 und 010; der
## Kern gibt das Objekt über [method Kern.api_anmelden] unter der Rolle `WirtschaftApi` heraus.
@abstract
class_name WirtschaftApi
extends RefCounted


## Prüft, ob `besitzer` einen Kauf über `betrag` leisten darf; verändert nichts.
@abstract func kauf_pruefen(besitzer: int, betrag: int) -> bool
## Bucht einen Kauf über `betrag` der Art `art` und Klasse `klasse` auf das Konto von `besitzer`;
## false, wenn nichts gebucht wurde.
@abstract func kauf_buchen(besitzer: int, betrag: int, art: int, klasse: int) -> bool
## Erlös je TEU für die Strecke `herkunft` nach `ziel`.
@abstract func erloes_je_teu(herkunft: int, ziel: int) -> int
## Meldet eine Ablieferung von `menge` TEU und liefert den gebuchten Erlös.
@abstract func fracht_abgeliefert(besitzer: int, herkunft: int, ziel: int, menge: int) -> int
