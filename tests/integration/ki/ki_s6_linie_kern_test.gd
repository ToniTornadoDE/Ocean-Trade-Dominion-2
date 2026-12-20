## S6 im echten Kern (KI Story 008, AC-11): `KI-Welt` nach AC-8, Seam bei +3700, Zug +7200. Die 500 TEU von Besitzer 1 und
## die 500 TEU nach Ziel 6 zählen nicht. Integrationstest, weil er Regeldaten-Dateien liest und den echten Kern baut.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
const SPIELER: int = 1
const ERSTE_QUELLE: int = 20_971_522


func _lauf(x: int) -> Array:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.seams = [
		{"offset": 3700, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": 30_000_000},
		{"offset": 3700, "art": Szenarien.SEAM_LADUNG, "herkunft": 7, "ziel": 5, "menge": 70, "hafen": 7},
		{"offset": 3700, "art": Szenarien.SEAM_LADUNG, "herkunft": 5, "ziel": 7, "menge": x, "hafen": 5},
		{"offset": 3700, "art": Szenarien.SEAM_LADUNG, "herkunft": 7, "ziel": 6, "menge": 500, "hafen": 7},
		{"offset": 3700, "art": Szenarien.SEAM_LADUNG, "herkunft": 7, "ziel": 5, "menge": 500, "hafen": 7,
				"besitzer": SPIELER},
	] as Array[Dictionary]
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, 3700)
	assert_array(l.seam_ok).is_equal([true, true, true, true, true])
	return [s, l, ki]


func _kommandos_bei(l: Szenarien.Lauf, offset: int) -> Array[Kommando]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var treffer: Array[Kommando] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI and k.zeitstempel - l.s0 == offset:
			treffer.append(k)
	return treffer


# AC-11 x = 50: `offen(7)` 120, `linie_kaufen([5, 7], 0)` mit `quelle` 20 971 522, `kasse` danach 28 000 000.
func test_ac11_x50_linie_kaufen_5_7() -> void:
	var t: Array = _lauf(50)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var ki: KiReederei = t[2]
	var lage: KiLage = ki.lage_bauen(KI)
	assert_int(lage.welt_wartend(7, 5)).is_equal(70)
	assert_int(lage.welt_wartend(5, 7)).is_equal(50)
	assert_int(lage.welt_wartend(7, 6)).is_equal(500)
	Szenarien.laufen(l, s, 7200)
	var ks: Array[Kommando] = _kommandos_bei(l, 7200)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("linie_kaufen")
	assert_array(ks[0].nutzdaten[KiPruefleiter.NUTZ_HAEFEN] as Array).is_equal([5, 7])
	assert_array(ks[0].nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])).is_equal([ERSTE_QUELLE])
	assert_int((l.a.system(&"wirtschaft") as Wirtschaft).konto(KI).kasse).is_equal(28_000_000)
	assert_int(ki.fehlerzaehler()).is_equal(0)


# AC-11 x = 49: `offen(7)` 119, S6 greift nicht (zählte die Ladung von Besitzer 1, wären es 619), S7 erschließt Region 5.
func test_ac11_x49_region_erschliessen() -> void:
	var t: Array = _lauf(49)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	Szenarien.laufen(l, s, 7200)
	var ks: Array[Kommando] = _kommandos_bei(l, 7200)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("region_erschliessen")
	assert_int(ks[0].nutzdaten[KiPruefleiter.NUTZ_REGION] as int).is_equal(5)
	assert_array((l.a.system(&"investitionen") as Investitionen).regionen(KI)).is_equal([3, 4, 5])


# Die Ladung von Besitzer 1 liegt im Kern, erscheint aber nicht in der Welt-Ladung des Lagebilds.
func test_ladung_von_besitzer_1_zaehlt_nicht_im_lagebild() -> void:
	var t: Array = _lauf(49)
	var ki: KiReederei = t[2]
	assert_int(ki.lage_bauen(KI).welt_wartend(7, 5)).is_equal(70)
