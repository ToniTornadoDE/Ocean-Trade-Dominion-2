## Ein Lauf der Platzwahl über alle Häfen (Karte Regeln 10 und 11; Formel `ringe_ueberlappen`; ADR-0007 §6; Story
## karte/005). Rechnet die Häfen in fester Reihenfolge (aufsteigende Kennung) mit [method PlatzwahlHafen.rechnen]; ein Hafen
## ist die kleinste, nie geteilte Einheit und hängt nur von seiner eigenen [PlatzwahlHafen.Eingabe] ab. Darum gleicht jede
## Aufteilung in Schritte (Story 006) dem Lauf am Stück. Wann ein Lauf startet, legt Story 006 fest; nie je Bild, nie beim
## Ziehen.
class_name Platzwahl
extends RefCounted

## Ergebnis je Hafen: Kennung → [PlatzwahlHafen.Ergebnis].
var ergebnisse: Dictionary[int, PlatzwahlHafen.Ergebnis] = {}
## Kennungen der Häfen mit gekürztem Namen, aufsteigend (Protokoll für Story 017, AC-32).
var gekuerzt: PackedInt64Array = PackedInt64Array()


## Feste Reihenfolge eines Laufs: Eingaben aufsteigend nach Kennung (neue Liste).
static func reihenfolge(haefen: Array[PlatzwahlHafen.Eingabe]) -> Array[PlatzwahlHafen.Eingabe]:
	var folge: Array[PlatzwahlHafen.Eingabe] = haefen.duplicate()
	folge.sort_custom(func(a: PlatzwahlHafen.Eingabe, b: PlatzwahlHafen.Eingabe) -> bool: return a.kennung < b.kennung)
	return folge


## Lauf am Stück über [param haefen] mit den Werten [param w].
static func lauf(haefen: Array[PlatzwahlHafen.Eingabe], w: KarteWerte) -> Platzwahl:
	var p: Platzwahl = Platzwahl.new()
	var folge: Array[PlatzwahlHafen.Eingabe] = reihenfolge(haefen)
	var belegt: Array[Rect2] = []
	for e: PlatzwahlHafen.Eingabe in folge:
		e.belegt_vorher = belegt.duplicate()
		var erg: PlatzwahlHafen.Ergebnis = PlatzwahlHafen.rechnen(e, w)
		belegt.append_array(PlatzwahlHafen.belegte_plaetze(erg, e, w))
		p.ergebnisse[e.kennung] = erg
		if erg.name_form == PlatzwahlHafen.NAME_GEKUERZT:
			p.gekuerzt.append(e.kennung)
	ringe_setzen(p, folge, w)
	return p


## Ringstapel nach allen Häfen eines Laufs: Überlappen zwei Häfen mit einer dort wendenden eigenen Linie, zeigen beide einen
## Ring und die Ziffer. [param folge] ist die feste Reihenfolge des Laufs (Story 006 ruft das nach dem letzten Schritt).
static func ringe_setzen(p: Platzwahl, folge: Array[PlatzwahlHafen.Eingabe], w: KarteWerte) -> void:
	for i: int in folge.size():
		for j: int in range(i + 1, folge.size()):
			var a: PlatzwahlHafen.Eingabe = folge[i]
			var b: PlatzwahlHafen.Eingabe = folge[j]
			if KarteFormeln.ringe_ueberlappen(a.ort, b.ort, w.ring_luft, a.wendet_eigene_linie or b.wendet_eigene_linie):
				p.ergebnisse[a.kennung].ring_einzeln = true
				p.ergebnisse[b.kennung].ring_einzeln = true
