## Seam der Karte für Messungen am Gerät (ADR-0007 §5, ADR-0008 §6): erzwungenes Zeichnen für Schiffe AC-62.
##
## Wirkt nur im Messbau. Der Host setzt [member messbau] beim Aufbau aus dem Feature-Tag `messbau` (nicht `testbau`); die Karte
## ruft `OS.has_feature` nie selbst. Im Spieler-Preset kehrt [method zeichnen_erzwingen] sofort ohne Wirkung zurück. Die
## Karte liest den Zustand über [method erzwungen]; die Wirkung (`queue_redraw`, `zeichnen_angekuendigt`) gehört Story 009.
class_name KarteSeams
extends RefCounted

## Vom Host beim Aufbau gesetzt; `true` nur im Messbau.
var messbau: bool = false

var _erzwungen: bool = false

## Test-Seam (Schiffe AC-50, „per Fixture erzwungene Dichte-Stufen“; Story 018): 1 bis 3 setzt die Dichte-Stufe aller Häfen
## für die stehenden Rümpfe, 0 (Standard) nimmt die Stufe der Platzwahl. Nur Tests und Belege setzen ihn; der Host nie.
var stufe_erzwungen: int = 0


## Schaltet das erzwungene Zeichnen an oder aus. Ohne [member messbau] ohne Wirkung.
func zeichnen_erzwingen(an: bool) -> void:
	if not messbau:
		return
	_erzwungen = an


## `true`, solange das Zeichnen erzwungen wird (nur im Messbau möglich).
func erzwungen() -> bool:
	return _erzwungen
