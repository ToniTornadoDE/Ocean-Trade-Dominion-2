## Bezugsklasse einer Linie für die Planung (Schiffe und Reisen Story 003, GDD Formulas
## "Folgen für die Planung", AC-6). Reine Funktionen ohne Zustand: gleiche Eingabe, gleiche
## Antwort, keine Wirkung auf Zähler oder Fehlerzähler (ADR-0005 §3).
##
## Regel: die Klasse mit den meisten zugeteilten Schiffen, bei Gleichstand die mit der kleineren
## `geschwindigkeit`, bei weiterem Gleichstand die kleinere Kennung. Ohne Schiffe, und für eine
## noch nicht angelegte Linie, ist jede Zahl 0; dann entscheidet allein die kleinste
## `geschwindigkeit`, das ist der Küstenfrachter. Der Code nennt keine Klasse über eine Kennung.
class_name Bezugsklasse
extends RefCounted

## Keine Klasse in den Weltdaten.
const KEINE: int = 0

## Kennung der Bezugsklasse. `zugeteilt` bildet Klassenkennung auf die Zahl der zugeteilten Schiffe
## ab (ausscheidende Schiffe zählen nicht, Regel 4); eine fehlende Klasse zählt als 0. Die
## `geschwindigkeit` liest die Funktion aus den Weltdaten. Liefert [constant KEINE], wenn die
## Weltdaten keine Klasse haben (Lader lehnt das ab).
static func bestimmen(welt: WeltLeser, zugeteilt: Dictionary[int, int]) -> int:
	var beste: int = KEINE
	var beste_zahl: int = 0
	var beste_geschw: int = 0
	for id: int in welt.klassen():
		var zahl: int = zugeteilt.get(id, 0)
		var geschw: int = welt.feld(WeltLeser.ART_KLASSE, id, &"geschwindigkeit")
		if beste == KEINE or zahl > beste_zahl or (zahl == beste_zahl and geschw < beste_geschw):
			beste = id
			beste_zahl = zahl
			beste_geschw = geschw
	return beste


## Zählt die Schiffe der Linie `linie` je Klasse. Ausscheidende Schiffe und Schiffe anderer Linien
## zählen nicht. `kennung_von` ist ein Callable `(klasse: StringName) -> int`, das die Klassenkennung
## der Weltdaten liefert; so kennt diese Funktion weder Namen noch Kennungen der Klassen.
static func zaehlen(schiffe: Array[Schiff], linie: int, kennung_von: Callable) -> Dictionary[int, int]:
	var zahlen: Dictionary[int, int] = {}
	for s: Schiff in schiffe:
		if s.linie != linie or s.ausscheidend:
			continue
		var id: int = kennung_von.call(s.klasse)
		zahlen[id] = zahlen.get(id, 0) + 1
	return zahlen
