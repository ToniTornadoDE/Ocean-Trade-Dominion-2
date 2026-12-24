## Aufrufbare Schnittstelle von Fracht und Nachfrage für andere Fachsysteme (Fracht Story 002,
## ADR-0005 §1 und §8, TR-fracht-001, TR-fracht-007). Abstrakt: Aufrufer kennen nur diese Klasse,
## nie [Fracht].
##
## Erlaubte Aufrufer nach der Matrix: Schiffe und Reisen (`ladung_holen`, `ladung_abgeben`,
## `ladung_zurueck`, `linie_bedient`), Ereignisse (`nachfrage_faktor`) und Investitionen (`startladung`, nur im Startzustand). Die Rümpfe liefern die
## Stories 018 bis 021 und das Epic Nachfrage; Fehlaufrufe laufen über [method Fachsystem.fehler_melden].
##
## Dazu kommen die Meldungen von Liniennetz (Matrix: Liniennetz -> Fracht), `linie_angelegt` und
## `linie_aufgeloest`. Ihre Rümpfe ändern vorläufig nichts; den Wegplan liefern die Stories 014 bis 017.
@abstract
class_name FrachtApi
extends RefCounted


## Lädt am Hafen [param hafen] Ladung für [param linie] in [param richtung], höchstens
## [param frei] TEU (GDD Regel 9). Leer bei [param frei] 0 oder unbekannter Linie.
@abstract func ladung_holen(hafen: int, linie: int, richtung: LiniennetzApi.Richtung, frei: int) -> Array[Posten]
## Gibt [param posten] am Hafen [param hafen] ab: am Ziel abgeliefert, sonst wartend (GDD Regel 10).
@abstract func ladung_abgeben(hafen: int, posten: Array[Posten]) -> void
## Gibt [param posten] zurück an den Hafen [param hafen] (GDD Regel 11).
@abstract func ladung_zurueck(hafen: int, posten: Array[Posten]) -> void
## Meldet, ob [param linie] bedient wird, also mindestens ein Schiff hat (GDD Regel 15).
@abstract func linie_bedient(linie: int, bedient: bool) -> void
## Meldet von Liniennetz, dass die aktive Linie [param linie] (ihre `quelle`) angelegt ist
## (GDD Regel 8). Synchron, im selben Aufruf wie die Wirkung.
@abstract func linie_angelegt(linie: int) -> void
## Meldet von Liniennetz, dass [param linie] aufgelöst ist (GDD Regel 8).
@abstract func linie_aufgeloest(linie: int) -> void
## Verstärkt oder schwächt [param hafen] um [param faktor_pm] Promille für [param dauer_s] Sekunden;
## false, wenn Fracht ablehnt (GDD Regel 6, Ereignisse Regel 7).
@abstract func nachfrage_faktor(hafen: int, faktor_pm: int, dauer_s: int) -> bool
## Startladung (Fracht Story 033, GDD Regel 16, ADR-0005 §8, Nachtrag 2026-12-24): Investitionen ruft das nur im
## Startzustand einer neuen Welt, je Startschiff höchstens einmal, ohne Kommando-Log. Es legt eine fahrende Ladung von
## [param menge] TEU für [param besitzer] an, geladen am Heimathafen [param hafen] mit dem Ziel [param ziel], und liefert
## ihren [Posten]; `null` bei [param menge] 0. Kein Zufall, kein Ereignis, keine Wirkung auf den Deckel.
## Bewusst kein `@abstract`, wie [method SchiffeApi.startzuteilung_setzen]: Doubles anderer Epics bleiben so ladbar; ein
## Aufruf auf einem Double ohne Überschreibung ist ein Fehler im Aufbau.
func startladung(_besitzer: int, _hafen: int, _ziel: int, _menge: int) -> Posten:
	push_error("FrachtApi.startladung: nicht überschrieben (Double ohne Startladung)")
	return null
