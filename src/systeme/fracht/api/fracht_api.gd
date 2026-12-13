## Aufrufbare Schnittstelle von Fracht und Nachfrage für andere Fachsysteme (Fracht Story 002,
## ADR-0005 §1 und §8, TR-fracht-001, TR-fracht-007). Abstrakt: Aufrufer kennen nur diese Klasse,
## nie [Fracht].
##
## Erlaubte Aufrufer nach der Matrix: Schiffe und Reisen (`ladung_holen`, `ladung_abgeben`,
## `ladung_zurueck`, `linie_bedient`) und Ereignisse (`nachfrage_faktor`). Die Rümpfe liefern die
## Stories 018 bis 021 und das Epic Nachfrage; Fehlaufrufe laufen über [method Fachsystem.fehler_melden].
##
## VORLÄUFIG: Die Meldungen `linie_angelegt(linie)` und `linie_aufgeloest(linie)` von Liniennetz
## (Matrix: Liniennetz -> Fracht) stehen noch nicht hier; Liniennetz nutzt bis dahin den Port
## [LinienMelder]. Sie kommen mit dem Wegplan (Stories 014 bis 017) in diese Klasse.
@abstract
class_name FrachtApi
extends RefCounted


## Lädt am Hafen [param hafen] Ladung für [param linie] in [param richtung], höchstens
## [param frei] TEU (GDD Regel 9). Leer bei [param frei] 0 oder unbekannter Linie.
@abstract func ladung_holen(hafen: int, linie: int, richtung: Linie.Richtung, frei: int) -> Array[Posten]
## Gibt [param posten] am Hafen [param hafen] ab: am Ziel abgeliefert, sonst wartend (GDD Regel 10).
@abstract func ladung_abgeben(hafen: int, posten: Array[Posten]) -> void
## Gibt [param posten] zurück an den Hafen [param hafen] (GDD Regel 11).
@abstract func ladung_zurueck(hafen: int, posten: Array[Posten]) -> void
## Meldet, ob [param linie] bedient wird, also mindestens ein Schiff hat (GDD Regel 15).
@abstract func linie_bedient(linie: int, bedient: bool) -> void
## Verstärkt oder schwächt [param hafen] um [param faktor_pm] Promille für [param dauer_s] Sekunden;
## false, wenn Fracht ablehnt (GDD Regel 6, Ereignisse Regel 7).
@abstract func nachfrage_faktor(hafen: int, faktor_pm: int, dauer_s: int) -> bool
