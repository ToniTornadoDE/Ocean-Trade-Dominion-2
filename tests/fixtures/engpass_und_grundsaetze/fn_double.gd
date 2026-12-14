## `FN-Double` (Engpass Story 004, GDD "Testvoraussetzungen"): ersetzt Fracht und Nachfrage in den
## Logic-ACs von Engpass. Liefert die eingestellte wartende Ladung je (Besitzer, Hafen) als
## Lesesicht, Standard 0, und protokolliert jede Antwort auf `lade_regeln`.
##
## OFFEN (Story 004, Implementation Notes): Wie Engpass die Lesesicht der wartenden Ladung erreicht
## (ADR-0005 §7, `LesesichtRegister`), ist nicht entschieden und eine Klasse der echten Lesesicht
## gibt es noch nicht. Das Double ist darum eine eigene Klasse mit der Leseform
## [method wartend_b]; sie wird an die echte Klasse gehängt, sobald diese besteht.
##
## Deterministisch: kein Zufall, keine Zeit.
class_name EgFnDouble
extends RefCounted

## Eine protokollierte Antwort auf `lade_regeln`.
class Antwort extends RefCounted:
	var besitzer: int = 0
	var hafen: int = 0
	var regeln: LadeRegeln = null

	static func neu(besitzer_: int, hafen_: int, regeln_: LadeRegeln) -> Antwort:
		var a: Antwort = Antwort.new()
		a.besitzer = besitzer_
		a.hafen = hafen_
		a.regeln = regeln_
		return a

## Jede Antwort auf `lade_regeln` in Reihenfolge.
var antworten: Array[Antwort] = []

# Vector2i(besitzer, hafen) -> wartende Ladung in TEU.
var _wartend: Dictionary[Vector2i, int] = {}


## Stellt die wartende Ladung von [param besitzer] am Hafen [param hafen] auf [param teu] ein.
func wartend_setzen(besitzer: int, hafen: int, teu: int) -> void:
	_wartend[Vector2i(besitzer, hafen)] = teu


## Lesesicht: wartende Ladung von [param besitzer] am Hafen [param hafen] in TEU, Standard 0.
func wartend_b(besitzer: int, hafen: int) -> int:
	return _wartend.get(Vector2i(besitzer, hafen), 0)


## Fragt `lade_regeln` an [param api], protokolliert die Antwort und gibt sie weiter.
func lade_regeln_abfragen(api: EngpassApi, besitzer: int, hafen: int) -> LadeRegeln:
	var regeln: LadeRegeln = api.lade_regeln(besitzer, hafen)
	antworten.append(Antwort.neu(besitzer, hafen, regeln))
	return regeln
