## `ZW-Stub`: Ersatz für `zufall_wert` in den Logic-ACs von Fracht und Nachfrage (Fracht Story 005,
## GDD "Testvoraussetzungen").
##
## Reine Funktion von (`quelle`, `ereignisart`, `index`): Zuerst gilt die Tabelle des Tests, sonst der
## Rückfallwert `w = (index * 2654435761 + quelle * 40503 + art_nr * 97) mod 2^32`. Er hängt nie von
## der Aufrufreihenfolge ab. Jeder Aufruf wird als Vector3i(`quelle`, `ereignisart`, `index`) protokolliert.
## Der Rückfallwert ist von `welt_seed` unabhängig; echte Seeds kommen nicht vor.
class_name ZwStub
extends RefCounted

## Multiplikator des Index im Rückfallwert.
const FAKTOR_INDEX: int = 2654435761
## Multiplikator der Quelle.
const FAKTOR_QUELLE: int = 40503
## Multiplikator der Ereignisart.
const FAKTOR_ART: int = 97
## Maske für 32 Bit.
const MASKE: int = 0xFFFFFFFF

## Protokoll aller Aufrufe in Aufrufreihenfolge.
var protokoll: Array[Vector3i] = []
# Vector3i(quelle, ereignisart, index) -> Wert.
var _tabelle: Dictionary[Vector3i, int] = {}


## Setzt den Tabellenwert für (`quelle`, `ereignisart`, `index`); er geht dem Rückfallwert vor.
func setzen(quelle: int, ereignisart: int, index: int, wert: int) -> void:
	_tabelle[Vector3i(quelle, ereignisart, index)] = wert & MASKE


## Der Rückfallwert (ohne Tabelle, ohne Protokoll).
static func rueckfall(quelle: int, ereignisart: int, index: int) -> int:
	return (index * FAKTOR_INDEX + quelle * FAKTOR_QUELLE + ereignisart * FAKTOR_ART) & MASKE


## Wert für (`quelle`, `ereignisart`, `index`) und protokolliert den Aufruf.
func zufall_wert(quelle: int, ereignisart: int, index: int) -> int:
	var schluessel: Vector3i = Vector3i(quelle, ereignisart, index)
	protokoll.append(schluessel)
	return _tabelle.get(schluessel, rueckfall(quelle, ereignisart, index))


## Die protokollierten Indizes von (`quelle`, `ereignisart`) in Aufrufreihenfolge.
func indizes(quelle: int, ereignisart: int) -> Array[int]:
	var r: Array[int] = []
	for v: Vector3i in protokoll:
		if v.x == quelle and v.y == ereignisart:
			r.append(v.z)
	return r
