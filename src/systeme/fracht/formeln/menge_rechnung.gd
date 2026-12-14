## Formel `menge` von Fracht und Nachfrage (Fracht Story 007, GDD Regeln 4 und 5, Formulas `menge`
## und `deckel_teu`, ADR-0001, TR-fracht-004).
##
## Reine Funktionen auf Ganzzahlen: die Menge einer neuen Ladung in Stufen von `schritt` zwischen
## `menge_min` und `menge_max`, gekappt am Rest des Deckels `deckel_teu - wartend_ij`. Die Zahl der
## Stufen ist eine der drei Stellen, an denen `ab_div` gilt; die Stufe zieht `zufall_bereich(w1, stufen)`.
## Die Funktionen lesen und ändern keinen Zustand außer dem übergebenen Fehlerzähler.
class_name MengeRechnung
extends RefCounted


## Zahl der Stufen: `ab_div(menge_max - menge_min, schritt) + 1`.
static func stufen(regeln: FrachtRegeln, fehler: Fehlerzaehler) -> int:
	return Festkomma.ab_div(regeln.wert(&"menge_max") - regeln.wert(&"menge_min"),
			regeln.wert(&"schritt"), fehler) + 1


## Menge einer neuen Ladung:
## `min(menge_min + schritt * zufall_bereich(w1, stufen), deckel_teu - wartend_ij)`, nie unter 0.
## `wartend_ij`: wartende TEU am Ursprung mit diesem Ziel, jeder Besitzer (Regel 5).
static func menge(w1: int, wartend_ij: int, regeln: FrachtRegeln, fehler: Fehlerzaehler) -> int:
	var stufe: int = Zufall.zufall_bereich(w1, stufen(regeln, fehler), fehler)
	var roh: int = regeln.wert(&"menge_min") + regeln.wert(&"schritt") * stufe
	return maxi(mini(roh, regeln.wert(&"deckel_teu") - wartend_ij), 0)


## Wartende TEU je Ziel am Hafen `ursprung`, jeder Besitzer (Regel 5): umgeladene und
## zurückgegebene Ladung zählt mit. Fahrende Ladung zählt nicht. Eingabe für [method ZielWahl.waehlen]
## und [method menge].
static func wartend_je_ziel(zustand: FrachtZustand, ursprung: int) -> Dictionary[int, int]:
	var r: Dictionary[int, int] = {}
	for l: Ladung in zustand.wartende():
		if l.hafen == ursprung:
			r[l.ziel] = r.get(l.ziel, 0) + l.menge
	return r
