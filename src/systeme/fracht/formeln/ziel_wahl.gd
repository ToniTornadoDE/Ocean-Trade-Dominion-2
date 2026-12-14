## Formel `ziel` von Fracht und Nachfrage (Fracht Story 006, GDD Regel 4 und Formulas `ziel`,
## ADR-0001, ADR-0005 Abschnitt 5, TR-fracht-003, TR-fracht-004).
##
## Reine Funktion auf Ganzzahlen: wählt das Ziel einer neuen Ladung gewichtet nach `anz_eff`. Ziele
## in der Region des Ursprungs zählen mit `region_faktor`; Häfen, deren wartende Menge mit diesem
## Ziel am Ursprung `deckel_teu` erreicht, scheiden aus. Gezogen wird mit `zufall_bereich(w0, W)`,
## gewählt über die kumulierte Summe in Hafenkennung-Reihenfolge. Die Funktion liest keinen Zustand,
## ändert keinen Index und keinen Zähler und kennt kein Fließkomma. Ist W = 0, ruft sie
## `zufall_bereich` nicht auf und meldet "kein Ziel".
class_name ZielWahl
extends RefCounted

## Wert von [member Ergebnis.ziel], wenn es kein Ziel gibt (Hafenkennungen beginnen bei 1).
const KEIN_ZIEL: int = 0


## Ergebnis einer Wahl: `gesamt` ist W, `r` die Ziehung (-1, wenn nicht gezogen wurde), `ziel` die
## Hafenkennung oder [constant ZielWahl.KEIN_ZIEL].
class Ergebnis extends RefCounted:
	var gesamt: int = 0
	var r: int = -1
	var ziel: int = 0

	## Gibt es ein Ziel?
	func hat_ziel() -> bool:
		return ziel != ZielWahl.KEIN_ZIEL


## Wählt das Ziel.
## `anz_eff`: wirksame Anziehung je Hafenkennung (schon nach `nachfrage_faktor`); die Schlüssel sind
## die Kandidaten. `regionen`: Region je Hafenkennung. `wartend`: wartende TEU je Ziel am Ursprung
## (alle Besitzer, Regel 5); ein fehlender Eintrag zählt 0. `w0`: erster Zufallswert (0 bis 2^32 - 1).
static func waehlen(ursprung: int, w0: int, anz_eff: Dictionary[int, int],
		regionen: Dictionary[int, int], wartend: Dictionary[int, int], region_faktor: int,
		deckel_teu: int, fehler: Fehlerzaehler) -> Ergebnis:
	var erg: Ergebnis = Ergebnis.new()
	var kandidaten: Array[int] = anz_eff.keys()
	kandidaten.sort()
	var gewichte: Array[int] = []
	var haefen: Array[int] = []
	var region_i: int = regionen.get(ursprung, 0)
	for j: int in kandidaten:
		if j == ursprung or wartend.get(j, 0) >= deckel_teu:
			continue
		var g: int = anz_eff[j]
		if regionen.get(j, 0) == region_i:
			g *= region_faktor
		haefen.append(j)
		gewichte.append(g)
		erg.gesamt += g
	if erg.gesamt <= 0:
		return erg
	erg.r = Zufall.zufall_bereich(w0, erg.gesamt, fehler)
	var kum: int = 0
	for k: int in haefen.size():
		kum += gewichte[k]
		if kum > erg.r:
			erg.ziel = haefen[k]
			return erg
	return erg
