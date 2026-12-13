## Prüfkette von `takt_setzen` (Liniennetz Story 008, ADR-0005 §4, GDD Tabelle `takt_setzen`,
## TR-liniennetz-004).
##
## Wirkungsfrei: liest nur Zustand und Regeldaten, ändert nichts und meldet keinen Fehler. Die
## Gründe stehen in [constant GRUENDE] in der Reihenfolge der GDD-Tabelle; der erste Verstoß
## gewinnt. Eine Stufe, die die Schiffe der Linie nicht erreichen können, wird nicht abgelehnt;
## die Erlaubnis entscheidet der Sender (Brennpunkte und Maßnahmen).
class_name TaktSetzenPruefung
extends RefCounted

## Grund: die Linie wurde nie vergeben.
const GRUND_LINIE_UNBEKANNT: StringName = &"linie_unbekannt"
## Grund: die Linie gehört einem anderen Besitzer als dem Kommando.
const GRUND_NICHT_BESITZER: StringName = &"nicht_besitzer"
## Grund: die Linie ist aufgelöst.
const GRUND_LINIE_AUFGELOEST: StringName = &"linie_aufgeloest"
## Grund: die Stufe liegt außerhalb von `takt_stufen_s`.
const GRUND_TAKT_UNGUELTIG: StringName = &"takt_ungueltig"
## Grund: die Stufe ist schon die aktuelle der Linie.
const GRUND_TAKT_UNVERAENDERT: StringName = &"takt_unveraendert"
## Alle Gründe in Prüfreihenfolge.
const GRUENDE: Array[StringName] = [
	GRUND_LINIE_UNBEKANNT, GRUND_NICHT_BESITZER, GRUND_LINIE_AUFGELOEST,
	GRUND_TAKT_UNGUELTIG, GRUND_TAKT_UNVERAENDERT,
]

var _stufen: Taktstufen


## [param regeldaten] liefert die Stufen.
func _init(regeldaten: LiniennetzRegeldaten) -> void:
	_stufen = Taktstufen.new(regeldaten)


## Erster Verstoß in Tabellenreihenfolge, sonst `&""`. [param quelle] ist die Linie,
## [param besitzer] der Besitzer des Kommandos. Ändert [param zustand] nie.
func pruefen(zustand: LiniennetzZustand, besitzer: int, quelle: int, stufe: int) -> StringName:
	if not zustand.hat(quelle):
		return GRUND_LINIE_UNBEKANNT
	var linie: Linie = zustand.linie(quelle)
	if linie.besitzer != besitzer:
		return GRUND_NICHT_BESITZER
	if linie.status != Linie.Status.AKTIV:
		return GRUND_LINIE_AUFGELOEST
	if not _stufen.takt_s(stufe).ok:
		return GRUND_TAKT_UNGUELTIG
	if linie.takt_stufe == stufe:
		return GRUND_TAKT_UNVERAENDERT
	return &""
