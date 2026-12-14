## `SR-Double` (Schiffe und Reisen) für Brennpunkte: `schiffe_zugeteilt` je Linie, Schiffe mit `zustand`,
## `linie`, `ladung_teu` und `ausscheidend`, und die freie Flotte je Besitzer und Klasse. Reine Werte.
class_name BmSrDouble
extends RefCounted

var _zugeteilt: Dictionary[int, int] = {}
var _frei: Dictionary[String, int] = {}
var _schiffe: Array[Dictionary] = []


func zugeteilt_setzen(linie: int, n: int) -> void:
	_zugeteilt[linie] = n


## Zahl der der Linie zugeteilten Schiffe; 0 ohne Eintrag.
func schiffe_zugeteilt(linie: int) -> int:
	return _zugeteilt.get(linie, 0)


func frei_setzen(besitzer: int, klasse: int, n: int) -> void:
	_frei["%d:%d" % [besitzer, klasse]] = n


## Freie (unzugeteilte) Schiffe des Besitzers in der Klasse; 0 ohne Eintrag.
func frei(besitzer: int, klasse: int) -> int:
	return _frei.get("%d:%d" % [besitzer, klasse], 0)


## Fügt ein Schiff hinzu; [param zustand] ist ein [enum SchiffZustand.Wert].
func schiff_setzen(kennung: int, zustand: int, linie: int, ladung_teu: int, ausscheidend: bool) -> void:
	_schiffe.append({&"kennung": kennung, &"zustand": zustand, &"linie": linie,
		&"ladung_teu": ladung_teu, &"ausscheidend": ausscheidend})


## Kopie der Schiffsliste in der Reihenfolge des Einstellens.
func schiffe() -> Array[Dictionary]:
	var kopie: Array[Dictionary] = []
	for s: Dictionary in _schiffe:
		kopie.append(s.duplicate())
	return kopie
