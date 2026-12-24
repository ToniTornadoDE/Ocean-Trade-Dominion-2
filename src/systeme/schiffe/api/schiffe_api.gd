## Aufrufbare Schnittstelle von Schiffe und Reisen für andere Fachsysteme (Schiffe Story 007,
## ADR-0005 §1 und §8, TR-schiffe-003 und 004). Abstrakt: Aufrufer kennen nur diese Klasse,
## nie [SchiffeSystem].
##
## Erlaubte Aufrufer nach der Matrix: Engpass (`kai_zugewiesen`, Rückruf, wiedereintretend),
## Liniennetz (`takt_geaendert`, `linie_aufgeloest`) und Investitionen (`schiff_anlegen_pruefen`,
## `schiff_anlegen`). Ein Schiff wird über seine `quelle` angesprochen. `schiff_anlegen` ist
## Teilprüfung und Teilwirkung von `schiff_kaufen`, kein Kommando (GDD Regel 2).
##
## Parameter von `schiff_anlegen*` (Story 010): Hafen und Klasse sind Weltdaten-Kennungen als
## Ganzzahl. Fehlaufrufe der Wirkung laufen über [method Fachsystem.fehler_melden]; die Prüfung
## nennt die Gründe `hafen_unbekannt`, `klasse_unbekannt`, `flotte_max` in dieser Reihenfolge.
@abstract
class_name SchiffeApi
extends RefCounted

## Kommandoart `schiffszahl_setzen` (Brennpunkte Story 019, ADR-0005 §8). Alias auf
## [constant SchiffeSystem.ART_SCHIFFSZAHL_SETZEN]: gleicher Wert, andere Systeme nennen ihn über die Api.
const ART_SCHIFFSZAHL_SETZEN = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
## Nutzdaten-Schlüssel `linie` von `schiffszahl_setzen`. Alias auf [constant SchiffeSystem.NUTZ_LINIE].
const NUTZ_LINIE = SchiffeSystem.NUTZ_LINIE
## Nutzdaten-Schlüssel `soll` von `schiffszahl_setzen`. Alias auf [constant SchiffeSystem.NUTZ_SOLL].
const NUTZ_SOLL = SchiffeSystem.NUTZ_SOLL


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
## Startzuteilung (Investitionen Regel 15, Matrix `investitionen>schiffe`, Nachtrag 2026-12-12): Teilwirkung von
## `schiffszahl_setzen` ohne Kommando und ohne Prüfung; setzt die Zahl der zugeteilten Schiffe der [param linie] auf
## [param soll]. Das Startschiff legt dabei sofort ab, mit [param posten] der Startladung an Bord oder leer bei `null`
## (Nachtrag 2026-12-24, Story 037): Die erste Liegezeit entfällt nur hier (Entscheidung des Nutzers
## 2026-12-22); gekaufte Schiffe haben weiter die volle Liegezeit. Der Name weicht von der Matrix (`schiffszahl_setzen`) ab, damit er nicht mit der Kommandoart kollidiert.
## Bewusst kein `@abstract`: Doubles anderer Epics überschreiben die Methode nicht und bleiben so ladbar;
## [SchiffeSystem] überschreibt sie. Ein Aufruf auf einem Double ohne Überschreibung ist ein Fehler im Aufbau.
func startzuteilung_setzen(_besitzer: int, _linie: int, _soll: int, _posten: Posten = null) -> void:
	push_error("SchiffeApi.startzuteilung_setzen: nicht überschrieben (Double ohne Startzuteilung)")
	return
