## Aufrufbare Schnittstelle von Schiffe und Reisen für andere Fachsysteme (Schiffe Story 007,
## ADR-0005 §1 und §8, TR-schiffe-003 und 004). Abstrakt: Aufrufer kennen nur diese Klasse,
## nie [SchiffeSystem].
##
## Erlaubte Aufrufer nach der Matrix: Engpass (`kai_zugewiesen`, Rückruf, wiedereintretend),
## Liniennetz (`takt_geaendert`, `linie_aufgeloest`) und Investitionen (`schiff_anlegen_pruefen`,
## `schiff_anlegen`). Ein Schiff wird über seine `quelle` angesprochen. `schiff_anlegen` ist
## Teilprüfung und Teilwirkung von `schiff_kaufen`, kein Kommando (GDD Regel 2).
##
## VORLÄUFIG: Die Parameter von `schiff_anlegen*` (insbesondere der Typ der Klasse, Weltdaten-
## Kennung als Ganzzahl) legt Story 010 endgültig fest; Fehlaufrufe laufen über
## [method Fachsystem.fehler_melden].
@abstract
class_name SchiffeApi
extends RefCounted


## Rückruf von Engpass: dem Schiff [param schiff] wurde ein Kai zugewiesen (GDD Regel 9).
@abstract func kai_zugewiesen(schiff: int) -> void
## Meldung von Liniennetz: der Takt der Linie [param linie] hat sich geändert (GDD Regel 14).
@abstract func takt_geaendert(linie: int) -> void
## Meldung von Liniennetz: die Linie [param linie] ist aufgelöst.
@abstract func linie_aufgeloest(linie: int) -> void
## Teilprüfung von `schiff_kaufen`: ohne Wirkung; der Grund steht in [member PruefErgebnis.grund].
@abstract func schiff_anlegen_pruefen(besitzer: int, hafen: int, klasse: int) -> PruefErgebnis
## Teilwirkung von `schiff_kaufen`: legt ein unzugeteiltes Schiff mit der vorgemerkten [param quelle] an.
@abstract func schiff_anlegen(quelle: int, besitzer: int, hafen: int, klasse: int) -> void
