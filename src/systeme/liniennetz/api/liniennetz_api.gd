## Aufrufbare Schnittstelle des Liniennetzes für andere Fachsysteme (Liniennetz Story 005,
## ADR-0005 §8, TR-liniennetz-004). Abstrakt: Aufrufer kennen nur diese Klasse, nie [Liniennetz].
##
## Erlaubte Aufrufer nach der Matrix: Schiffe und Reisen (`abfahrt_*`, `abfahrten_neu`) und
## Investitionen und Netzstile (`linie_anlegen*`, `linie_aufloesen*`). Eine Linie wird über ihre
## `quelle` angesprochen. Bei einer unbekannten oder aufgelösten Linie bleibt der Zustand, das
## System meldet den Fehlaufruf über `fehler_melden` (GDD Edge Cases).
##
## VORLÄUFIG: Die Zeit (`t_bereit`, `t_jetzt`) übergibt der Aufrufer in ganzen Sekunden Spielzeit;
## ob das Liniennetz sie später aus einer Lesesicht holt, legen die Stories 011 bis 017 fest.
@abstract
class_name LiniennetzApi
extends RefCounted

## Status einer Linie (Liniennetz Story 029, ADR-0005 §8). Alias auf [enum Linie.Status]: gleiche
## Werte. Andere Systeme nennen den Enum über die Api, nie über [Linie].
const Status = Linie.Status
## Fahrtrichtung einer Linie (Liniennetz Story 029, ADR-0005 §8). Alias auf [enum Linie.Richtung]:
## gleiche Werte. Andere Systeme nennen den Enum über die Api, nie über [Linie].
const Richtung = Linie.Richtung
## Kommandoart `takt_setzen` (Brennpunkte Story 019, ADR-0005 §8). Alias auf
## [constant Liniennetz.ART_TAKT_SETZEN]: gleicher Wert, andere Systeme nennen ihn über die Api.
const ART_TAKT_SETZEN = Liniennetz.ART_TAKT_SETZEN
## Nutzdaten-Schlüssel `linie` von `takt_setzen`. Alias auf [constant Liniennetz.NUTZ_LINIE].
const NUTZ_LINIE = Liniennetz.NUTZ_LINIE
## Nutzdaten-Schlüssel `stufe` von `takt_setzen`. Alias auf [constant Liniennetz.NUTZ_STUFE].
const NUTZ_STUFE = Liniennetz.NUTZ_STUFE


## Ergebnis von [method abfahrt_reservieren]: Abfahrtszeit und Kennung der Abfahrt.
class Reservierung:
	extends RefCounted
	## `t_abfahrt` in Spielzeit-Sekunden.
	var t_abfahrt: int = 0
	## Zähler der Kennung der Abfahrt; 0, wenn keine entstand (Fehlaufruf). Eindeutig erst mit
	## [member abfahrt] (Zähler 0 ist ein gültiger Wert).
	var kennung: int = 0
	## Kennung der Abfahrt (`quelle` der Linie und Zähler); null, wenn keine entstand.
	var abfahrt: AbfahrtKennung = null


## Reserviert die nächste Abfahrt der Linie in [param richtung]; [param t_bereit] ist die
## Spielzeit beim Aufruf (GDD Regel 8).
@abstract func abfahrt_reservieren(linie: int, richtung: Linie.Richtung, t_bereit: int) -> Reservierung
## Meldet das tatsächliche Ablegen in [param t_jetzt] (GDD Regel 8, Abstände).
@abstract func abfahrt_erfolgt(linie: int, richtung: Linie.Richtung, t_jetzt: int) -> void
## Liefert [param n] neue Abfahrtszeiten nach einem Taktwechsel, in Reservierungsreihenfolge.
@abstract func abfahrten_neu(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]
## Liefert [param n] Zeiten, wenn ein wartendes Schiff die Linie verlässt (GDD Regel 14).
@abstract func abfahrt_storniert(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]
## Teilprüfung von `linie_kaufen`: Hafenfolge, Stufe und Besitzer prüfen, ohne Wirkung.
@abstract func linie_anlegen_pruefen(besitzer: int, haefen: Array[int], stufe: int) -> PruefErgebnis
## Teilwirkung von `linie_kaufen`: legt die Linie mit der von der Prüfung vorgemerkten [param quelle] an.
@abstract func linie_anlegen(quelle: int, besitzer: int, haefen: Array[int], stufe: int, t_jetzt: int) -> void
## Teilprüfung von `linie_aufloesen` ohne Wirkung.
@abstract func linie_aufloesen_pruefen(linie: int, besitzer: int) -> PruefErgebnis
## Teilwirkung von `linie_aufloesen`: setzt den Status Aufgelöst.
@abstract func linie_aufloesen(linie: int) -> void
