## Container aller Linien (Liniennetz Story 003, ADR-0005 §2).
##
## Hält `quelle -> Linie`. Lesen und Schreiben liefern immer die Reihenfolge aufsteigend nach
## `quelle`, unabhängig von der Einfügereihenfolge. `kopieren()` ist die tiefe Kopie für den Fork.
class_name LiniennetzZustand
extends RefCounted

var _linien: Dictionary[int, Linie] = {}


## Nimmt `linie` auf; eine Linie gleicher `quelle` wird ersetzt.
func setzen(linie: Linie) -> void:
	_linien[linie.quelle] = linie


## Die Linie zu `quelle`, sonst `null`.
func linie(quelle: int) -> Linie:
	return _linien.get(quelle) as Linie


## Ob eine Linie zu `quelle` besteht.
func hat(quelle: int) -> bool:
	return _linien.has(quelle)


## Zahl der Linien.
func anzahl() -> int:
	return _linien.size()


## Alle `quelle`-Werte, aufsteigend.
func quellen() -> Array[int]:
	var ergebnis: Array[int] = _linien.keys()
	ergebnis.sort()
	return ergebnis


## Alle Linien, aufsteigend nach `quelle`.
func linien() -> Array[Linie]:
	var ergebnis: Array[Linie] = []
	for q: int in quellen():
		ergebnis.append(_linien[q])
	return ergebnis


## Tiefe, unabhängige Kopie aller Linien.
func kopieren() -> LiniennetzZustand:
	var kopie: LiniennetzZustand = LiniennetzZustand.new()
	for l: Linie in linien():
		kopie.setzen(l.kopieren())
	return kopie
