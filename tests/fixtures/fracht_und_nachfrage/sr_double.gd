## `SR-Double`: Ersatz für Schiffe und Reisen in den Logic-ACs von Fracht und Nachfrage (Fracht
## Story 005, GDD "Testvoraussetzungen", "Doubles").
##
## Ruft die vier Fracht-Methoden `ladung_holen`, `ladung_abgeben`, `ladung_zurueck` und `linie_bedient`
## mit vorgegebenen Werten an der [FrachtApi]. Nach jedem Anlegen einer Linie ruft der Test
## [method nach_anlegen]; das Double meldet dann `linie_bedient(linie, ja)`, sofern der Test nichts
## anderes gesetzt hat ([member standard_bedient], [method bedient_setzen]).
class_name SrDouble
extends RefCounted

## Wert, den [method nach_anlegen] meldet, wenn für die Linie nichts gesetzt ist.
var standard_bedient: bool = true
## Alle Aufrufe von `linie_bedient` als Vector2i(linie, 1 für ja und 0 für nein), in Reihenfolge.
var bedient_protokoll: Array[Vector2i] = []
var _api: FrachtApi
# Linie -> Wert für das nächste Anlegen.
var _vorgabe: Dictionary[int, bool] = {}


## Baut das Double gegen die Schnittstelle von Fracht.
func _init(api: FrachtApi) -> void:
	_api = api


## Legt fest, was [method nach_anlegen] für `linie` meldet (z. B. `nein`, `AC-26`).
func bedient_setzen(linie: int, bedient: bool) -> void:
	_vorgabe[linie] = bedient


## Meldet nach dem Anlegen von `linie` `linie_bedient` mit der Vorgabe oder dem Standard.
func nach_anlegen(linie: int) -> void:
	bedient_melden(linie, _vorgabe.get(linie, standard_bedient))


## Ruft `linie_bedient(linie, bedient)` und protokolliert es.
func bedient_melden(linie: int, bedient: bool) -> void:
	bedient_protokoll.append(Vector2i(linie, 1 if bedient else 0))
	_api.linie_bedient(linie, bedient)


## Ruft `ladung_holen` und gibt die Posten zurück.
func holen(hafen: int, linie: int, richtung: Linie.Richtung, frei: int) -> Array[Posten]:
	return _api.ladung_holen(hafen, linie, richtung, frei)


## Ruft `ladung_abgeben`.
func abgeben(hafen: int, posten: Array[Posten]) -> void:
	_api.ladung_abgeben(hafen, posten)


## Ruft `ladung_zurueck`.
func zurueck(hafen: int, posten: Array[Posten]) -> void:
	_api.ladung_zurueck(hafen, posten)
