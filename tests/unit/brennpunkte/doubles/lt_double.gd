## `LT-Double` (Liniennetz und Takt) für Brennpunkte: Lage, Fensterwerte, `takt_stufe`, `schiffe_bedarf`
## und Bezugsklasse je Linie. Reine Werte, einstellbar; Lesen liefert Kopien. Kein Zufall, keine Uhr.
class_name BmLtDouble
extends RefCounted

var _linien: Dictionary[int, Dictionary] = {}


## Legt die Linie [param quelle] mit allen Werten an.
func linie_anlegen(quelle: int, besitzer: int, haefen: Array[int], stufe: int, takt_s_wert: int,
		bedarf: int, lage_wert: StringName, bezugsklasse_wert: int) -> void:
	_linien[quelle] = {&"besitzer": besitzer, &"haefen": haefen.duplicate(), &"takt_stufe": stufe,
		&"takt_s": takt_s_wert, &"schiffe_bedarf": bedarf, &"lage": lage_wert,
		&"bezugsklasse": bezugsklasse_wert, &"fenster": [] as Array[int]}


## Überschreibt ein Feld einer Linie (`takt_stufe`, `takt_s`, `schiffe_bedarf`, `lage`, `bezugsklasse`, `fenster`).
func feld_setzen(quelle: int, feld: StringName, wert: Variant) -> void:
	(_linien[quelle] as Dictionary)[feld] = wert


## Quellen der Linien des Besitzers, aufsteigend.
func quellen_von(besitzer: int) -> Array[int]:
	var ergebnis: Array[int] = []
	for q: int in _linien:
		if (_linien[q] as Dictionary)[&"besitzer"] == besitzer:
			ergebnis.append(q)
	ergebnis.sort()
	return ergebnis


## Hafenfolge der Linie (Kopie); leer für eine unbekannte Linie.
func haefen(quelle: int) -> Array[int]:
	var kopie: Array[int] = []
	if _linien.has(quelle):
		kopie.assign((_linien[quelle] as Dictionary)[&"haefen"])
	return kopie


## Abstandswerte des Fensters (Kopie).
func fenster(quelle: int) -> Array[int]:
	var kopie: Array[int] = []
	if _linien.has(quelle):
		kopie.assign((_linien[quelle] as Dictionary)[&"fenster"])
	return kopie


func takt_stufe(quelle: int) -> int:
	return _ganz(quelle, &"takt_stufe")


func takt_s(quelle: int) -> int:
	return _ganz(quelle, &"takt_s")


func schiffe_bedarf(quelle: int) -> int:
	return _ganz(quelle, &"schiffe_bedarf")


func bezugsklasse(quelle: int) -> int:
	return _ganz(quelle, &"bezugsklasse")


func besitzer(quelle: int) -> int:
	return _ganz(quelle, &"besitzer")


## Lage der Linie; leer für eine unbekannte Linie.
func lage(quelle: int) -> StringName:
	if not _linien.has(quelle):
		return &""
	return (_linien[quelle] as Dictionary)[&"lage"]


func _ganz(quelle: int, feld: StringName) -> int:
	if not _linien.has(quelle):
		return 0
	return (_linien[quelle] as Dictionary)[feld]
