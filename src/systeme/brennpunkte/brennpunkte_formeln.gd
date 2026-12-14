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

## Kennung „keine Abfahrt“ für `letzte_abfahrt` (wie `KEINE` in Liniennetz und Takt).
const KEINE_ABFAHRT: int = -1
## Skala der Schwere: 1000 liegt an der Schwelle.
const SCHWERE_SKALA: int = 1000
## Faktor der Fensterteile (Produkt aus Summe und 1000 mal 1000, siehe GDD `schwere_takt`).
const TEIL_SKALA: int = 1000000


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


## Schwere eines Frachtbergs: `rund_div(wartend_hl * 1000, frachtberg_teu)`.
static func schwere_frachtberg(wartend: int, schwelle_teu: int, fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(wartend * SCHWERE_SKALA, schwelle_teu, fehler)


## Schwere einer leeren Linie: `1000 + rund_div((leer_schwelle_pm - fuellung_pm) * 1000, leer_schwelle_pm)`.
static func schwere_leer(fuellung: int, leer_schwelle_pm: int, fehler: Fehlerzaehler) -> int:
	return SCHWERE_SKALA + Festkomma.rund_div(
			(leer_schwelle_pm - fuellung) * SCHWERE_SKALA, leer_schwelle_pm, fehler)


## `teil_mittel` einer Richtung. Zählt nur bei vollem Fenster (`anzahl == fenster_n`, `anzahl > 0`) und
## `summe * 1000 > anzahl * takt_s * (1000 + lage_schwelle_pm)` (Bedingung der `lage`-Formel), sonst 0.
static func teil_mittel(summe: int, anzahl: int, fenster_n: int, takt_s: int, lage_schwelle_pm: int,
		fehler: Fehlerzaehler) -> int:
	if anzahl <= 0 or anzahl != fenster_n:
		return 0
	var grenze: int = anzahl * takt_s * (SCHWERE_SKALA + lage_schwelle_pm)
	if summe * SCHWERE_SKALA <= grenze:
		return 0
	return Festkomma.rund_div(summe * TEIL_SKALA, grenze, fehler)


## `teil_frueh` einer Richtung. Zählt nur bei mindestens einem Abstand und
## `min(abstaende) * 1000 > takt_s * (1000 + lage_schwelle_pm)`, sonst 0.
static func teil_frueh(abstaende: Array[int], takt_s: int, lage_schwelle_pm: int,
		fehler: Fehlerzaehler) -> int:
	if abstaende.is_empty():
		return 0
	var kleinster: int = abstaende[0]
	for a: int in abstaende:
		kleinster = mini(kleinster, a)
	var grenze: int = takt_s * (SCHWERE_SKALA + lage_schwelle_pm)
	if kleinster * SCHWERE_SKALA <= grenze:
		return 0
	return Festkomma.rund_div(kleinster * TEIL_SKALA, grenze, fehler)


## `teil_still` einer Richtung. Zählt nur bei `letzte_abfahrt != KEINE_ABFAHRT` und
## `t_jetzt - letzte_abfahrt > 2 * takt_s`, sonst 0; Ergebnis `rund_div((t_jetzt - letzte_abfahrt) * 1000, 2 * takt_s)`.
static func teil_still(t_jetzt: int, letzte_abfahrt: int, takt_s: int, fehler: Fehlerzaehler) -> int:
	if letzte_abfahrt == KEINE_ABFAHRT:
		return 0
	var stand: int = t_jetzt - letzte_abfahrt
	if stand <= 2 * takt_s:
		return 0
	return Festkomma.rund_div(stand * SCHWERE_SKALA, 2 * takt_s, fehler)


## `schwere_takt`: Maximum über die übergebenen Teile (beide Richtungen, je drei Teile). Leer ergibt 0.
static func schwere_takt(teile: Array[int]) -> int:
	var groesstes: int = 0
	for t: int in teile:
		groesstes = maxi(groesstes, t)
	return groesstes
