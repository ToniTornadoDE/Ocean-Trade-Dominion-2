## S2, S3 und `grundsatz_seit` im echten Kern (KI Story 010, AC-18 und AC-20). `KI-Welt` nach AC-8, ein Seam erzwingt den
## Kai-Engpass an 5 (Engpass-Zustand mit wartendem Schiff), ein Seam setzt die Kasse. `grundsatz_seit` schreibt allein die KI.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2


func _lauf(seams: Array[Dictionary], bis_s: int) -> Array:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.seams = seams
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, bis_s)
	return [s, l, ki]


func _kommandos(l: Szenarien.Lauf) -> Array[Kommando]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var liste: Array[Kommando] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI:
			liste.append(k)
	return liste


func _bei(l: Szenarien.Lauf, offset: int) -> Array[Kommando]:
	var treffer: Array[Kommando] = []
	for k: Kommando in _kommandos(l):
		if k.zeitstempel - l.s0 == offset:
			treffer.append(k)
	return treffer


func _konto(l: Szenarien.Lauf) -> Konto:
	return (l.a.system(&"wirtschaft") as Wirtschaft).konto(KI)


func _ac18_seams() -> Array[Dictionary]:
	return [
		{"offset": 3500, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": 4_599_999},
		{"offset": 3500, "art": Szenarien.SEAM_ENGPASS_KAI, "besitzer": KI, "hafen": 5},
	]


func test_ac18_zug_3600_grundsatz_bei_stau_und_grundsatz_seit() -> void:
	var t: Array = _lauf(_ac18_seams(), 3600)
	var l: Szenarien.Lauf = t[1]
	var ki: KiReederei = t[2]
	assert_array(l.seam_ok).is_equal([true, true])
	var ks: Array[Kommando] = _bei(l, 3600)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal(String(Engpass.ART_GRUNDSATZ_SETZEN))
	assert_str(String(ks[0].nutzdaten[Engpass.NUTZ_FACH])).is_equal("bei_stau")
	assert_str(String(ks[0].nutzdaten[Engpass.NUTZ_WAHL])).is_equal("kurz_laden")
	assert_int(ki.grundsatz_seit(KI, KiReederei.FACH_BEI_STAU)).is_equal(l.s0 + 3600)
	assert_int(ki.grundsatz_seit(KI, KiReederei.FACH_BEIM_LADEN)).is_equal(0)
	assert_int(ki.fehlerzaehler()).is_equal(0)


func test_ac18_zug_7200_kredit_und_10800_kai_kaufen_5_2() -> void:
	var t: Array = _lauf(_ac18_seams(), 7200)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var ki: KiReederei = t[2]
	var ks: Array[Kommando] = _bei(l, 7200)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("kredit_aufnehmen")
	assert_dict(ks[0].nutzdaten).is_equal({"betrag": 1})
	Szenarien.laufen(l, s, 10_800)
	ks = _bei(l, 10_800)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))
	assert_dict(ks[0].nutzdaten).is_equal(Investitionen.kai_nutzdaten(5, 2, ks[0].nutzdaten[Investitionen.NUTZ_KAUFPREIS] as int))
	assert_int(ks[0].nutzdaten[Investitionen.NUTZ_ZAHL] as int).is_equal(2)
	assert_int(_konto(l).kasse).is_equal(1_600_000)
	# Der Kredit im Zug +7200 ändert `grundsatz_seit` nicht.
	assert_int(ki.grundsatz_seit(KI, KiReederei.FACH_BEI_STAU)).is_equal(l.s0 + 3600)
	assert_int(ki.fehlerzaehler()).is_equal(0)


# AC-20: kais 4, Kai-Engpass von +25 000 bis +54 000; die Rücknahme kommt genau bei +111 600.
func test_ac20_ruecknahme_genau_bei_111600() -> void:
	var seams: Array[Dictionary] = [
		{"offset": 25_000, "art": Szenarien.SEAM_ENGPASS_KAI, "besitzer": KI, "hafen": 5, "kais": 4},
		{"offset": 54_000, "art": Szenarien.SEAM_ENGPASS_ENTFERNEN, "besitzer": KI, "hafen": 5},
	]
	var t: Array = _lauf(seams, 111_600)
	var l: Szenarien.Lauf = t[1]
	var ki: KiReederei = t[2]
	assert_array(l.seam_ok).is_equal([true, true])
	var gesetzt: Dictionary = {}
	for k: Kommando in _kommandos(l):
		if k.art == Engpass.ART_GRUNDSATZ_SETZEN:
			gesetzt[k.zeitstempel - l.s0] = String(k.nutzdaten[Engpass.NUTZ_WAHL])
	assert_dict(gesetzt).is_equal({25_200: "kurz_laden", 111_600: "voll_laden"})
	# Die Rücknahme setzt `grundsatz_seit` neu; 25 200 war der Wert davor (1 794 121 200 bei T_W 1 794 096 000).
	assert_int(l.s0 + 25_200).is_equal(1_794_121_200)
	assert_int(ki.grundsatz_seit(KI, KiReederei.FACH_BEI_STAU)).is_equal(l.s0 + 111_600)
	assert_int(ki.fehlerzaehler()).is_equal(0)
