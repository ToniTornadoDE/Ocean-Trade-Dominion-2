## Wirkung von `takt_setzen` (Liniennetz Story 014, ADR-0005 §4 und §8, GDD Core Rule 10,
## TR-liniennetz-004 und 006).
##
## Wiederholt zuerst die Prüfkette aus [TaktSetzenPruefung]; scheitert sie, geschieht nichts und es
## geht keine Meldung hinaus (AC-63). Sonst setzt sie in fester Reihenfolge die neue Stufe, leert
## die Fenster `abstaende` beider Richtungen und setzt `takt_seit` auf die Kommandosekunde; erst
## danach meldet sie `takt_geaendert(linie)` genau einmal und synchron an Schiffe und Reisen
## ([SchiffeApi]). Der Empfänger sieht also den neuen Zustand (AC-62). `letzte_abfahrt` und
## `letzte_gefahren` bleiben unberührt; die Wirkung plant und reserviert nichts (AC-34). Die
## Eingriffs-ID liest sie nie. Die neuen Zeiten wartender Schiffe holt Schiffe danach über
## `abfahrten_neu`. Die Sonderfälle um die Kommandosekunde entscheidet [AbfahrtGefahren] mit
## `takt_seit` (AC-88).
class_name TaktSetzenWirkung
extends RefCounted

var _pruefung: TaktSetzenPruefung


## [param pruefung] ist die Kette, die vor jeder Wirkung erneut läuft.
func _init(pruefung: TaktSetzenPruefung) -> void:
	_pruefung = pruefung


## Setzt die Stufe [param stufe] der Linie [param linie] für den Besitzer [param besitzer] zur
## Kommandosekunde [param t_kommando]; liefert `&""` bei Erfolg, sonst den Grund der Kette und
## ändert nichts. [param schiffe] darf null sein (nicht verdrahtet); dann entfällt die Meldung.
func anwenden(zustand: LiniennetzZustand, schiffe: SchiffeApi, linie: int, besitzer: int,
		stufe: int, t_kommando: int) -> StringName:
	var grund: StringName = _pruefung.pruefen(zustand, besitzer, linie, stufe)
	if grund != &"":
		return grund
	var l: Linie = zustand.linie(linie)
	l.takt_stufe = stufe
	l.hin.abstaende.clear()
	l.zurueck.abstaende.clear()
	l.takt_seit = t_kommando
	if schiffe != null:
		schiffe.takt_geaendert(linie)
	return &""
