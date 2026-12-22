## Karte Story 005: Die Eingabe der Platzwahl, wie die echte [Karte] sie baut (Review vor dem Push 2026-12-22, Befunde b
## und c). Land-Umrisse aus den Weltdaten tragen den Namensvorzug nach `namen_seite` (AC-4), eine fremde Route am Korridor
## hebt die Dichte-Stufe auf 2 (AC-5). Die Unit-Tests der Platzwahl füllen die Eingabe selbst; hier zählt der
## Produktionsweg.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
## Hafen 1 (Referenz-dp), Hafen 2 rechts davon (eigene Linie 1–2), Häfen 3 und 4 ober- und unterhalb des Korridors.
const LAGE_1: Vector2 = Vector2(150, 400)


func _lagen() -> Dictionary:
	return {1: LAGE_1, 2: LAGE_1 + Vector2(180, 0), 3: LAGE_1 + Vector2(70, -160), 4: LAGE_1 + Vector2(70, 160)}


# Landfläche über Hafen 1 (Referenz-dp): Im Bild liegen nur die Mittelpunkte der Sektoren 8 und 9 im Abstand `vorzug_r`
# darin.
func _kuesten() -> Array:
	var ecken: Array[Vector2] = [LAGE_1 + Vector2(-12, -60), LAGE_1 + Vector2(12, -60), LAGE_1 + Vector2(12, -12),
			LAGE_1 + Vector2(-12, -12)]
	var stuecke: Array = []
	for i: int in ecken.size():
		var a: Vector2 = ecken[i]
		var b: Vector2 = ecken[(i + 1) % ecken.size()]
		stuecke.append([a, (a + b) * 0.5, b])
	return [{Darstellung.UMRISS_STUECKE: stuecke}]


func _karte(netz: KarteFakes.FakeLinien, mit_land: bool) -> Karte:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new()}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	var lagen: Dictionary = _lagen()
	karte.weltdaten_setzen(KarteWeltdaten.neu(PackedInt64Array(lagen.keys()),
			func(h: int) -> Variant: return lagen.get(h),
			func(_a: int, _b: int) -> Array: return [],
			func(h: int) -> StringName: return PlatzwahlHafen.SEITE_LAND if h == 1 else PlatzwahlHafen.SEITE_SEE,
			func(h: int) -> String: return "H%d" % h, SPIELER, _kuesten if mit_land else Callable()))
	karte.platzwahl_bild_us_setzen(1000000)
	return karte


func _bis_fertig(karte: Karte) -> void:
	karte._process(0.0)
	var n: int = 0
	while karte.platzwahl_laeuft() and n < 50:
		karte._process(0.0)
		n += 1


func _eingabe(karte: Karte, h: int) -> PlatzwahlHafen.Eingabe:
	for e: PlatzwahlHafen.Eingabe in karte.platzwahl_eingaben():
		if e.kennung == h:
			return e
	return null


# AC-4 im Produktionsweg: Die Karte reicht die Land-Umrisse in Bild-dp an die Platzwahl; der Name von Hafen 1
# (`namen_seite` = `land`) steht auf dem Direktplatz über dem Hafen, an den Landsektoren 8 und 9. Ohne Küsten-Quelle gibt
# es keinen Vorzug; dann steht er links, denn rechts liegt die Route.
func test_ac4_land_aus_den_weltdaten_traegt_den_namensvorzug() -> void:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 2])
	var karte: Karte = _karte(netz, true)
	_bis_fertig(karte)
	var e: PlatzwahlHafen.Eingabe = _eingabe(karte, 1)
	assert_int(e.land.size()).is_equal(1)
	if e.land.size() == 1:
		for s: int in PlatzwahlHafen.SEKTOREN:
			assert_bool(Geometry2D.is_point_in_polygon(e.ort + PlatzwahlHafen.mitte(s) * KarteFakes.werte().vorzug_r,
					e.land[0])).is_equal(s in [8, 9])
	var name: Vector2 = karte.platzwahl().ergebnisse[1].name_versatz
	assert_float(name.x).is_equal_approx(0.0, 0.01)
	assert_float(name.y).is_less(0.0)
	var ohne: Karte = _karte(netz, false)
	_bis_fertig(ohne)
	assert_int(_eingabe(ohne, 1).land.size()).is_equal(0)
	assert_float(ohne.platzwahl().ergebnisse[1].name_versatz.x).is_less(-0.01)


# AC-5 im Produktionsweg: Die fremde Linie 3–4 quert den Korridor der Abfahrtsreihe von Hafen 1 (eigene Linie 1–2, Hin
# ab Hafen 1) und hebt die Stufe auf 2; ohne sie bleibt Stufe 1.
func test_ac5_fremde_route_am_korridor_gibt_stufe_2() -> void:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, SPIELER, [1, 2])
	var karte: Karte = _karte(netz, false)
	_bis_fertig(karte)
	assert_int(karte.platzwahl().ergebnisse[1].stufe).is_equal(1)
	netz.linie_dazu(20, KI, [3, 4])
	var mit: Karte = _karte(netz, false)
	_bis_fertig(mit)
	assert_int(_eingabe(mit, 1).fremde_strecken.size()).is_greater(0)
	assert_int(mit.platzwahl().ergebnisse[1].stufe).is_equal(2)
