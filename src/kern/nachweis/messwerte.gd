## Die fünf Messwerte eines Verlaufs an einer Sekunde, nur Besitzer 1 (Nachweis Regel 3, ADR-0006 §3 Key Interfaces,
## TR-nachweis-003). Reiner Wertträger aus Ganzzahlen: Der Nachweis füllt ihn mit `messwerte_lesen` und legt ihn ab.
class_name Messwerte
extends RefCounted

## Die ausdrücklich übergebene Sekunde, zu der gelesen wurde (nie aus der Laufzeit genommen).
var t_s: int = 0
## `wert_kumuliert(erloes, t)` (Rohzahl Geld).
var erloes: int = 0
## `wert_kumuliert(teu, t)`.
var teu_abgeliefert: int = 0
## `wert_kumuliert(betrieb, t)`, inklusive laufender Periode (Rohzahl Geld).
var betriebskosten: int = 0
## `wartezeit_kai_s` des Besitzers 1.
var wartezeit_kai_s: int = 0
## Wartende TEU des Besitzers 1 im gemessenen Stand (Bestand, keine Differenz).
var fracht_wartend_teu: int = 0
## Falsch, wenn ein Summand von `erloes` oder `betrieb` gesättigt oder `t` nicht belastbar ist (GDD Formel
## `wert_gueltig`). Die Ungültigkeit von `teu` steht getrennt in [member teu_gueltig].
var gueltig: bool = true
## Gültigkeit von `teu_abgeliefert` (ein ungültiger Erklärwert setzt nur dessen Beitrag auf 0, nicht [member gueltig]).
var teu_gueltig: bool = true
## Ob [member wartezeit_kai_s] zur Sekunde [member t_s] gilt. Die Schiffe-Lesesicht liest zur Laufzeit des
## Verlaufs und nimmt keine Sekunde an; der Wert gilt nur, wenn die Sicht bei `t_s` gebaut wurde.
var wartezeit_zur_sekunde: bool = true


## Hauptwert: Betriebsergebnis `erloes − betriebskosten` (Kauf, Kredit, Zins und Tilgung gehen nicht ein).
func betriebsergebnis() -> int:
	return erloes - betriebskosten
