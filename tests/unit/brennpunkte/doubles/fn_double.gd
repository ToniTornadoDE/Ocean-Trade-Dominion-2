## `FN-Double` (Fracht und Nachfrage) für Brennpunkte: wartend(h, z) und erste Linie je (Besitzer, h, z).
## Reine Werte, ohne Eintrag 0.
class_name BmFnDouble
extends RefCounted

var _wartend: Dictionary[String, int] = {}
var _erste: Dictionary[String, int] = {}


func wartend_setzen(hafen: int, ziel: int, teu: int) -> void:
	_wartend["%d:%d" % [hafen, ziel]] = teu


## Wartende TEU an [param hafen] mit Ziel [param ziel].
func wartend(hafen: int, ziel: int) -> int:
	return _wartend.get("%d:%d" % [hafen, ziel], 0)


func erste_linie_setzen(besitzer: int, hafen: int, ziel: int, linie: int) -> void:
	_erste["%d:%d:%d" % [besitzer, hafen, ziel]] = linie


## Quelle der ersten Linie des Wegplans; 0 bei „kein Weg“.
func erste_linie(besitzer: int, hafen: int, ziel: int) -> int:
	return _erste.get("%d:%d:%d" % [besitzer, hafen, ziel], 0)
