## Urteil über die Lage einer Linie (Liniennetz Story 019 und 020, GDD Formulas `lage`,
## TR-liniennetz-008, TR-liniennetz-009, ADR-0005 §3).
##
## Reine Funktion der Richtungszustände und der Regeldaten: Die Lage wird gelesen, nie gespeichert,
## und die Funktion schreibt weder in die Richtungszustände noch sonst irgendwohin. Alle Vergleiche
## laufen über Multiplikation in 64-Bit-Ganzzahlen (größtes Produkt `summe · 1000`, rund 5,2 · 10^13);
## es gibt keine Division und kein Fließkomma. Rangfolge: `ohne_schiffe`, dann `zu_langsam`
## (Fenster, Frühurteil oder Stillstand), dann `wird_gemessen`, sonst `im_takt`. Den Grund liefert
## [LageGrund].
class_name LageUrteil
extends RefCounted

## Die Lagen der Linie.
enum Lage { IM_TAKT, HINKT, UNTERBESETZT, WIRD_GEMESSEN, OHNE_SCHIFFE }

## Nenner der Schwelle: `lage_schwelle_pm` ist ein Anteil in Promille.
const PROMILLE: int = 1000
## Stillstand beginnt nach mehr als dieser Zahl Takte ohne Abfahrt. Feste Regel, kein Tuning-Knopf:
## GDD liniennetz-und-takt, Formel `lage`, Bedingung `t_jetzt − letzte_abfahrt > 2 · takt_s`
## (Tabelle der Tuning-Knöpfe führt nur `lage_schwelle_pm`).
const STILLSTAND_TAKTE: int = 2


## Urteilt über die beiden Richtungen [param hin] und [param zurueck].
## [param takt_s] ist der Takt der Stufe, [param laengster_takt_s] das Maximum von `takt_stufen_s`
## (nicht die letzte Listenstelle), [param fenster_n] das N aus `abstaende_fenster` und
## [param schwelle_pm] das `lage_schwelle_pm`. Bei `zu_langsam` ergibt die längste Stufe
## `UNTERBESETZT`, jede andere `HINKT`; sonst `WIRD_GEMESSEN`, wenn eine Richtung weniger als N
## Einträge hat, andernfalls `IM_TAKT`. Ohne zugeteiltes Schiff ([param schiffe_zugeteilt] gleich 0)
## ist die Lage immer `OHNE_SCHIFFE`. [param t_jetzt] ist die Spielzeit in Sekunden (`laufzeit_s()`).
static func lage(hin: RichtungZustand, zurueck: RichtungZustand, takt_s: int,
		laengster_takt_s: int, fenster_n: int, schwelle_pm: int, t_jetzt: int,
		schiffe_zugeteilt: int) -> Lage:
	if schiffe_zugeteilt == 0:
		return Lage.OHNE_SCHIFFE
	if abstaende_zu_langsam(hin.abstaende, takt_s, fenster_n, schwelle_pm) \
			or abstaende_zu_langsam(zurueck.abstaende, takt_s, fenster_n, schwelle_pm) \
			or stillstand(hin.letzte_abfahrt, takt_s, t_jetzt) \
			or stillstand(zurueck.letzte_abfahrt, takt_s, t_jetzt):
		return Lage.UNTERBESETZT if takt_s == laengster_takt_s else Lage.HINKT
	if hin.abstaende.size() < fenster_n or zurueck.abstaende.size() < fenster_n:
		return Lage.WIRD_GEMESSEN
	return Lage.IM_TAKT


## Wahr, wenn eine Richtung stillsteht: `letzte_abfahrt` ist gesetzt und `t_jetzt − letzte_abfahrt`
## liegt über `2 · takt_s`. Ein ungesetzter Wert (`KEINE`) und eine `letzte_abfahrt` in der Zukunft
## lösen nie aus (negative Differenz).
static func stillstand(letzte_abfahrt: int, takt_s: int, t_jetzt: int) -> bool:
	if letzte_abfahrt == RichtungZustand.KEINE:
		return false
	return t_jetzt - letzte_abfahrt > STILLSTAND_TAKTE * takt_s


## Wahr, wenn das Fenster einer Richtung `zu_langsam` auslöst: volles Fenster über der Schwelle
## oder Frühurteil (kleinster Eintrag über der Schwelle). Ein leeres Fenster löst nichts aus.
static func abstaende_zu_langsam(abstaende: Array[int], takt_s: int, fenster_n: int,
		schwelle_pm: int) -> bool:
	var anzahl: int = abstaende.size()
	if anzahl == 0:
		return false
	var grenze: int = PROMILLE + schwelle_pm
	var summe: int = 0
	var kleinster: int = abstaende[0]
	for wert: int in abstaende:
		summe += wert
		kleinster = mini(kleinster, wert)
	if anzahl == fenster_n and summe * PROMILLE > anzahl * takt_s * grenze:
		return true
	return kleinster * PROMILLE > takt_s * grenze
