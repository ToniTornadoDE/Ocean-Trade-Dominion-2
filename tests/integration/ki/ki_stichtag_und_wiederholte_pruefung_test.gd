## Konto, Dispo, Stichtagssekunde und wiederholte Prüfung im echten Kern (KI Story 011, AC-24 ohne `IN`, AC-25, AC-28).
## Der `IN`-Teil von AC-24 (Szenario `IN` mit echter KI) gehört zu ki/013. Integrationstest: liest Regeldaten-Dateien.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")
const NachSendenPort := preload("res://tests/support/ki/nach_senden_port.gd")
const PFAD_RESERVE_0: String = "res://tests/fixtures/ki-reederei/regeldaten_ki0_reserve0.json"

const KI: int = 2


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


func _schiffe_ki(l: Szenarien.Lauf) -> int:
	var n: int = 0
	for s: Schiff in (l.a.system(&"schiffe") as SchiffeSystem).zustand().schiffe():
		if s.besitzer == KI:
			n += 1
	return n


## Summe der Kaufzeilen im Hauptbuch (Betrag): wächst mit jedem wirksamen Kauf.
func _kaufzeilen(l: Szenarien.Lauf) -> int:
	var n: int = 0
	for z: HauptbuchZeile in _konto(l).hauptbuch:
		if z.art == HauptbuchZeile.Art.KAUF:
			n += z.betrag
	return n


# --- AC-24 (ohne Szenario `IN`) ---

func _dispo_lauf(kasse: int) -> Szenarien.Lauf:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.regeldaten_pfad = PFAD_RESERVE_0
	s.ki_kommandos = [{"offset": 100, "art": Engpass.ART_GRUNDSATZ_SETZEN,
			"nutzdaten": {Engpass.NUTZ_FACH: &"bei_stau", Engpass.NUTZ_WAHL: &"kurz_laden"}}]
	s.seams = [
		{"offset": 3500, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": kasse},
		{"offset": 3500, "art": Szenarien.SEAM_ENGPASS_KAI, "besitzer": KI, "hafen": 5},
	]
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, 3600)
	assert_array(l.seam_ok).is_equal([true, true])
	return l


func test_ac24_kasse_minus_1_ruhe_kein_kauf_kein_kredit() -> void:
	var l: Szenarien.Lauf = _dispo_lauf(-1)
	assert_int(_konto(l).kasse).is_equal(-1)
	assert_int(_bei(l, 3600).size()).is_equal(0)
	assert_int(_konto(l).schuld).is_equal(0)
	assert_int(_kaufzeilen(l)).is_equal(0)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)


func test_ac24_kasse_0_kredit_3_000_000() -> void:
	var l: Szenarien.Lauf = _dispo_lauf(0)
	var ks: Array[Kommando] = _bei(l, 3600)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("kredit_aufnehmen")
	assert_dict(ks[0].nutzdaten).is_equal({"betrag": 3_000_000})
	assert_int(_konto(l).schuld).is_equal(3_000_000)
	assert_int(_konto(l).kasse).is_equal(3_000_000)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)


# --- AC-25 ---

func _stichtag_lauf(kasse: int, bis_s: int) -> Array:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.seams = [{"offset": 20_000, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": kasse}]
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, bis_s)
	return [s, l]


func test_ac25_zug_sieht_kasse_nach_stichtag_und_kauft_region_5() -> void:
	var t: Array = _stichtag_lauf(12_600_000, 21_599)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var kauf_vorher: int = _kaufzeilen(l)
	Szenarien.laufen(l, s, 21_600)
	var ks: Array[Kommando] = _bei(l, 21_600)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("region_erschliessen")
	assert_int(ks[0].nutzdaten[KiPruefleiter.NUTZ_REGION] as int).is_equal(5)
	assert_int(_konto(l).kasse).is_equal(1_600_000)
	# Der Kauf wirkte: Region 5 kostet 10 800 000 und steht als Kaufzeile im Hauptbuch.
	assert_int(_kaufzeilen(l)).is_equal(kauf_vorher + 10_800_000)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)


func test_ac25_12_599_999_kredit_1_und_danach_region_5() -> void:
	var t: Array = _stichtag_lauf(12_599_999, 21_599)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var kauf_vorher: int = _kaufzeilen(l)
	Szenarien.laufen(l, s, 21_600)
	var ks: Array[Kommando] = _bei(l, 21_600)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("kredit_aufnehmen")
	assert_dict(ks[0].nutzdaten).is_equal({"betrag": 1})
	assert_int(_kaufzeilen(l)).is_equal(kauf_vorher)
	Szenarien.laufen(l, s, 25_200)
	ks = _bei(l, 25_200)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("region_erschliessen")
	assert_int(ks[0].nutzdaten[KiPruefleiter.NUTZ_REGION] as int).is_equal(5)
	assert_int(_kaufzeilen(l)).is_equal(kauf_vorher + 10_800_000)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)


# --- AC-28 ---

func test_ac28_kasse_faellt_zwischen_phase_60_und_255_kein_kauf_ohne_e() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	var port: NachSendenPort = NachSendenPort.new(l.a.kern.kommando_dienst())
	var konto: Konto = _konto(l)
	port.nach_senden = func() -> void: konto.kasse = 7_199_999
	Szenarien.laufen(l, s, 3599)
	var schiffe_vorher: int = _schiffe_ki(l)
	var kasse_vorher: int = konto.kasse
	var kauf_vorher: int = _kaufzeilen(l)
	ki.kommando_port_setzen(port)
	Szenarien.laufen(l, s, 3600)
	assert_int(port.seam_zaehler).is_equal(1)
	assert_int(_bei(l, 3600).size()).is_equal(1)
	assert_str(String(_bei(l, 3600)[0].art)).is_equal("schiff_kaufen")
	assert_int(kasse_vorher).is_greater(7_199_999)
	assert_int(konto.kasse).is_equal(7_199_999)
	assert_int(_schiffe_ki(l)).is_equal(schiffe_vorher)
	assert_int(_kaufzeilen(l)).is_equal(kauf_vorher)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)
	assert_int(ki.fehlerzaehler()).is_equal(0)


# Gegenlauf ohne Seam: derselbe Kauf bei +3600 wirkt (Schiff, Kaufzeile, Kasse sinkt um 7 200 000).
func test_ac28_gegenlauf_ohne_seam_kauf_wirkt() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	ki.kommando_port_setzen(l.a.kern.kommando_dienst())
	Szenarien.laufen(l, s, 3599)
	var schiffe_vorher: int = _schiffe_ki(l)
	var kasse_vorher: int = _konto(l).kasse
	var kauf_vorher: int = _kaufzeilen(l)
	Szenarien.laufen(l, s, 3600)
	assert_str(String(_bei(l, 3600)[0].art)).is_equal("schiff_kaufen")
	assert_int(_schiffe_ki(l)).is_equal(schiffe_vorher + 1)
	assert_int(_kaufzeilen(l)).is_greater(kauf_vorher)
	assert_int(_konto(l).kasse).is_equal(kasse_vorher - 7_200_000)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)
