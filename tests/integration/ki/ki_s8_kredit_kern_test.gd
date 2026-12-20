## S8 im echten Kern (KI Story 009, AC-10, AC-22, AC-23): `KI-Welt` nach AC-8 (1 K, Rahmen 3 600 000, Schuld 0), Seams für
## Kasse und Welt-Ladung. Integrationstest, weil er Regeldaten-Dateien liest und den echten Kern baut.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2


func _lauf(kasse: int, bis_s: int, mit_entfernen: bool = false) -> Array:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	var seams: Array[Dictionary] = [
		{"offset": 3700, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": kasse},
		{"offset": 3700, "art": Szenarien.SEAM_LADUNG, "herkunft": 7, "ziel": 5, "menge": 120, "hafen": 7},
	]
	if mit_entfernen:
		seams.append({"offset": 7300, "art": Szenarien.SEAM_LADUNG_ENTFERNEN, "haefen": [5, 7]})
	s.seams = seams
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, bis_s)
	return [s, l, ki]


func _konto(l: Szenarien.Lauf) -> Konto:
	return (l.a.system(&"wirtschaft") as Wirtschaft).konto(KI)


func _kommandos_bei(l: Szenarien.Lauf, offset: int) -> Array[Kommando]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var treffer: Array[Kommando] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI and k.zeitstempel - l.s0 == offset:
			treffer.append(k)
	return treffer


func _arten(l: Szenarien.Lauf) -> Array[String]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var arten: Array[String] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI:
			arten.append(String(k.art))
	return arten


# AC-10: nach AC-8 ist der Zug +7200 Ruhe (Lücke 8 400 000 > freier Rahmen 3 600 000).
func test_ac10_zug_7200_ist_ruhe() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, 7200)
	assert_int(_kommandos_bei(l, 7200).size()).is_equal(0)
	assert_int(_konto(l).kasse).is_equal(4_000_000)
	assert_int(_konto(l).schuld).is_equal(0)
	assert_int(ki.fehlerzaehler()).is_equal(0)


# AC-22: kasse 7 300 000 und 7 200 000: der Zug +7200 nimmt die ganze Lücke als Kredit, +10 800 kauft die Linie.
func test_ac22_kasse_7_300_000_kredit_3_500_000() -> void:
	var t: Array = _lauf(7_300_000, 7200)
	var l: Szenarien.Lauf = t[1]
	var ks: Array[Kommando] = _kommandos_bei(l, 7200)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("kredit_aufnehmen")
	assert_dict(ks[0].nutzdaten).is_equal({"betrag": 3_500_000})
	assert_int(_konto(l).kasse).is_equal(10_800_000)
	assert_int(_konto(l).schuld).is_equal(3_500_000)


func test_ac22_kasse_7_200_000_kredit_und_danach_linie() -> void:
	var t: Array = _lauf(7_200_000, 7200)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var ki: KiReederei = t[2]
	assert_dict(_kommandos_bei(l, 7200)[0].nutzdaten).is_equal({"betrag": 3_600_000})
	Szenarien.laufen(l, s, 10_800)
	var ks: Array[Kommando] = _kommandos_bei(l, 10_800)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("linie_kaufen")
	assert_array(ks[0].nutzdaten[KiPruefleiter.NUTZ_HAEFEN] as Array).is_equal([5, 7])
	assert_int(_konto(l).kasse).is_equal(8_800_000)
	assert_int(ki.fehlerzaehler()).is_equal(0)


func test_ac22_kasse_7_199_999_und_4_000_000_ruhe() -> void:
	for kasse: int in [7_199_999, 4_000_000]:
		var t: Array = _lauf(kasse, 7200)
		var l: Szenarien.Lauf = t[1]
		assert_int(_kommandos_bei(l, 7200).size()).is_equal(0)
		assert_int(_konto(l).schuld).is_equal(0)
		assert_int(_konto(l).kasse).is_equal(kasse)


# AC-23: Fall 7 300 000, die Ladung an 5 und 7 verschwindet bei +7300. Danach nur Ruhe, kein Tilgen vor dem Stichtag.
func test_ac23_bedingung_faellt_weg_nur_ruhe_kein_tilgen() -> void:
	var t: Array = _lauf(7_300_000, 18_000, true)
	var l: Szenarien.Lauf = t[1]
	var ki: KiReederei = t[2]
	assert_array(l.seam_ok).is_equal([true, true, true])
	for offset: int in [10_800, 14_400, 18_000]:
		assert_int(_kommandos_bei(l, offset).size()).is_equal(0)
	assert_bool(_arten(l).has("kredit_tilgen")).is_false()
	assert_int(_konto(l).schuld).is_equal(3_500_000)
	assert_int(_konto(l).kasse).is_equal(10_800_000)
	assert_int(ki.fehlerzaehler()).is_equal(0)


# AC-23: getilgt wird nur am Stichtag +21 600, automatisch (Wirtschaft, Regel 9). Ein Seam setzt die Erlöse der laufenden
# Periode (Testbau), damit der Saldo positiv ist; die KI gibt auch dann kein `kredit_tilgen`.
func test_ac23_getilgt_nur_am_stichtag() -> void:
	var t: Array = _lauf(7_300_000, 21_599, true)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var w: Wirtschaft = l.a.system(&"wirtschaft") as Wirtschaft
	assert_int(_konto(l).schuld).is_equal(3_500_000)
	assert_int(w.naechster_stichtag_s() - l.s0).is_equal(21_600)
	_konto(l).periode.erloese = 20_000_000
	Szenarien.laufen(l, s, 21_600)
	assert_int(w.naechster_stichtag_s() - l.s0).is_greater(21_600)
	assert_int(_konto(l).schuld).is_less(3_500_000)
	assert_bool(_arten(l).has("kredit_tilgen")).is_false()
