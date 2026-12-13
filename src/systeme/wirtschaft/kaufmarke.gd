## Kaufmarke eines Schiffs in der laufenden Periode (Story 006, GDD Regel 7).
##
## Hält Klasse und Kaufsekunde, damit die Betriebskosten das Schiff erst ab
## seiner Kaufsekunde zählen. Die Marken werden mit der neuen Periode geleert.
class_name Kaufmarke
extends RefCounted

## Schiffsklasse aus den Weltdaten.
var klasse: StringName = &""
## Weltsekunde des Kaufs.
var kaufsekunde: int = 0


## Baut eine Marke für `klasse` und `sekunde`.
static func neu(klasse_neu: StringName, sekunde: int) -> Kaufmarke:
	var k: Kaufmarke = Kaufmarke.new()
	k.klasse = klasse_neu
	k.kaufsekunde = sekunde
	return k


## Tiefe Kopie der Marke.
func kopie() -> Kaufmarke:
	return Kaufmarke.neu(klasse, kaufsekunde)
