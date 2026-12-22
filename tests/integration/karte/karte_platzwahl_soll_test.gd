## Karte Story 023 (Laufzeit der Platzwahl): Die Beschleunigung ändert kein Ergebnis. Je Hafen von `KN_S1`, `KN_M` und der
## Weltkarte gleichen alle Felder den Sollwerten, die der Code vor der Beschleunigung geschrieben hat.
extends GdUnitTestSuite

const SOLL: GDScript = preload("res://tests/fixtures/karte/platzwahl_soll.gd")


func test_karte_platzwahl_gleicht_je_hafen_den_sollwerten() -> void:
	var soll: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SOLL.SOLL))
	var w: KarteWerte = KarteFakes.werte()
	var haefen: int = 0
	for fall: String in SOLL.FAELLE:
		for mass: Vector2 in SOLL.MASSE:
			var karte: Karte = auto_free(SOLL.karte(fall, mass, w))
			var p: Platzwahl = Platzwahl.lauf(karte.platzwahl_eingaben(), w)
			var ist: Array[String] = []
			for h: int in p.ergebnisse:
				ist.append(SOLL.zeile(p.ergebnisse[h]))
			assert_array(ist).is_equal(soll["%s %dx%d" % [fall, int(mass.x), int(mass.y)]])
			haefen += ist.size()
	assert_int(haefen).is_greater(110)
