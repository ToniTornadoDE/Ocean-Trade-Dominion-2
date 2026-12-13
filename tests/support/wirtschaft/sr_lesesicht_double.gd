## `SR-Lesesicht-Double`: ersetzt die Flotten-Lesesicht von Schiffe und Reisen (Story 007).
## Die Zahl n je Besitzer und Klasse ist einstellbar, auch gestuft ab einer Sekunde.
class_name SrLesesichtDouble
extends RefCounted

# Schlüssel "besitzer:klasse" -> Array[Vector2i] (ab Sekunde, n), aufsteigend nach Sekunde.
var _stufen: Dictionary = {}


## Stellt n für Besitzer und Klasse von jeder Sekunde an ein (ersetzt alle Stufen).
func flotte_setzen(besitzer: int, klasse: int, n: int) -> void:
	_stufen[_schluessel(besitzer, klasse)] = [Vector2i(-2147483648, n)]


## Stellt n ab [param sekunde] ein; davor gilt der bisherige Wert.
func flotte_ab(besitzer: int, klasse: int, sekunde: int, n: int) -> void:
	var schluessel: String = _schluessel(besitzer, klasse)
	if not _stufen.has(schluessel):
		_stufen[schluessel] = []
	var liste: Array = _stufen[schluessel]
	liste.append(Vector2i(sekunde, n))
	liste.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x)


## n der Sekunde; 0, wenn nichts eingestellt ist oder noch keine Stufe gilt.
func flotte(besitzer: int, klasse: int, sekunde: int) -> int:
	var liste: Array = _stufen.get(_schluessel(besitzer, klasse), [])
	var n: int = 0
	for stufe: Vector2i in liste:
		if stufe.x <= sekunde:
			n = stufe.y
	return n


func _schluessel(besitzer: int, klasse: int) -> String:
	return "%d:%d" % [besitzer, klasse]
