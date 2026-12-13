## Gemeinsame Linienprüfung der Ketten `takt_setzen` und `linie_aufloesen` (Liniennetz Story 009,
## ADR-0005 §4, GDD Tabellen `takt_setzen` und `linie_aufloesen`).
##
## Findet die Linie und vergleicht den Besitzer. Wirkungsfrei: liest nur den Zustand.
class_name LinienSuche
extends RefCounted

## Grund: die Linie wurde nie vergeben.
const GRUND_LINIE_UNBEKANNT: StringName = &"linie_unbekannt"
## Grund: die Linie gehört einem anderen Besitzer als dem Kommando.
const GRUND_NICHT_BESITZER: StringName = &"nicht_besitzer"
## Grund: die Linie ist aufgelöst.
const GRUND_LINIE_AUFGELOEST: StringName = &"linie_aufgeloest"


## Erster Verstoß in der Reihenfolge unbekannt, fremder Besitzer, aufgelöst; sonst `&""`.
## [param quelle] ist die Linie, [param besitzer] der Besitzer des Kommandos. Ändert
## [param zustand] nie.
static func pruefen(zustand: LiniennetzZustand, besitzer: int, quelle: int) -> StringName:
	if not zustand.hat(quelle):
		return GRUND_LINIE_UNBEKANNT
	var linie: Linie = zustand.linie(quelle)
	if linie.besitzer != besitzer:
		return GRUND_NICHT_BESITZER
	if linie.status != Linie.Status.AKTIV:
		return GRUND_LINIE_AUFGELOEST
	return &""
