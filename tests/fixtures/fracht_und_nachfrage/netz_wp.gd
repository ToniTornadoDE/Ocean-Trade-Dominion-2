## Fixture `WP`: Netz für Wegpläne und Integration (Fracht Story 005, GDD "Testvoraussetzungen").
## Häfen 1 bis 6 mit den Distanzen `W1`. Die Linien stehen nur als Daten, in Anlegereihenfolge
## (L, Q, M, N), sodass `quelle(L) < quelle(Q) < quelle(M)` gilt, sobald sie in dieser Reihenfolge über
## Liniennetz angelegt werden. Kein geteilter Zustand: Rückgaben sind frische Kopien.
class_name NetzWp
extends RefCounted

## Eine Linie der Fixture: Name, Besitzer und Hafenfolge (Richtung `hin` läuft in Listenreihenfolge).
class LinienDef extends RefCounted:
	var name: StringName = &""
	var besitzer: int = 0
	var haefen: Array[int] = []

	static func neu(name_: StringName, besitzer_: int, haefen_: Array[int]) -> LinienDef:
		var d: LinienDef = LinienDef.new()
		d.name = name_
		d.besitzer = besitzer_
		d.haefen = haefen_.duplicate()
		return d


## Hafenkennungen der Fixture.
const HAEFEN: Array[int] = [1, 2, 3, 4, 5, 6]
## Regionskennung je Hafen (wie [FnWelt12]).
const REGIONEN: Array[int] = [1, 1, 2, 2, 3, 3]
## Distanzen `W1` als Vector3i(hafen_a, hafen_b, sm) mit hafen_a < hafen_b.
const DISTANZEN: Array[Vector3i] = [
	Vector3i(1, 2, 100), Vector3i(1, 3, 300), Vector3i(1, 4, 180), Vector3i(1, 5, 150),
	Vector3i(1, 6, 60), Vector3i(2, 3, 200), Vector3i(2, 4, 120), Vector3i(2, 5, 100),
	Vector3i(2, 6, 60), Vector3i(3, 4, 150), Vector3i(3, 5, 150), Vector3i(3, 6, 240),
	Vector3i(4, 5, 100), Vector3i(4, 6, 120), Vector3i(5, 6, 120),
]


## Linien in Anlegereihenfolge: L, Q, M von Besitzer 1, dann N von Besitzer 2.
static func linien() -> Array[LinienDef]:
	return [
		LinienDef.neu(&"L", 1, [1, 2, 3] as Array[int]),
		LinienDef.neu(&"Q", 1, [1, 3, 6, 5] as Array[int]),
		LinienDef.neu(&"M", 1, [3, 4, 5] as Array[int]),
		LinienDef.neu(&"N", 2, [5, 6] as Array[int]),
	]


## Die Linie mit dem Namen; `null`, wenn unbekannt.
static func linie(name: StringName) -> LinienDef:
	for d: LinienDef in linien():
		if d.name == name:
			return d
	return null


## Distanz in sm (reihenfolgeunabhängig); 0 für unbekannte Paare.
static func distanz(a: int, b: int) -> int:
	return distanz_aus(DISTANZEN, a, b)


## Abschnitt `welt` im Aufbau von Fixture `M` (Zahlen als Text) für diese Häfen und Distanzen.
static func welt_abschnitt() -> Dictionary:
	return welt_abschnitt_aus(HAEFEN, REGIONEN, DISTANZEN)


## Suche in einer Distanzliste (geteilt mit [NetzWg]).
static func distanz_aus(liste: Array[Vector3i], a: int, b: int) -> int:
	for d: Vector3i in liste:
		if d.x == mini(a, b) and d.y == maxi(a, b):
			return d.z
	return 0


## Baut einen Abschnitt `welt` aus Häfen, Regionskennungen und Distanzen (geteilt mit [NetzWg]).
static func welt_abschnitt_aus(haefen: Array[int], regionen: Array[int], distanzen: Array[Vector3i]) -> Dictionary:
	var m: Dictionary = WeltMini.daten()
	var regionsliste: Array = []
	var gesehen: Array[int] = []
	for r: int in regionen:
		if not gesehen.has(r):
			gesehen.append(r)
			regionsliste.append({"id": str(r), "name_key": "region.fn_%d" % r})
	var hafenliste: Array = []
	for i: int in haefen.size():
		hafenliste.append({"id": str(haefen[i]), "name_key": "hafen.fn_%d" % haefen[i],
			"region_id": str(regionen[i]), "start_kais": "1"})
	var distanzliste: Array = []
	for d: Vector3i in distanzen:
		distanzliste.append({"hafen_a": str(d.x), "hafen_b": str(d.y), "distanz": str(d.z)})
	m["regionen"] = regionsliste
	m["haefen"] = hafenliste
	m["distanzen"] = distanzliste
	return AbdruckHelfer.mit_abdruck(m)
