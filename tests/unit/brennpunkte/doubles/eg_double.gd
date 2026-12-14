## `EG-Double` (Engpass und Grundsätze) für Brennpunkte: Engpassliste mit Gründen und `schwere_pm`,
## wartende Schiffe je Linie und die geltenden Grundsätze je Linie. Reine Werte.
class_name BmEgDouble
extends RefCounted

var _engpaesse: Array[Dictionary] = []
var _wartende: Dictionary[int, int] = {}
var _kai_wartende: Dictionary[Vector2i, int] = {}
var _grundsaetze: Dictionary[int, StringName] = {}


## Fügt einen Engpass an [param hafen] hinzu (Reihenfolge des Einstellens bleibt).
func engpass_setzen(hafen: int, grund: StringName, schwere_pm: int, besitzer: int) -> void:
	_engpaesse.append({&"hafen": hafen, &"grund": grund, &"schwere_pm": schwere_pm, &"besitzer": besitzer})


## Kopie der Engpassliste.
func engpaesse() -> Array[Dictionary]:
	var kopie: Array[Dictionary] = []
	for e: Dictionary in _engpaesse:
		kopie.append(e.duplicate())
	return kopie


func wartende_setzen(linie: int, n: int) -> void:
	_wartende[linie] = n


## Zahl der wartenden Schiffe der Linie; 0 ohne Eintrag.
func wartende(linie: int) -> int:
	return _wartende.get(linie, 0)


func grundsatz_setzen(linie: int, grundsatz_wert: StringName) -> void:
	_grundsaetze[linie] = grundsatz_wert


## Geltender Grundsatz der Linie; leer ohne Eintrag.
func grundsatz(linie: int) -> StringName:
	return _grundsaetze.get(linie, &"")


## Stellt die Zahl der Schiffe der Linie in der Kai-Warteschlange des Hafens ein.
func kai_wartende_setzen(linie: int, hafen: int, n: int) -> void:
	_kai_wartende[Vector2i(linie, hafen)] = n


## Zahl der Schiffe der Linie in der Kai-Warteschlange des Hafens; 0 ohne Eintrag.
func kai_wartende(linie: int, hafen: int) -> int:
	return _kai_wartende.get(Vector2i(linie, hafen), 0)
