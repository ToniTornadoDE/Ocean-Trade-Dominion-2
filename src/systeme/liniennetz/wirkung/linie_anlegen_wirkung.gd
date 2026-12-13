## Wirkung von `linie_anlegen` (Liniennetz Story 007, ADR-0005 §4 und §6, GDD Core Rules 1 bis 5,
## TR-liniennetz-001 und 004).
##
## Wiederholt zuerst die Prüfkette aus [LinieAnlegenPruefung]; scheitert sie, geschieht nichts
## und der Aufrufer meldet den Fehlaufruf. Sonst legt sie genau eine aktive Linie mit der vom Kern
## vorgemerkten `quelle` an und meldet [method LinienMelder.linie_angelegt] einmal, synchron.
## Das Anlegen berührt nur den Zustand des Liniennetzes und die Meldung.
class_name LinieAnlegenWirkung
extends RefCounted

## Grund: die `quelle` ist ungültig, gehört einem anderen Besitzer oder ist schon vergeben.
const GRUND_QUELLE: StringName = &"quelle_ungueltig"

var _pruefung: LinieAnlegenPruefung


## [param pruefung] ist die Kette, die vor jeder Wirkung erneut läuft.
func _init(pruefung: LinieAnlegenPruefung) -> void:
	_pruefung = pruefung


## Legt die Linie an; liefert `&""` bei Erfolg, sonst den Grund und ändert nichts. Die Hafenfolge
## wird kopiert. [param melder] darf null sein (kein Empfänger verdrahtet).
func anwenden(zustand: LiniennetzZustand, melder: LinienMelder, quelle: int, besitzer: int,
		haefen: Array[int], stufe: int) -> StringName:
	var grund: StringName = _pruefung.pruefen(zustand, besitzer, haefen, stufe)
	if grund != &"":
		return grund
	if not Kennungen.quelle_gueltig(quelle) or Kennungen.besitzer_von(quelle) != besitzer \
			or zustand.hat(quelle):
		return GRUND_QUELLE
	var linie: Linie = Linie.new(quelle, besitzer, haefen, stufe)
	zustand.setzen(linie)
	if melder != null:
		melder.linie_angelegt(quelle)
	return &""
