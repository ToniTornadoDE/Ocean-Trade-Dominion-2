## Fixture `FN-Welt12`: die 12 Häfen der Startwerte von Fracht und Nachfrage (Fracht Story 005, GDD
## "Testvoraussetzungen" und Tabelle "Startwerte"). Konstanten, kein Dateizugriff, kein geteilter
## Zustand: Rückgaben sind frische Kopien.
##
## Distanzen: Die vollständige Tabelle der 66 Paare liegt in keiner Datei des Projekts (nur die
## Fixture `M` mit 4 Häfen). Hier stehen deshalb nur die 11 Paare, die das GDD Weltdaten (Beispieltabelle
## `distanz`) nennt; [method distanz] liefert für jedes andere Paar 0.
class_name FnWelt12
extends RefCounted

## Anzahl der Häfen.
const ANZAHL: int = 12
## Namen in Tabellenreihenfolge; Hafenkennung = Index + 1.
const NAMEN: Array[String] = ["Hamburg", "Rotterdam", "New York", "Savannah", "Santos",
	"Buenos Aires", "Dakar", "Durban", "Singapur", "Schanghai", "Sydney", "Perth"]
## Regionskennung je Hafen (1 Europa, 2 Nordamerika, 3 Südamerika, 4 Afrika, 5 Asien, 6 Ozeanien).
const REGIONEN: Array[int] = [1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6]
## `aufkommen` (TEU je Tag) je Hafen.
const AUFKOMMEN: Array[int] = [480, 620, 460, 280, 320, 200, 140, 240, 640, 700, 260, 160]
## `basis` (Startanziehung) je Hafen.
const BASEN: Array[int] = [100, 120, 110, 70, 70, 50, 40, 60, 130, 140, 70, 40]
## Bekannte Distanzen in sm als Vector3i(hafen_a, hafen_b, distanz) mit hafen_a < hafen_b.
const DISTANZEN: Array[Vector3i] = [
	Vector3i(1, 2, 65), Vector3i(3, 4, 75), Vector3i(5, 6, 100), Vector3i(2, 3, 110),
	Vector3i(11, 12, 115), Vector3i(9, 10, 150), Vector3i(8, 9, 155), Vector3i(2, 7, 185),
	Vector3i(5, 7, 220), Vector3i(9, 12, 240), Vector3i(7, 8, 335),
]


## Hafenkennungen 1 bis 12.
static func haefen() -> Array[int]:
	var r: Array[int] = []
	for i: int in ANZAHL:
		r.append(i + 1)
	return r


## Name des Hafens; leer, wenn die Kennung unbekannt ist.
static func name_von(hafen: int) -> String:
	return NAMEN[hafen - 1] if hafen >= 1 and hafen <= ANZAHL else ""


## Regionskennung des Hafens; 0, wenn unbekannt.
static func region(hafen: int) -> int:
	return REGIONEN[hafen - 1] if hafen >= 1 and hafen <= ANZAHL else 0


## Start-`aufkommen` des Hafens; 0, wenn unbekannt.
static func aufkommen(hafen: int) -> int:
	return AUFKOMMEN[hafen - 1] if hafen >= 1 and hafen <= ANZAHL else 0


## `basis` des Hafens; 0, wenn unbekannt.
static func basis(hafen: int) -> int:
	return BASEN[hafen - 1] if hafen >= 1 and hafen <= ANZAHL else 0


## Distanz in sm zwischen zwei Häfen (reihenfolgeunabhängig); 0, wenn das Paar nicht in der Fixture steht.
static func distanz(a: int, b: int) -> int:
	var lo: int = mini(a, b)
	var hi: int = maxi(a, b)
	for d: Vector3i in DISTANZEN:
		if d.x == lo and d.y == hi:
			return d.z
	return 0
