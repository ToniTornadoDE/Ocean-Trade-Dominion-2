## `KI-Double` der KI-Reederei (Story ki/002): gibt zu vorgegebenen Sekunden Kommandos als Besitzer 2, neben der echten KI.
## Anders als das Double von Investitionen belegt es nicht die Stelle `ki` der Systemordnung (die gehört der echten
## [KiReederei]); der Treiber ruft [method senden_faellige] in der Sekunde und sendet über den [KommandoPort]
## (Eingriffs-ID 0). Zwei gleiche Sekunden ergeben zwei Kommandos. Zeiten sind Offsets (+x) zum Beginn des Szenarios.
extends RefCounted

## Besitzer der Kommandos.
const BESITZER: int = 2

## Gesendete Ergebnisse in Reihenfolge.
var ergebnisse: Array[PruefErgebnis] = []
## Gesendete Kommandos in Reihenfolge.
var gesendet: Array[Kommando] = []

var _zeiten: Array[int] = []
var _vorlagen: Array[Kommando] = []
var _naechstes: int = 0


## Fügt ein Kommando [param art] zur Sekunde [param offset] hinzu; Offsets in aufsteigender Folge.
func kommando_planen(offset: int, art: StringName, nutzdaten: Dictionary) -> void:
	var k: Kommando = Kommando.new()
	k.besitzer = BESITZER
	k.art = art
	k.nutzdaten = nutzdaten.duplicate(true)
	_zeiten.append(offset)
	_vorlagen.append(k)


## Die geplanten Offsets in Reihenfolge.
func zeiten() -> Array[int]:
	return _zeiten.duplicate()


## Sendet alle noch offenen Kommandos mit Offset <= [param offset] über [param port]; [param spielzeit_s] ist der
## Zeitstempel. Gibt die Zahl der gesendeten Kommandos zurück.
func senden_faellige(offset: int, spielzeit_s: int, port: KommandoPort) -> int:
	var n: int = 0
	while _naechstes < _vorlagen.size() and _zeiten[_naechstes] <= offset:
		var v: Kommando = _vorlagen[_naechstes]
		var k: Kommando = Kommando.new()
		k.zeitstempel = spielzeit_s
		k.besitzer = BESITZER
		k.art = v.art
		k.nutzdaten = v.nutzdaten.duplicate(true)
		k.eingriff_id = 0
		gesendet.append(k)
		ergebnisse.append(port.kommando_senden(k))
		_naechstes += 1
		n += 1
	return n


## Offset des nächsten offenen Kommandos; -1, wenn keines mehr offen ist.
func naechster_offset() -> int:
	return _zeiten[_naechstes] if _naechstes < _zeiten.size() else -1
