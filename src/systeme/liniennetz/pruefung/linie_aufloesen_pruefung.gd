## Prüfkette von `linie_aufloesen` (Liniennetz Story 009, ADR-0005 §4, GDD Tabelle
## `linie_aufloesen`, TR-liniennetz-004).
##
## Wirkungsfrei: liest nur den Zustand, ändert nichts und meldet keinen Fehler. Die Gründe stehen
## in [constant GRUENDE] in der Reihenfolge der GDD-Tabelle; der erste Verstoß gewinnt. Wartende
## Schiffe sind keine Bedingung. Investitionen rufen diese Kette als Teilprüfung über
## [code]LiniennetzApi[/code].
class_name LinieAufloesenPruefung
extends RefCounted

## Grund: die Linie wurde nie vergeben.
const GRUND_LINIE_UNBEKANNT: StringName = LinienSuche.GRUND_LINIE_UNBEKANNT
## Grund: die Linie gehört einem anderen Besitzer als dem Kommando.
const GRUND_NICHT_BESITZER: StringName = LinienSuche.GRUND_NICHT_BESITZER
## Grund: die Linie ist schon aufgelöst.
const GRUND_LINIE_AUFGELOEST: StringName = LinienSuche.GRUND_LINIE_AUFGELOEST
## Alle Gründe in Prüfreihenfolge.
const GRUENDE: Array[StringName] = [
	GRUND_LINIE_UNBEKANNT, GRUND_NICHT_BESITZER, GRUND_LINIE_AUFGELOEST,
]


## Erster Verstoß in Tabellenreihenfolge, sonst `&""`. [param quelle] ist die Linie,
## [param besitzer] der Besitzer des Kommandos. Ändert [param zustand] nie.
func pruefen(zustand: LiniennetzZustand, besitzer: int, quelle: int) -> StringName:
	return LinienSuche.pruefen(zustand, besitzer, quelle)
