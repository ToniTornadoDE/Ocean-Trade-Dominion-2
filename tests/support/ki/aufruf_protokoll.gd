## Aufrufprotokoll der KI-Tests (Story ki/002, TR-ki-004): zeichnet `kommando_pruefen` und `kauf_vorpruefen` je Zug auf.
## Ein Zug beginnt mit [method zug_beginnen]; die Zählung je Zug prüft etwa "höchstens viermal `kauf_vorpruefen`".
## Kein geteilter Zustand: jeder Test baut sein eigenes Protokoll.
extends RefCounted

const KOMMANDO_PRUEFEN: StringName = &"kommando_pruefen"
const KAUF_VORPRUEFEN: StringName = &"kauf_vorpruefen"

## Ein Aufruf mit Zug (Zeit des Zugbeginns), Name und Argumenten.
class Aufruf:
	extends RefCounted
	var zug: int = -1
	var name: StringName = &""
	var argumente: Array = []

## Alle Aufrufe in Reihenfolge.
var aufrufe: Array[Aufruf] = []
## Zeit des laufenden Zugs; -1 vor dem ersten Zug.
var aktueller_zug: int = -1


## Beginnt den Zug zur Sekunde [param zeit].
func zug_beginnen(zeit: int) -> void:
	aktueller_zug = zeit


## Hängt einen Aufruf an den laufenden Zug an.
func eintragen(name: StringName, argumente: Array = []) -> void:
	var a: Aufruf = Aufruf.new()
	a.zug = aktueller_zug
	a.name = name
	a.argumente = argumente.duplicate(true)
	aufrufe.append(a)


## Zahl der Aufrufe mit [param name]; mit [param zug] >= 0 nur die dieses Zugs.
func anzahl(name: StringName, zug: int = -1) -> int:
	var n: int = 0
	for a: Aufruf in aufrufe:
		if a.name == name and (zug < 0 or a.zug == zug):
			n += 1
	return n


## Argumente des [param index]-ten Aufrufs mit [param name]; leer, wenn es ihn nicht gibt.
func argumente_von(name: StringName, index: int = 0) -> Array:
	var n: int = 0
	for a: Aufruf in aufrufe:
		if a.name == name:
			if n == index:
				return a.argumente
			n += 1
	return []


## Die Zeiten aller Züge mit mindestens einem Aufruf, aufsteigend und ohne Doppelte.
func zuege() -> Array[int]:
	var liste: Array[int] = []
	for a: Aufruf in aufrufe:
		if not liste.has(a.zug):
			liste.append(a.zug)
	liste.sort()
	return liste
