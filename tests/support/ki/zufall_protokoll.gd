## Zufallsprotokoll der KI-Tests (Story ki/002, TR-ki-005): zeichnet jeden `zufall_wert` mit Quelle und Ereignisart auf.
## Es gibt noch keine Einhängestelle für Fachsysteme; [method zufall_wert] ruft die reine Funktion [method Zufall.zufall_wert]
## und zeichnet auf. Die Einhängestelle in der Zuglogik ist Sache der Stories ab 004.
extends RefCounted

## Ein Aufruf.
class Aufruf:
	extends RefCounted
	var quelle: int = 0
	var ereignisart: int = 0
	var index: int = 0
	var wert: int = 0

var aufrufe: Array[Aufruf] = []


## Zeichnet einen Aufruf auf, den ein anderer Zugang schon gerechnet hat.
func eintragen(quelle: int, ereignisart: int, index: int, wert: int) -> void:
	var a: Aufruf = Aufruf.new()
	a.quelle = quelle
	a.ereignisart = ereignisart
	a.index = index
	a.wert = wert
	aufrufe.append(a)


## Rechnet [method Zufall.zufall_wert] und zeichnet den Aufruf auf.
func zufall_wert(welt_seed: int, quelle: int, ereignisart: int, index: int) -> int:
	var wert: int = Zufall.zufall_wert(welt_seed, quelle, ereignisart, index)
	eintragen(quelle, ereignisart, index, wert)
	return wert


## Zahl der Aufrufe mit [param quelle] und [param ereignisart]; -1 für beide Felder heißt "beliebig".
func anzahl(quelle: int = -1, ereignisart: int = -1) -> int:
	var n: int = 0
	for a: Aufruf in aufrufe:
		if (quelle < 0 or a.quelle == quelle) and (ereignisart < 0 or a.ereignisart == ereignisart):
			n += 1
	return n
