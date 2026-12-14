## Test-Double der [BrennpunktKatalogSichten] (Brennpunkte Story 009): Werte je Linie und Hafen, vom Test gesetzt.
class_name KatalogSichtenDouble
extends BrennpunktKatalogSichten

var stufen: Array[int] = [86400, 43200, 28800, 21600]
var stufe_von: Dictionary[int, int] = {}
var zugeteilt_von: Dictionary[int, int] = {}
var bedarf_von: Dictionary[int, int] = {}
## Eigene Linien je Hafen.
var linien_von_hafen: Dictionary[int, Array] = {}
## Schlüssel `hafen * 1000 + linie`.
var hl: Dictionary[int, int] = {}
var kai: Dictionary[int, int] = {}
## Schlüssel `hafen * 1000 + grund-Index` (Kai 0, Umstieg 1).
var schweren: Dictionary[int, int] = {}
var grundsaetze: Dictionary[StringName, StringName] = {
	&"bei_stau": &"voll_laden", &"beim_laden": &"aelteste", &"am_kai": &"fifo"}


## Setzt Stufe, zugeteilte Schiffe und Bedarf einer Linie.
func linie_setzen(linie: int, stufe: int, zugeteilt: int, bedarf: int) -> void:
	stufe_von[linie] = stufe
	zugeteilt_von[linie] = zugeteilt
	bedarf_von[linie] = bedarf


## Legt fest, welche Linien am Hafen anlaufen.
func am_hafen(hafen: int, linien: Array[int]) -> void:
	linien_von_hafen[hafen] = linien


func takt_stufen_s() -> Array[int]:
	return stufen


func stufe(linie: int) -> int:
	return stufe_von.get(linie, 0)


func schiffe_zugeteilt(linie: int) -> int:
	return zugeteilt_von.get(linie, 0)


func schiffe_bedarf(linie: int) -> int:
	return bedarf_von.get(linie, 0)


func linien_am_hafen(hafen: int) -> Array[int]:
	var r: Array[int] = []
	r.assign(linien_von_hafen.get(hafen, []))
	return r


func wartend_hl(hafen: int, linie: int) -> int:
	return hl.get(hafen * 1000 + linie, 0)


func kai_wartende(linie: int, hafen: int) -> int:
	return kai.get(hafen * 1000 + linie, 0)


func grund_schwere(hafen: int, grund: StringName) -> int:
	return schweren.get(hafen * 1000 + (0 if grund == &"kai" else 1), 0)


func grundsatz(fach: StringName) -> StringName:
	return grundsaetze.get(fach, &"")
