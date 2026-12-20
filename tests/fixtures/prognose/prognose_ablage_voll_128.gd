## Fixture `ablage_voll_128` der Prognose (GDD prognose.md, Doubles und Fixtures): 128 Einträge mit festen Eingriffs-IDs 1 bis 128,
## abwechselnd mit und ohne eigenen Nachweis (ID ungerade: mit, gerade: ohne). Dazu `P0-128` aus [code]prognose_p0.gd[/code].
extends RefCounted

const ANZAHL: int = 128
const ART: int = 7


## Baut die volle Ablage mit `ablage_max` 128; jeder Eintrag trägt einen Messpunkt.
static func bauen() -> PrognoseAblage:
	var a: PrognoseAblage = PrognoseAblage.new(ANZAHL)
	for id: int in range(1, ANZAHL + 1):
		a.anlegen(id, ART, id % 2 == 1)
		a.messpunkt_anfuegen(id, id * 10, id * 1000, 1, 0)
	return a
