## Formel `lohnt_ab` der Prognose (GDD prognose.md, Regel 8; TR-prognose-013): der früheste Messpunkt, ab dem die Richtung an
## ihm und an allen späteren erreichten Messpunkten Plus ist. Reine Ganzzahl-Funktion ohne Wirkung.
## `j* = max{ j in 1..r : stufe_idx_j <= 0 }` (0 ohne solches j); `lohnt_ab = messpunkte_s[j* + 1]`, wenn j* < r, sonst entfällt
## die Angabe. Vor dem Horizont (r kleiner als die Zahl der Messpunkte) ist die Angabe vorläufig.
class_name PrognoseLohntAb
extends RefCounted


## Ergebnis der Formel.
class Ergebnis extends RefCounted:
	## Wahr, wenn eine Angabe vorliegt; sonst entfällt sie.
	var da: bool = false
	## 0-basierter Index des Messpunkts in `messpunkte_s`; −1, wenn die Angabe entfällt.
	var messpunkt_idx: int = -1
	## Der Messpunkt in Sekunden; −1, wenn die Angabe entfällt.
	var sekunden: int = -1
	## Wahr, solange der Horizont nicht erreicht ist: Die Angabe kann sich noch verschieben.
	var vorlaeufig: bool = false


## Rechnet `lohnt_ab` aus den Stufen der ersten r erreichten Messpunkte ([param stufen], −3 bis +3, in der Reihenfolge
## der Messpunkte) und den Messpunkten [param messpunkte_s]. Mehr Stufen als Messpunkte sind ein Programmfehler: Die Angabe
## entfällt dann.
static func rechnen(stufen: Array[int], messpunkte_s: Array[int]) -> Ergebnis:
	var e: Ergebnis = Ergebnis.new()
	var r: int = stufen.size()
	if r == 0 or r > messpunkte_s.size():
		return e
	e.vorlaeufig = r < messpunkte_s.size()
	var j_stern: int = 0
	for j: int in range(r, 0, -1):
		if stufen[j - 1] <= 0:
			j_stern = j
			break
	if j_stern >= r:
		return e
	e.da = true
	e.messpunkt_idx = j_stern
	e.sekunden = messpunkte_s[j_stern]
	return e
