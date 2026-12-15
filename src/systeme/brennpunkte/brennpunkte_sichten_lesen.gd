## Gemeinsame Lesehelfer der Register-Adapter von Brennpunkte (Story 020). Reine Funktionen über
## Lesesichten; sie kennen nur `*Lesesicht`-Klassen und Weltdaten (ADR-0005 §8).
class_name BrennpunkteSichtenLesen
extends RefCounted


## Zahl der Schiffe der [param linie], die am [param hafen] in der Kai-Warteschlange stehen (Zustand
## „wartet auf Kai“, ohne Ausscheidende); 0 ohne Schiffe-Sicht.
static func kai_wartende(schiffe: SchiffeLesesicht, linie: int, hafen: int) -> int:
	if schiffe == null:
		return 0
	var n: int = 0
	for s: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
		if s.linie == linie and s.hafen == hafen and not s.ausscheidend \
				and s.zustand == SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI:
			n += 1
	return n


## Bezugsklasse einer Linie (Schiffe Regel 4): die Klasse mit den meisten zugeteilten Schiffen, bei
## Gleichstand die mit der kleineren `geschwindigkeit`, dann die kleinere Kennung. [param zugeteilt] bildet
## Klassenkennung auf Schiffszahl ab. 0, wenn die Weltdaten keine Klasse haben.
static func bezugsklasse(welt: WeltLeser, zugeteilt: Dictionary[int, int]) -> int:
	var beste: int = 0
	var beste_zahl: int = 0
	var beste_geschw: int = 0
	var klassen: PackedInt64Array = welt.klassen()
	for id: int in klassen:
		var zahl: int = zugeteilt.get(id, 0)
		var geschw: int = welt.feld(WeltLeser.ART_KLASSE, id, &"geschwindigkeit")
		if beste == 0 or zahl > beste_zahl or (zahl == beste_zahl and geschw < beste_geschw):
			beste = id
			beste_zahl = zahl
			beste_geschw = geschw
	return beste
