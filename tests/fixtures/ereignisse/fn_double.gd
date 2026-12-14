## `FN-Double` (Ereignisse Story 003, GDD "Testvoraussetzungen"): ersetzt Fracht und Nachfrage in den Logic-ACs von
## Ereignisse. Konkrete Unterklasse von [FrachtApi]. Protokolliert jeden Aufruf von `nachfrage_faktor(hafen, faktor_pm,
## dauer_s)` mit der Sekunde und der Phase, die der Test vorher setzt, und nimmt jeden Aufruf an, außer der Test schaltet
## die Ablehnung ein. Deterministisch: kein Zufall, keine Zeit.
class_name EvFnDouble
extends FrachtApi

## Ein protokollierter Aufruf von `nachfrage_faktor`.
class Aufruf extends RefCounted:
	var hafen: int = 0
	var faktor_pm: int = 0
	var dauer_s: int = 0
	var sekunde: int = 0
	var phase: int = 0

	static func neu(h: int, f: int, d: int, s: int, p: int) -> Aufruf:
		var a: Aufruf = Aufruf.new()
		a.hafen = h
		a.faktor_pm = f
		a.dauer_s = d
		a.sekunde = s
		a.phase = p
		return a

## Alle Aufrufe in Reihenfolge.
var aufrufe: Array[Aufruf] = []
## Sekunde, die der nächste Aufruf im Protokoll trägt; der Test setzt sie.
var sekunde: int = 0
## Phase, die der nächste Aufruf im Protokoll trägt; der Test setzt sie.
var phase: int = 0
## Ist sie gesetzt, lehnt `nachfrage_faktor` jeden Aufruf ab (Rückgabe `false`). Standard: nimmt an.
var ablehnen: bool = false


## Setzt Sekunde und Phase für die folgenden Aufrufe.
func zeitpunkt_setzen(sekunde_: int, phase_: int) -> void:
	sekunde = sekunde_
	phase = phase_


func nachfrage_faktor(hafen: int, faktor_pm: int, dauer_s: int) -> bool:
	aufrufe.append(Aufruf.neu(hafen, faktor_pm, dauer_s, sekunde, phase))
	return not ablehnen


func ladung_holen(_hafen: int, _linie: int, _richtung: Linie.Richtung, _frei: int) -> Array[Posten]:
	var leer: Array[Posten] = []
	return leer


func ladung_abgeben(_hafen: int, _posten: Array[Posten]) -> void:
	return


func ladung_zurueck(_hafen: int, _posten: Array[Posten]) -> void:
	return


func linie_bedient(_linie: int, _bedient: bool) -> void:
	return


func linie_angelegt(_linie: int) -> void:
	return


func linie_aufgeloest(_linie: int) -> void:
	return
