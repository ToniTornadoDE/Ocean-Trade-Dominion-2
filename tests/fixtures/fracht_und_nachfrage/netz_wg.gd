## Fixture `WG`: Netz für Gleichstände im Wegplan (Fracht Story 005, GDD "Testvoraussetzungen").
## Häfen 1 bis 4, alle Distanzen 100 sm. Besitzer 1 legt A, B, C in dieser Reihenfolge an, alle bedient.
## Die Linien stehen nur als Daten (Typ [NetzWp.LinienDef]); `vertauscht` liefert B und C vertauscht
## (AC-71).
class_name NetzWg
extends RefCounted

## Hafenkennungen der Fixture.
const HAEFEN: Array[int] = [1, 2, 3, 4]
## Regionskennung je Hafen.
const REGIONEN: Array[int] = [1, 1, 2, 2]
## Einheitliche Distanz in sm.
const DISTANZ: int = 100


## Linien in Anlegereihenfolge A, B, C; mit `vertauscht` in der Reihenfolge A, C, B.
static func linien(vertauscht: bool = false) -> Array[NetzWp.LinienDef]:
	var a: NetzWp.LinienDef = NetzWp.LinienDef.neu(&"A", 1, [2, 1, 3] as Array[int])
	var b: NetzWp.LinienDef = NetzWp.LinienDef.neu(&"B", 1, [2, 4] as Array[int])
	var c: NetzWp.LinienDef = NetzWp.LinienDef.neu(&"C", 1, [3, 4] as Array[int])
	var r: Array[NetzWp.LinienDef] = []
	r.append(a)
	r.append(c if vertauscht else b)
	r.append(b if vertauscht else c)
	return r


## Distanz in sm; 0 für gleiche oder unbekannte Häfen.
static func distanz(a: int, b: int) -> int:
	return DISTANZ if a != b and HAEFEN.has(a) and HAEFEN.has(b) else 0


## Distanzliste mit hafen_a < hafen_b.
static func distanzen() -> Array[Vector3i]:
	var r: Array[Vector3i] = []
	for a: int in HAEFEN:
		for b: int in HAEFEN:
			if a < b:
				r.append(Vector3i(a, b, DISTANZ))
	return r


## Abschnitt `welt` im Aufbau von Fixture `M` (Zahlen als Text).
static func welt_abschnitt() -> Dictionary:
	return NetzWp.welt_abschnitt_aus(HAEFEN, REGIONEN, distanzen())
