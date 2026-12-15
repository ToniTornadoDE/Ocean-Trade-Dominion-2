## Diagnose engpass/030: Ladung 2 -> 4 von Besitzer 1 wird Welt-Ladung, 3 -> 1 bleibt eigen. Ursache ist kein Fehler:
## Der Plan rechnet lazy; sobald nur X und Y bedient sind, hat 2 -> 4 keinen Weg (Z fehlt), Regel 7 und 15 lassen
## die Ladung fallen, und AC-69 hält sie danach auch bei zurückkehrendem Weg als Welt-Ladung.
## Echt sind Engpass, Fracht und Schiffe (Aufbau wie engpass_keine_verklemmung_test.gd).
extends GdUnitTestSuite

const T: int = EngpassSchiffeAufbau.T
const BESITZER: int = EngpassSchiffeAufbau.BESITZER
const KLASSE_K: int = 1


func _aufbauen() -> EngpassSchiffeAufbau:
	var linien: Array[Array] = [[1, [1, 2] as Array[int]], [2, [2, 3] as Array[int]], [3, [3, 4] as Array[int]]]
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen("kurz_laden", false, true, linien)
	var z: FrachtZustand = a.fracht.zustand()
	z.ladung_anlegen(2, 4, 600, BESITZER, 2, T)
	z.ladung_anlegen(3, 1, 600, BESITZER, 3, T)
	return a


func _zuteilen(a: EngpassSchiffeAufbau, linie: int, hafen: int) -> void:
	a.schiffe.api().schiff_anlegen(1 * 8388608 + linie, BESITZER, hafen, KLASSE_K)
	a.schiffe.schiffszahl_teilwirkung(BESITZER, linie, 1)


func _besitzer_an(a: EngpassSchiffeAufbau, hafen: int) -> int:
	for l: Ladung in a.fracht.zustand().wartende():
		if l.hafen == hafen:
			return l.besitzer
	return -1


# Der Rückfall von 2 -> 4 kommt, sobald der Plan mit nur X und Y gerechnet wird; das passiert beim nächsten Lesen,
# im Aufbau schon beim Anlegen des Z-Schiffs. Z zuteilen holt die Ladung nicht zurück (AC-69).
func test_ladung_ohne_weg_bei_x_und_y_wird_welt_und_bleibt_es_nach_z() -> void:
	var a: EngpassSchiffeAufbau = _aufbauen()
	_zuteilen(a, 1, 1)
	_zuteilen(a, 2, 2)
	a.fracht.wegplan_lesen(BESITZER)
	assert_int(_besitzer_an(a, 3)).is_equal(BESITZER)
	assert_int(_besitzer_an(a, 2)).is_equal(0)
	_zuteilen(a, 3, 3)
	a.fracht.wegplan_lesen(BESITZER)
	assert_bool(a.fracht.wegplan_lesen(BESITZER).erste_linie(2, 4) != null).is_true()
	assert_int(_besitzer_an(a, 2)).is_equal(0)
	assert_int(_besitzer_an(a, 3)).is_equal(BESITZER)
