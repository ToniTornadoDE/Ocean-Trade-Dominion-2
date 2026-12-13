## Posten auf einem Schiff (Schiffe und Reisen Regel 17; TR-schiffe-002).
##
## Kennung, Menge in TEU und Ausstiegshafen. Das Schiff kennt das Endziel nicht.
## Die Kennung ist die Ladungskennung aus Fracht und Nachfrage.
class_name Posten
extends RefCounted

## Kennung der Ladung.
var kennung: int = 0
## Menge in TEU.
var menge_teu: int = 0
## Hafen, an dem der Posten ausgeladen wird.
var ausstieg_hafen: int = 0


## Baut einen Posten.
static func neu(p_kennung: int, p_menge_teu: int, p_ausstieg_hafen: int) -> Posten:
	var p: Posten = Posten.new()
	p.kennung = p_kennung
	p.menge_teu = p_menge_teu
	p.ausstieg_hafen = p_ausstieg_hafen
	return p
