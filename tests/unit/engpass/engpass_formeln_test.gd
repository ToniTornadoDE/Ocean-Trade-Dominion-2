## Prüft die Formeln von Engpass (Engpass Story 002; GDD AC-2, AC-4 Teil Rechnung, AC-8).
extends GdUnitTestSuite

const GRUND_S: int = 1200
const JE_TEU_S: int = 6


func _r() -> EngpassRegeldaten:
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(21600, 600, 60, GRUND_S, JE_TEU_S, 300, 120)
	return p.regeldaten


func _schwere(alter: int, nicht_leer: bool, w: int, f: Fehlerzaehler) -> int:
	return EngpassFormeln.schwere_pm(alter, nicht_leer, w, _r(), f)


# AC-2: Zeilen der Tabelle.
func test_ac2_schwere_tabelle() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(_schwere(32400, true, 0, f)).is_equal(1500)
	assert_int(_schwere(21600, true, 0, f)).is_equal(1000)
	assert_int(_schwere(21599, true, 0, f)).is_equal(0)
	assert_int(_schwere(21654, true, 0, f)).is_equal(1003)
	assert_int(_schwere(21653, true, 0, f)).is_equal(1002)
	assert_int(_schwere(0, false, 780, f)).is_equal(1300)
	assert_int(_schwere(0, false, 600, f)).is_equal(1000)
	assert_int(_schwere(0, false, 599, f)).is_equal(0)
	assert_int(_schwere(0, false, 602, f)).is_equal(1003)
	assert_int(_schwere(23760, true, 780, f)).is_equal(1300)
	assert_int(_schwere(8589934592, true, 0, f)).is_equal(397682157)
	assert_int(f.wert).is_equal(0)


# Leere Warteschlange: alter Stau zählt nicht.
func test_ac2_leere_warteschlange_ohne_kai_grund() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(_schwere(40000, false, 0, f)).is_equal(0)


# AC-4 (Teil Rechnung).
func test_ac4_liegezeit_kurz() -> void:
	var r: EngpassRegeldaten = _r()
	assert_int(EngpassFormeln.liegezeit_kurz_s(300, 300, GRUND_S, JE_TEU_S, r)).is_equal(3360)
	assert_int(EngpassFormeln.liegezeit_kurz_s(120, 120, GRUND_S, JE_TEU_S, r)).is_equal(2280)
	assert_int(EngpassFormeln.liegezeit_kurz_s(100, 40, GRUND_S, JE_TEU_S, r)).is_equal(2040)
	assert_int(EngpassFormeln.liegezeit_kurz_s(0, 0, GRUND_S, JE_TEU_S, r)).is_equal(1200)


# AC-8: kai_last_pm.
func test_ac8_kai_last_pm() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var erwartet: Array[int] = [1667, 833, 556, 417]
	for i: int in 4:
		assert_int(EngpassFormeln.kai_last_pm(48, 3000, i + 1, f)).is_equal(erwartet[i])
	assert_int(EngpassFormeln.kai_last_pm(18, 3000, 1, f)).is_equal(625)
	assert_int(EngpassFormeln.kai_last_pm(18, 3000, 2, f)).is_equal(313)
	assert_int(EngpassFormeln.kai_last_pm(48, 1920, 1, f)).is_equal(1067)
	assert_int(EngpassFormeln.kai_last_pm(45, 1920, 1, f)).is_equal(1000)
	assert_int(f.wert).is_equal(0)


# AC-8: kais_noetig, Fehlerzähler bleibt unverändert; genau 86400 s ergibt 1, eine Sekunde mehr 2.
func test_ac8_kais_noetig() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(EngpassFormeln.kais_noetig(48, 3000, f)).is_equal(2)
	assert_int(EngpassFormeln.kais_noetig(18, 3000, f)).is_equal(1)
	assert_int(EngpassFormeln.kais_noetig(48, 1920, f)).is_equal(2)
	assert_int(EngpassFormeln.kais_noetig(45, 1920, f)).is_equal(1)
	assert_int(EngpassFormeln.kais_noetig(0, 3000, f)).is_equal(0)
	assert_int(EngpassFormeln.kais_noetig(24, 3600, f)).is_equal(1)
	assert_int(EngpassFormeln.kais_noetig(24, 3601, f)).is_equal(2)
	assert_int(f.wert).is_equal(0)
