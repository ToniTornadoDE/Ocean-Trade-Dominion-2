## Abgelehnte Prüfungen im echten Kern (KI Story ki/012, GDD AC-27 und AC-37): `KI-Kette` mit `flotte_max` 1 und mit
## erschöpftem Laufnummernbereich von Besitzer 2. Der Protokoll-Port zeigt, welche Prüfung der Kern mit welchem Grund
## abgelehnt hat. Integrationstest, weil er Regeldaten-Dateien liest und den echten Kern baut.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")
const ProtokollPort := preload("res://tests/support/ki/pruef_protokoll_port.gd")

const KI: int = 2
const ERSTE_QUELLE: int = 20_971_522


# `KI-Kette`; [param flotte_max_1] tauscht die Regeldaten (`flotte_max` 1), [param ladung] lässt die Welt-Ladung weg,
# [param erschoepft] setzt den Laufnummernzähler von Besitzer 2 bei +300 auf den letzten Wert.
func _lauf(flotte_max_1: bool, ladung: bool, erschoepft: bool) -> Array:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	if flotte_max_1:
		s.regeldaten_pfad = Szenarien.PFAD_FLOTTE_1
	var seams: Array[Dictionary] = []
	for seam: Dictionary in s.seams:
		if ladung or seam["art"] != Szenarien.SEAM_LADUNG:
			seams.append(seam)
	if erschoepft:
		seams.append({"offset": 300, "art": Szenarien.SEAM_LAUFNUMMERN_ERSCHOEPFEN, "besitzer": KI})
	s.seams = seams
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	var port: ProtokollPort = ProtokollPort.new(l.a.kern.kommando_dienst())
	ki.kommando_port_setzen(port)
	Szenarien.laufen(l, s, 3500)
	return [s, l, port, ki]


func _kommandos_bei(l: Szenarien.Lauf, offset: int) -> Array[Kommando]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var treffer: Array[Kommando] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI and k.zeitstempel - l.s0 == offset:
			treffer.append(k)
	return treffer


func _log_arten_ki(l: Szenarien.Lauf) -> Array[String]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var arten: Array[String] = []
	for i: int in log.groesse():
		var k: Kommando = log.eintrag(i)
		if k.besitzer == KI:
			arten.append(String(k.art))
	return arten


func _protokoll_bei(port: ProtokollPort, art: StringName) -> Array[Dictionary]:
	var treffer: Array[Dictionary] = []
	for p: Dictionary in port.protokoll:
		if p["art"] == art:
			treffer.append(p)
	return treffer


# AC-27: `flotte_max` lehnt S4 ab; S6 gibt `linie_kaufen([5, 7], 0)` mit `quelle` 20 971 522; kein `schiff_kaufen` im Log; E bleibt.
func test_ac27_flotte_max_s4_abgelehnt_s6_gibt_linie_kaufen() -> void:
	var t: Array = _lauf(true, true, false)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var port: ProtokollPort = t[2]
	var ki: KiReederei = t[3]
	var e_vorher: int = l.a.kern.besitz().naechster_eingriff()
	Szenarien.laufen(l, s, 3600)
	var ks: Array[Kommando] = _kommandos_bei(l, 3600)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("linie_kaufen")
	assert_array(ks[0].nutzdaten[KiPruefleiter.NUTZ_HAEFEN] as Array).is_equal([5, 7])
	assert_int(ks[0].nutzdaten[KiPruefleiter.NUTZ_STUFE] as int).is_equal(0)
	assert_array(ks[0].nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])).is_equal([ERSTE_QUELLE])
	assert_bool(_log_arten_ki(l).has("schiff_kaufen")).is_false()
	assert_int(l.a.kern.besitz().naechster_eingriff()).is_equal(e_vorher)
	assert_int(ki.fehlerzaehler()).is_equal(0)
	# Die Ablehnung kam vom Kern (oder der Vorprüfung davor): kein `schiff_kaufen` wurde angenommen.
	for p: Dictionary in _protokoll_bei(port, &"schiff_kaufen"):
		assert_bool(p["angenommen"] as bool).is_false()
		assert_str(String(p["grund"])).is_equal("flotte_max")


# AC-27 Gegenlauf: dieselbe Welt mit `flotte_max` 150 kauft bei +3600 das Schiff (AC-15), mit derselben `quelle`.
func test_ac27_gegenlauf_flotte_max_150_gibt_schiff_kaufen() -> void:
	var t: Array = _lauf(false, true, false)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	Szenarien.laufen(l, s, 3600)
	var ks: Array[Kommando] = _kommandos_bei(l, 3600)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("schiff_kaufen")
	assert_array(ks[0].nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])).is_equal([ERSTE_QUELLE])


# AC-37: Laufnummernbereich erschöpft: der Kern lehnt `schiff_kaufen` mit `quelle_erschoepft` ab, es entsteht kein
# Stammobjekt (Zähler bleibt), die Leiter läuft weiter (ohne Ladung kein Ziel für S6, also S7), E bleibt.
func test_ac37_quelle_erschoepft_s4_abgelehnt_s7_gibt_region_erschliessen() -> void:
	var t: Array = _lauf(false, false, true)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var port: ProtokollPort = t[2]
	var ki: KiReederei = t[3]
	Szenarien.laufen(l, s, 3590)
	assert_array(l.seam_ok).is_equal([true, true])
	var e_vorher: int = l.a.kern.besitz().naechster_eingriff()
	var zaehler_vorher: int = l.a.kern.besitz().naechste_laufnummer(KI, Kennungen.BEREICH_ANDERE)
	assert_int(zaehler_vorher).is_equal(Kennungen.LAUFNUMMER_MAX)
	Szenarien.laufen(l, s, 3600)
	var ks: Array[Kommando] = _kommandos_bei(l, 3600)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("region_erschliessen")
	assert_int(ks[0].nutzdaten[KiPruefleiter.NUTZ_REGION] as int).is_equal(5)
	assert_bool(_log_arten_ki(l).has("schiff_kaufen")).is_false()
	var s4: Array[Dictionary] = _protokoll_bei(port, &"schiff_kaufen")
	assert_int(s4.size()).is_greater(0)
	assert_bool(s4[s4.size() - 1]["angenommen"] as bool).is_false()
	assert_str(String(s4[s4.size() - 1]["grund"])).is_equal("quelle_erschoepft")
	assert_int(l.a.kern.besitz().naechste_laufnummer(KI, Kennungen.BEREICH_ANDERE)).is_equal(zaehler_vorher)
	assert_int(l.a.kern.besitz().naechster_eingriff()).is_equal(e_vorher)
	assert_int(ki.fehlerzaehler()).is_equal(0)


# AC-37 Gegenlauf: ohne den Seam kauft S4 bei +3600 das Schiff und der Zähler rückt.
func test_ac37_gegenlauf_bereich_frei_gibt_schiff_kaufen_und_zaehler_rueckt() -> void:
	var t: Array = _lauf(false, false, false)
	var s: Szenarien.Szenario = t[0]
	var l: Szenarien.Lauf = t[1]
	var vorher: int = l.a.kern.besitz().naechste_laufnummer(KI, Kennungen.BEREICH_ANDERE)
	Szenarien.laufen(l, s, 3600)
	var ks: Array[Kommando] = _kommandos_bei(l, 3600)
	assert_int(ks.size()).is_equal(1)
	assert_str(String(ks[0].art)).is_equal("schiff_kaufen")
	assert_int(l.a.kern.besitz().naechste_laufnummer(KI, Kennungen.BEREICH_ANDERE)).is_greater(vorher)
