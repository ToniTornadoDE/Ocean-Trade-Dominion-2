## Prüft Katalog je Brennpunkt, Ziel-Linie und Katalog-Grenzen (Brennpunkte Story 009; GDD Regeln 9 und 10,
## AC-5, AC-15, AC-16; TR-brennpunkte-007, TR-brennpunkte-001). Der Katalog erzeugt Kandidaten und sendet nie.
extends GdUnitTestSuite

const A: int = 11
const B: int = 12
const C: int = 13
const D: int = 14


func _regeln(je_brennpunkt: int = 3) -> BrennpunkteRegeln:
	return BrennpunkteRegeln.new(3, je_brennpunkt, 1500, 250, 2)


func _kai_welt() -> KatalogSichtenDouble:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(B, 3, 2, 3)
	s.linie_setzen(C, 2, 2, 3)
	s.am_hafen(3, [B, C])
	s.kai[3 * 1000 + B] = 2
	s.kai[3 * 1000 + C] = 1
	s.schweren[3 * 1000 + 0] = 1500
	s.schweren[3 * 1000 + 1] = 1300
	return s


func _umstieg_welt() -> KatalogSichtenDouble:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(A, 3, 2, 3)
	s.linie_setzen(B, 2, 2, 3)
	s.linie_setzen(D, 2, 2, 3)
	s.am_hafen(2, [A, B, D])
	s.hl[2 * 1000 + A] = 100
	s.hl[2 * 1000 + B] = 300
	s.hl[2 * 1000 + D] = 300
	return s


func _engpass(hafen: int, gruende: Array[StringName]) -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.ENGPASS, hafen, 0, 1500, gruende)


func _eintraege(b: Brennpunkt, s: KatalogSichtenDouble, je: int = 3) -> Array[KatalogEintrag]:
	return BrennpunktKatalog.eintraege(b, s, _regeln(je))


## Kurzform eines Eintrags: Art/Nutzdaten.
func _kurz(e: KatalogEintrag) -> String:
	var k: Kommando = e.kommando
	if k.art == &"grundsatz_setzen":
		return "%s(%s,%s)" % [k.art, k.nutzdaten["fach"], k.nutzdaten["wahl"]]
	var wert: int = k.nutzdaten["soll"] if k.art == &"schiffszahl_setzen" else k.nutzdaten["stufe"]
	return "%s(%d,%d)" % [k.art, k.nutzdaten["linie"], wert]


func _letzter(liste: Array[KatalogEintrag]) -> String:
	return _kurz(liste[liste.size() - 1])


func _alle(liste: Array[KatalogEintrag]) -> Array[String]:
	var r: Array[String] = []
	for e: KatalogEintrag in liste:
		r.append(_kurz(e))
	return r


func test_ac15_kai_engpass_katalog_in_tabellenreihenfolge() -> void:
	var liste: Array[KatalogEintrag] = _eintraege(_engpass(3, [&"kai"]), _kai_welt())
	assert_array(_alle(liste)).is_equal(["schiffszahl_setzen(12,1)", "takt_setzen(12,2)",
			"grundsatz_setzen(bei_stau,kurz_laden)"])
	assert_array(liste[0].verweise).is_equal([&"kai_bauen"])


func test_ac15_umstieg_katalog_auf_weiterlinie() -> void:
	var liste: Array[KatalogEintrag] = _eintraege(_engpass(2, [&"umstieg"]), _umstieg_welt())
	assert_array(_alle(liste)).is_equal(["schiffszahl_setzen(12,3)", "takt_setzen(12,3)",
			"grundsatz_setzen(beim_laden,direkt)"])
	assert_array(liste[0].verweise).contains([&"direkte_linie"])


func test_ac15_gleichstand_b_und_d_gewinnt_b_und_d_allein_gewinnt_d() -> void:
	var s: KatalogSichtenDouble = _umstieg_welt()
	assert_str(_kurz(_eintraege(_engpass(2, [&"umstieg"]), s)[0])).is_equal("schiffszahl_setzen(12,3)")
	s.hl[2 * 1000 + D] = 301
	assert_str(_kurz(_eintraege(_engpass(2, [&"umstieg"]), s)[0])).is_equal("schiffszahl_setzen(14,3)")


func test_ac15_geltender_grundsatz_streicht_dritten_eintrag() -> void:
	var s: KatalogSichtenDouble = _kai_welt()
	s.grundsaetze[&"bei_stau"] = &"kurz_laden"
	assert_int(_eintraege(_engpass(3, [&"kai"]), s).size()).is_equal(2)
	var u: KatalogSichtenDouble = _umstieg_welt()
	u.grundsaetze[&"beim_laden"] = &"direkt"
	assert_int(_eintraege(_engpass(2, [&"umstieg"]), u).size()).is_equal(2)


func test_ac15_kein_katalog_bietet_am_kai_an() -> void:
	for b: Brennpunkt in [_engpass(3, [&"kai"]), _engpass(2, [&"umstieg"])]:
		var s: KatalogSichtenDouble = _kai_welt() if b.hafen == 3 else _umstieg_welt()
		for e: KatalogEintrag in _eintraege(b, s):
			assert_bool(e.kommando.nutzdaten.get("fach", &"") == &"am_kai").is_false()


func test_ac15_frachtberg_takt_und_leer_kataloge() -> void:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	s.linie_setzen(A, 2, 2, 3)
	s.linie_setzen(B, 2, 2, 3)
	s.linie_setzen(C, 2, 2, 3)
	var fb: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, 1, A, 2000, [])
	var liste: Array[KatalogEintrag] = _eintraege(fb, s)
	assert_array(_alle(liste)).is_equal(["schiffszahl_setzen(11,3)", "takt_setzen(11,3)"])
	assert_array(liste[0].verweise).is_equal([&"schiff_kaufen"])
	var takt: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, B, 1067, [&"hinkt"])
	assert_array(_alle(_eintraege(takt, s))).is_equal(["schiffszahl_setzen(12,3)", "takt_setzen(12,1)"])
	var unterbesetzt: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, B, 1067, [&"unterbesetzt"])
	assert_array(_alle(_eintraege(unterbesetzt, s))).is_equal(["schiffszahl_setzen(12,3)"])
	var leer: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.LEER, 0, C, 1168, [])
	var l: Array[KatalogEintrag] = _eintraege(leer, s)
	assert_array(_alle(l)).is_equal(["schiffszahl_setzen(13,1)", "takt_setzen(13,1)"])
	assert_array(l[0].verweise).is_empty()


func test_ac15_massnahmen_je_brennpunkt_2_endet_nach_dem_zweiten() -> void:
	assert_int(_eintraege(_engpass(3, [&"kai"]), _kai_welt(), 2).size()).is_equal(2)
	assert_int(_eintraege(_engpass(2, [&"umstieg"]), _umstieg_welt(), 2).size()).is_equal(2)
	assert_int(_eintraege(_engpass(2, [&"umstieg"]), _umstieg_welt(), 1).size()).is_equal(1)


func test_kandidaten_haben_besitzer_1_und_keine_eingriffs_id() -> void:
	for e: KatalogEintrag in _eintraege(_engpass(3, [&"kai"]), _kai_welt()):
		assert_int(e.kommando.besitzer).is_equal(1)
		assert_int(e.kommando.eingriff_id).is_equal(0)


func test_kai_ziel_linien_gleichstand_kleinere_quelle() -> void:
	var s: KatalogSichtenDouble = _kai_welt()
	s.kai[3 * 1000 + C] = 2
	s.linie_setzen(C, 3, 2, 3)
	var liste: Array[KatalogEintrag] = _eintraege(_engpass(3, [&"kai"]), s)
	assert_str(_kurz(liste[0])).is_equal("schiffszahl_setzen(12,1)")
	assert_str(_kurz(liste[1])).is_equal("takt_setzen(12,2)")


func test_kai_ohne_wartende_linie_hat_nur_den_grundsatz() -> void:
	var s: KatalogSichtenDouble = _kai_welt()
	s.kai.clear()
	assert_array(_alle(_eintraege(_engpass(3, [&"kai"]), s))).is_equal(
			["grundsatz_setzen(bei_stau,kurz_laden)"])


func test_ac5_takt_dichter_grenzen() -> void:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	var fb: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, 1, A, 2000, [])
	s.linie_setzen(A, 3, 2, 3)
	assert_array(_alle(_eintraege(fb, s))).is_equal(["schiffszahl_setzen(11,3)"])
	s.linie_setzen(A, 2, 2, 3)
	assert_str(_alle(_eintraege(fb, s))[1]).is_equal("takt_setzen(11,3)")


func test_ac5_takt_laenger_grenzen() -> void:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	var leer: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.LEER, 0, C, 1168, [])
	s.linie_setzen(C, 0, 2, 3)
	assert_array(_alle(_eintraege(leer, s))).is_equal(["schiffszahl_setzen(13,1)"])
	s.linie_setzen(C, 1, 2, 3)
	assert_str(_alle(_eintraege(leer, s))[1]).is_equal("takt_setzen(13,0)")


func test_ac5_plus_ein_schiff_nur_unter_bedarf() -> void:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	var fb: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, 1, A, 2000, [])
	s.linie_setzen(A, 2, 2, 3)
	assert_str(_alle(_eintraege(fb, s))[0]).is_equal("schiffszahl_setzen(11,3)")
	for zugeteilt: int in [3, 4]:
		s.linie_setzen(A, 2, zugeteilt, 3)
		assert_array(_alle(_eintraege(fb, s))).is_equal(["takt_setzen(11,3)"])


func test_ac5_minus_ein_schiff_nur_ab_zwei() -> void:
	var s: KatalogSichtenDouble = KatalogSichtenDouble.new()
	var leer: Brennpunkt = Brennpunkt.neu(Brennpunkt.Art.LEER, 0, C, 1168, [])
	s.linie_setzen(C, 2, 2, 3)
	assert_str(_alle(_eintraege(leer, s))[0]).is_equal("schiffszahl_setzen(13,1)")
	s.linie_setzen(C, 2, 1, 3)
	assert_array(_alle(_eintraege(leer, s))).is_equal(["takt_setzen(13,1)"])


func test_ac16_schwererer_grund_waehlt_den_katalog() -> void:
	var s: KatalogSichtenDouble = _kai_welt()
	s.am_hafen(3, [B, C])
	s.hl[3 * 1000 + B] = 300
	var beide: Brennpunkt = _engpass(3, [&"kai", &"umstieg"])
	assert_str(_letzter(_eintraege(beide, s))).is_equal("grundsatz_setzen(bei_stau,kurz_laden)")
	s.schweren[3 * 1000 + 1] = 1300
	s.schweren[3 * 1000 + 0] = 1300
	assert_str(_letzter(_eintraege(beide, s))).is_equal("grundsatz_setzen(bei_stau,kurz_laden)")
	s.schweren[3 * 1000 + 1] = 1600
	assert_str(_letzter(_eintraege(beide, s))).is_equal("grundsatz_setzen(beim_laden,direkt)")


# brennpunkte/019 AC-1: die Api-Aliase tragen dieselben Werte wie die Systeme.
func test_api_aliase_gleichen_den_systemen() -> void:
	assert_that(SchiffeApi.ART_SCHIFFSZAHL_SETZEN).is_equal(SchiffeSystem.ART_SCHIFFSZAHL_SETZEN)
	assert_str(SchiffeApi.NUTZ_LINIE).is_equal(SchiffeSystem.NUTZ_LINIE)
	assert_str(SchiffeApi.NUTZ_SOLL).is_equal(SchiffeSystem.NUTZ_SOLL)
	assert_that(LiniennetzApi.ART_TAKT_SETZEN).is_equal(Liniennetz.ART_TAKT_SETZEN)
	assert_str(LiniennetzApi.NUTZ_LINIE).is_equal(Liniennetz.NUTZ_LINIE)
	assert_str(LiniennetzApi.NUTZ_STUFE).is_equal(Liniennetz.NUTZ_STUFE)
	assert_that(EngpassApi.ART_GRUNDSATZ_SETZEN).is_equal(Engpass.ART_GRUNDSATZ_SETZEN)
	assert_str(EngpassApi.NUTZ_FACH).is_equal(Engpass.NUTZ_FACH)
	assert_str(EngpassApi.NUTZ_WAHL).is_equal(Engpass.NUTZ_WAHL)
