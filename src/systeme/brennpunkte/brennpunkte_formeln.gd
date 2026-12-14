## Reine Formeln von Brennpunkte und Maßnahmen (Brennpunkte Story 003; GDD Formulas `wartend_hl` und
## `frachtberg_teu`; TR-brennpunkte-003; ADR-0005 Abschnitt 3, ADR-0001).
## Nur statische Funktionen über Ganzzahlen: kein Zustand, kein Fließkomma, keine Lesesicht-Objekte.
## Divisionen laufen über `Festkomma.rund_div`. Die Bezugsklasse und `kapazitaet` löst der Aufrufer
## aus Liniennetz- und Weltdaten-Lesesicht auf; die Formel bekommt nur `kap_bezug`.
class_name BrennpunkteFormeln
extends RefCounted

## Kennung für „kein Weg“ als erste Linie: zählt zu keiner Linie.
const KEIN_WEG: int = -1
## Teiler der Promille-Skala von `frachtberg_pm`.
const PROMILLE: int = 1000


## Summe der am Hafen wartenden TEU, deren erste Linie `linie` ist (`wartend_hl`).
## `teu_je_ziel[i]` und `erste_linie_je_ziel[i]` gehören zum selben Ziel. Einträge mit `KEIN_WEG`
## oder anderer Linie zählen nicht. Bei ungleich langen Feldern zählt nur das gepaarte Stück.
static func wartend_hl(linie: int, teu_je_ziel: Array[int], erste_linie_je_ziel: Array[int]) -> int:
	var summe: int = 0
	var n: int = mini(teu_je_ziel.size(), erste_linie_je_ziel.size())
	for i: int in n:
		if erste_linie_je_ziel[i] == linie:
			summe += teu_je_ziel[i]
	return summe


## Schwelle des Frachtbergs: `rund_div(kap_bezug * frachtberg_pm, 1000)`. `kap_bezug` ist die
## `kapazitaet` der Bezugsklasse der Linie (ohne Schiffe Küstenfrachter).
static func frachtberg_teu(kap_bezug: int, frachtberg_pm: int, fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(kap_bezug * frachtberg_pm, PROMILLE, fehler)


## Ein Frachtberg liegt vor, wenn `wartend_hl >= frachtberg_teu`.
static func ist_frachtberg(wartend: int, schwelle_teu: int) -> bool:
	return wartend >= schwelle_teu


## Füllung der Linie in Promille: `rund_div(1000 * Σ ladung_teu, Σ kapazitaet)`, nach Kapazität gewichtet.
## Der Aufrufer reicht nur Schiffe in Fahrt auf einem Abschnitt der Linie, ohne Überführung und ohne
## `ausscheidend`; `ladung_je_schiff[i]` und `kapazitaet_je_schiff[i]` gehören zum selben Schiff.
## Bei Σ kapazitaet = 0 (nur leere Eingabe) ist das Ergebnis 0 und `fehler` steigt; für eine Aussage
## über die Linie gilt `leere_linie`, das vorher auf `leer_min_schiffe` prüft.
static func fuellung_pm(ladung_je_schiff: Array[int], kapazitaet_je_schiff: Array[int],
		fehler: Fehlerzaehler) -> int:
	var ladung: int = 0
	var kapazitaet: int = 0
	var n: int = mini(ladung_je_schiff.size(), kapazitaet_je_schiff.size())
	for i: int in n:
		ladung += ladung_je_schiff[i]
		kapazitaet += kapazitaet_je_schiff[i]
	return Festkomma.rund_div(PROMILLE * ladung, kapazitaet, fehler)


## Befund „leere Linie“: `n_fahrt >= leer_min_schiffe` und `fuellung_pm < leer_schwelle_pm` und an keinem
## Hafen der Linie `wartend_hl >= frachtberg_teu`. `n_fahrt` ist die Länge der Schiffsfelder (siehe
## `fuellung_pm`). `frachtberg_an_einem_hafen` kommt aus der rohen Schwelle (`ist_frachtberg`), nicht aus
## der Brennpunktliste. Unter `leer_min_schiffe` gibt es keine Aussage (false) und keine Division.
static func leere_linie(ladung_je_schiff: Array[int], kapazitaet_je_schiff: Array[int],
		leer_min_schiffe: int, leer_schwelle_pm: int, frachtberg_an_einem_hafen: bool,
		fehler: Fehlerzaehler) -> bool:
	var n_fahrt: int = mini(ladung_je_schiff.size(), kapazitaet_je_schiff.size())
	if n_fahrt < leer_min_schiffe or n_fahrt == 0:
		return false
	if frachtberg_an_einem_hafen:
		return false
	return fuellung_pm(ladung_je_schiff, kapazitaet_je_schiff, fehler) < leer_schwelle_pm
