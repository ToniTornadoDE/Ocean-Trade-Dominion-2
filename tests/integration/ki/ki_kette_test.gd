## Kette S4, S1, S6 im echten Kern (KI Story 008, AC-15, Regel 4): `KI-Kette`, Züge +3600 bis +18 000, je genau ein Kommando.
## Integrationstest, weil er Regeldaten-Dateien liest und den echten Kern baut.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
const LINIE_START: int = 20_971_520


func _kasse(l: Szenarien.Lauf) -> int:
	return (l.a.system(&"wirtschaft") as Wirtschaft).konto(KI).kasse


# Die Kommandos der KI im Sekundenfenster des Zugs [param offset] aus dem Kommando-Log des Kerns (kein öffentlicher Zugriff).
func _kommandos_bei(l: Szenarien.Lauf, offset: int) -> Array[Kommando]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var treffer: Array[Kommando] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI and k.zeitstempel - l.s0 == offset:
			treffer.append(k)
	return treffer


# AC-15: fünf Züge, je genau ein Kommando, mit `quelle` und Kasse nach der Tabelle.
func test_ac15_kette_s4_s1_s6_s4_s1() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	var soll: Array[Dictionary] = [
		{"offset": 3600, "art": &"schiff_kaufen", "quelle": 20_971_522, "kasse": 22_800_000},
		{"offset": 7200, "art": &"schiffszahl_setzen", "quelle": 0, "kasse": 22_800_000},
		{"offset": 10_800, "art": &"linie_kaufen", "quelle": 20_971_523, "kasse": 20_800_000},
		{"offset": 14_400, "art": &"schiff_kaufen", "quelle": 20_971_524, "kasse": 13_600_000},
		{"offset": 18_000, "art": &"schiffszahl_setzen", "quelle": 0, "kasse": 13_600_000},
	]
	for z: Dictionary in soll:
		var offset: int = z["offset"]
		Szenarien.laufen(l, s, offset)
		var ks: Array[Kommando] = _kommandos_bei(l, offset)
		assert_int(ks.size()).is_equal(1)
		var k: Kommando = ks[0]
		assert_str(String(k.art)).is_equal(String(z["art"] as StringName))
		assert_int(k.eingriff_id).is_equal(0)
		if (z["quelle"] as int) != 0:
			assert_array(k.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])).is_equal([z["quelle"] as int])
		assert_int(_kasse(l)).is_equal(z["kasse"] as int)
	assert_int(ki.fehlerzaehler()).is_equal(0)


# AC-15 Nutzdaten: erstes Schiff am Hafen 5 als Küstenfrachter, Zuteilung auf die Startlinie mit Soll 2, Linie [5, 7] auf
# Stufe 0, zweites Schiff wieder am Hafen 5, Zuteilung auf die neue Linie mit Soll 1.
func test_ac15_nutzdaten_der_kommandos() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, 18_000)
	var kauf: Kommando = _kommandos_bei(l, 3600)[0]
	assert_int(kauf.nutzdaten[KiPruefleiter.NUTZ_HAFEN] as int).is_equal(5)
	assert_int(kauf.nutzdaten[KiPruefleiter.NUTZ_KLASSE] as int).is_equal(1)
	var zuteilen: Kommando = _kommandos_bei(l, 7200)[0]
	assert_int(zuteilen.nutzdaten[KiPruefleiter.NUTZ_LINIE] as int).is_equal(LINIE_START)
	assert_int(zuteilen.nutzdaten[KiPruefleiter.NUTZ_SOLL] as int).is_equal(2)
	var linie: Kommando = _kommandos_bei(l, 10_800)[0]
	assert_array(linie.nutzdaten[KiPruefleiter.NUTZ_HAEFEN] as Array).is_equal([5, 7])
	assert_int(linie.nutzdaten[KiPruefleiter.NUTZ_STUFE] as int).is_equal(0)
	var kauf2: Kommando = _kommandos_bei(l, 14_400)[0]
	assert_int(kauf2.nutzdaten[KiPruefleiter.NUTZ_HAFEN] as int).is_equal(5)
	assert_int(kauf2.nutzdaten[KiPruefleiter.NUTZ_KLASSE] as int).is_equal(1)
	var zuteilen2: Kommando = _kommandos_bei(l, 18_000)[0]
	assert_int(zuteilen2.nutzdaten[KiPruefleiter.NUTZ_LINIE] as int).is_equal(20_971_523)
	assert_int(zuteilen2.nutzdaten[KiPruefleiter.NUTZ_SOLL] as int).is_equal(1)
