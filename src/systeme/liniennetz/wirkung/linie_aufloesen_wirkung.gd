## Wirkung von `linie_aufloesen` (Liniennetz Story 018, ADR-0005 §4 und §8, GDD Core Rule 13,
## TR-liniennetz-004 und 006).
##
## Wiederholt zuerst die Prüfkette aus [LinieAufloesenPruefung]; scheitert sie, geschieht nichts
## und es geht keine Meldung hinaus. Sonst setzt sie den Status Aufgelöst (Endzustand; die Linie
## bleibt mit ihrer Kennung im Zustand) und meldet danach `linie_aufgeloest` synchron, je genau
## einmal, in fester Reihenfolge: zuerst Schiffe und Reisen ([SchiffeApi]), dann Fracht
## ([FrachtApi]). Die Reihenfolge hält den Lauf deterministisch. Der Zustand ist vor den
## Meldungen geändert; die Empfänger sehen eine aufgelöste Linie. Die Wirkung plant nichts und
## reserviert nichts; wartende Abfahrten verfallen bei Schiffe und Reisen. Die Lage ist abgeleitet
## und wird nicht gespeichert; eine aufgelöste Linie hat nach Regel 13 die Lage `KEINE`.
class_name LinieAufloesenWirkung
extends RefCounted

var _pruefung: LinieAufloesenPruefung


## [param pruefung] ist die Kette, die vor jeder Wirkung erneut läuft.
func _init(pruefung: LinieAufloesenPruefung) -> void:
	_pruefung = pruefung


## Löst die Linie [param linie] des Besitzers [param besitzer] auf; liefert `&""` bei Erfolg,
## sonst den Grund der Kette und ändert nichts. [param schiffe] und [param fracht] dürfen null
## sein (nicht verdrahtet); ein fehlender Empfänger wird übersprungen.
func anwenden(zustand: LiniennetzZustand, schiffe: SchiffeApi, fracht: FrachtApi, linie: int,
		besitzer: int) -> StringName:
	var grund: StringName = _pruefung.pruefen(zustand, besitzer, linie)
	if grund != &"":
		return grund
	zustand.linie(linie).status = Linie.Status.AUFGELOEST
	if schiffe != null:
		schiffe.linie_aufgeloest(linie)
	if fracht != null:
		fracht.linie_aufgeloest(linie)
	return &""
