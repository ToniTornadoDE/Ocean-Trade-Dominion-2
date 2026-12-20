## Aufrufbare Schnittstelle von Engpass und Grundsätze für andere Fachsysteme (Engpass Story 003,
## ADR-0005 §1 und §8, TR-engpass-002, TR-engpass-007). Abstrakt: Aufrufer kennen nur diese
## Klasse, nie [Engpass]. Doubles sind konkrete Unterklassen, nie `mock()` auf dieser Klasse.
##
## Erlaubte Aufrufer nach der Matrix: Schiffe und Reisen (`kai_anfragen`, `kai_freigeben`,
## `kai_verlassen`), Fracht (`lade_regeln`, `wert_ersatz`) und Investitionen (`kais_setzen_pruefen`,
## `kais_setzen`, Teile von `kai_kaufen`; kein eigenes Kommando). Fehlaufrufe laufen über
## [method Fachsystem.fehler_melden]. Ein Schiff ist seine `quelle` als Ganzzahl.
##
## VORLÄUFIG: Rückgabetypen von `kai_anfragen` und der Teilprüfung legen die Stories 008 und 011
## endgültig fest.
@abstract
class_name EngpassApi
extends RefCounted

## Kommandoart `grundsatz_setzen` (Brennpunkte Story 019, ADR-0005 §8). Alias auf
## [constant Engpass.ART_GRUNDSATZ_SETZEN]: gleicher Wert, andere Systeme nennen ihn über die Api.
const ART_GRUNDSATZ_SETZEN = Engpass.ART_GRUNDSATZ_SETZEN
## Nutzdaten-Schlüssel `fach` von `grundsatz_setzen`. Alias auf [constant Engpass.NUTZ_FACH].
const NUTZ_FACH = Engpass.NUTZ_FACH
## Nutzdaten-Schlüssel `wahl` von `grundsatz_setzen`. Alias auf [constant Engpass.NUTZ_WAHL].
const NUTZ_WAHL = Engpass.NUTZ_WAHL

## Antwort auf `kai_anfragen` (GDD Regel 3).
enum Antwort { AM_KAI, WARTEN }


## Das Schiff [param schiff] fragt am Hafen [param hafen] einen Kai an (GDD Regel 3).
@abstract func kai_anfragen(schiff: int, hafen: int) -> Antwort
## Das Schiff gibt seinen Kai am Hafen frei; Wartende werden zugewiesen (GDD Regel 4).
@abstract func kai_freigeben(schiff: int, hafen: int) -> void
## Das wartende Schiff verlässt die Warteschlange des Hafens (GDD Regel 5).
@abstract func kai_verlassen(schiff: int, hafen: int) -> void
## Teilprüfung von `kai_kaufen`: ohne Wirkung; der Grund steht in [member PruefErgebnis.grund].
## Die Kais führt Engpass je [param besitzer] und Hafen (GDD Regel 6, Engpass Story 011 AC-B1).
## Gründe in dieser Reihenfolge: `hafen_unbekannt`, `kais_ungueltig`, `kais_unveraendert`.
@abstract func kais_setzen_pruefen(besitzer: int, hafen: int, zahl: int) -> PruefErgebnis
## Teilwirkung von `kai_kaufen`: setzt die Kaizahl von [param besitzer] am Hafen (GDD Regel 6).
@abstract func kais_setzen(besitzer: int, hafen: int, zahl: int) -> void
## Teil der Teilprüfung von `kai_kaufen` (Matrixzeile `investitionen>engpass`: Teilprüfung und -wirkung `kais_setzen`):
## wirkungsfrei, der Zuwachs `zahl − aktuell` der Kais von [param besitzer] am Hafen, mit Vorzeichen. Investitionen braucht
## ihn für `kein_rueckbau` (Zuwachs höchstens 0) und den Preis `kai_preis · Zuwachs`; die aktuelle Zahl selbst gibt Engpass nicht heraus.
## Ein unbekannter Hafen oder Besitzer hat 0 Kais. Nicht `@abstract`, weil die Doubles anderer Systeme sie nicht brauchen;
## der Standard meldet jeden Aufruf mit `push_error` und liefert 0.
func kais_setzen_zuwachs(_besitzer: int, _hafen: int, _zahl: int) -> int:
	push_error("EngpassApi.kais_setzen_zuwachs: nicht überschrieben")
	return 0
## Lade-Regeln für [param besitzer] am Hafen [param hafen] (GDD Regel 12).
@abstract func lade_regeln(besitzer: int, hafen: int) -> LadeRegeln
## Ordnungswert der Wahl `wertvoll` (GDD Formel `wert_ersatz`, Engpass Story 018): `erloes_je_teu` der
## Herkunft [param herkunft] nach [param ziel]. Lesend, wirkungsfrei; 0 ohne Wirtschaft oder bei unbekanntem Paar.
@abstract func wert_ersatz(herkunft: int, ziel: int) -> int
