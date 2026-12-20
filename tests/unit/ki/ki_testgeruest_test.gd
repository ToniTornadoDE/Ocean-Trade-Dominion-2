## Testgerüst der KI-Reederei (Story ki/002, TV-1 bis TV-3, TR-ki-004, -005, -008): Fixture-Werte als Konstanten,
## Protokolle, `KI-Double` und die Form der Szenarien. Unit-Test ohne Dateizugriff und ohne echten Kern; Rücklesen der
## Datei und Prüfsumme P stehen in tests/integration/ki/ki_testgeruest_kern_test.gd.
extends GdUnitTestSuite

const KiWelt := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")
const KiDouble := preload("res://tests/support/ki/ki_double.gd")
const AufrufProtokoll := preload("res://tests/support/ki/aufruf_protokoll.gd")
const LeseProtokoll := preload("res://tests/support/ki/lese_protokoll.gd")
const ZufallProtokoll := preload("res://tests/support/ki/zufall_protokoll.gd")


## Port, der Kommandos nur aufzeichnet.
class AufzeichnenderPort:
	extends KommandoPort
	var kommandos: Array[Kommando] = []

	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		return PruefErgebnis.new()

	func kommando_senden(kommando: Kommando) -> PruefErgebnis:
		kommandos.append(kommando)
		return PruefErgebnis.new()


func test_tv1_regionen_und_haefen() -> void:
	for r: int in range(1, 7):
		assert_array(KiWelt.haefen_in(r)).is_equal([2 * r - 1, 2 * r])
	assert_int(KiWelt.region_von(12)).is_equal(6)
	assert_int(KiWelt.region_von(13)).is_equal(0)
	assert_int(KiWelt.HEIMATHAFEN_KI).is_equal(5)


func test_tv1_distanzen_nach_gdd() -> void:
	var soll: Dictionary = {6: 100, 1: 150, 2: 160, 3: 300, 4: 320, 7: 220, 8: 399, 9: 220, 10: 400, 11: 600, 12: 1000}
	for h: int in soll:
		assert_int(KiWelt.distanz(5, h)).is_equal(soll[h])
		assert_int(KiWelt.distanz(h, 5)).is_equal(soll[h])
	assert_int(KiWelt.distanz(1, 2)).is_equal(65)
	assert_int(KiWelt.distanz(3, 9)).is_equal(300)
	assert_int(KiWelt.distanz(5, 5)).is_equal(0)
	var dreihundert: int = 0
	var paare: int = 0
	for a: int in range(1, 13):
		for b: int in range(a + 1, 13):
			paare += 1
			if KiWelt.distanz(a, b) == 300:
				dreihundert += 1
	assert_int(paare).is_equal(66)
	assert_int(dreihundert).is_equal(55)


func test_tv1_regeldaten_ki0_und_in0_werte() -> void:
	assert_int(KiWelt.KI0["ki_takt_s"]).is_equal(3600)
	assert_int(KiWelt.KI0["ki_reserve_tage"]).is_equal(2)
	assert_int(KiWelt.KI0["ki_hochsee_sm"]).is_equal(400)
	assert_int(KiWelt.KI0["ki_schwelle_teu"]).is_equal(120)
	assert_int(KiWelt.KI0["ki_last_pm"]).is_equal(1500)
	assert_int(KiWelt.KI0["ki_ruhe_s"]).is_equal(86_400)
	assert_int(KiWelt.KI0["ki_heimathafen_ersatz"]).is_equal(1)
	assert_str(KiWelt.KI0["ki_name"] as String).is_equal("Südkreuz")
	assert_int(KiWelt.KI0_HEIMATHAEFEN[2]).is_equal(5)
	assert_int(KiWelt.RAHMEN_PM).is_equal(500)
	assert_int(KiWelt.BETRIEBSKOSTEN_K).is_equal(800_000)
	assert_int(KiWelt.BETRIEBSKOSTEN_H).is_equal(2_600_000)
	assert_int(KiWelt.KAUFPREIS_K).is_equal(7_200_000)
	assert_int(KiWelt.KAUFPREIS_H).is_equal(24_000_000)
	assert_int(KiWelt.KAPAZITAET_K).is_equal(120)
	assert_int(KiWelt.KAPAZITAET_H).is_equal(300)
	assert_int(KiWelt.DECKEL_TEU).is_equal(600)
	assert_int(KiWelt.STAU_DAUER_S).is_equal(21_600)


func test_tv2_aufrufprotokoll_zaehlt_je_zug() -> void:
	var p: AufrufProtokoll = AufrufProtokoll.new()
	p.zug_beginnen(3600)
	p.eintragen(AufrufProtokoll.KAUF_VORPRUEFEN, [5, 1])
	p.eintragen(AufrufProtokoll.KOMMANDO_PRUEFEN, [&"region_erschliessen"])
	p.zug_beginnen(7200)
	p.eintragen(AufrufProtokoll.KAUF_VORPRUEFEN, [6, 1])
	assert_int(p.anzahl(AufrufProtokoll.KOMMANDO_PRUEFEN)).is_equal(1)
	assert_int(p.anzahl(AufrufProtokoll.KAUF_VORPRUEFEN)).is_equal(2)
	assert_int(p.anzahl(AufrufProtokoll.KAUF_VORPRUEFEN, 3600)).is_equal(1)
	assert_array(p.argumente_von(AufrufProtokoll.KAUF_VORPRUEFEN, 1)).is_equal([6, 1])
	assert_array(p.zuege()).is_equal([3600, 7200])


func test_tv2_leseprotokoll_zeichnet_zugriff_genau_einmal() -> void:
	var p: LeseProtokoll = LeseProtokoll.new()
	var wert: Variant = p.lesen(&"identitaet", &"identitaet_lesen", 2, 5)
	assert_int(wert as int).is_equal(5)
	p.lesen(&"fracht", &"wartend_welt_nach", 0, 70, [7, 5])
	assert_int(p.anzahl(&"identitaet", &"identitaet_lesen", 2)).is_equal(1)
	assert_int(p.anzahl(&"identitaet", &"identitaet_lesen", 1)).is_equal(0)
	assert_int(p.anzahl(&"fracht", &"wartend_welt_nach")).is_equal(1)
	assert_array(p.sichten()).is_equal([&"fracht", &"identitaet"])


func test_tv2_zufallsprotokoll_zeichnet_quelle_und_art() -> void:
	var p: ZufallProtokoll = ZufallProtokoll.new()
	var w: int = p.zufall_wert(Szenarien.WELT_SEED, 25_165_823, 60, 0)
	assert_int(w).is_equal(Zufall.zufall_wert(Szenarien.WELT_SEED, 25_165_823, 60, 0))
	assert_int(p.anzahl(25_165_823, 60)).is_equal(1)
	assert_int(p.anzahl(25_165_823, 61)).is_equal(0)
	assert_int(p.aufrufe[0].index).is_equal(0)


func test_tv2_ki_double_sendet_als_besitzer_2_zur_sekunde() -> void:
	var d: KiDouble = KiDouble.new()
	d.kommando_planen(100, &"region_erschliessen", {"region": 4})
	d.kommando_planen(200, &"takt_setzen", {"linie": 1})
	var port: AufzeichnenderPort = AufzeichnenderPort.new()
	assert_int(d.senden_faellige(99, 1000, port)).is_equal(0)
	assert_int(d.senden_faellige(100, 1100, port)).is_equal(1)
	assert_int(d.senden_faellige(100, 1100, port)).is_equal(0)
	assert_int(port.kommandos.size()).is_equal(1)
	assert_int(port.kommandos[0].besitzer).is_equal(2)
	assert_int(port.kommandos[0].eingriff_id).is_equal(0)
	assert_int(port.kommandos[0].zeitstempel).is_equal(1100)
	assert_int(d.naechster_offset()).is_equal(200)
	assert_int(d.senden_faellige(500, 1500, port)).is_equal(1)
	assert_int(d.naechster_offset()).is_equal(-1)


func test_tv3_ki_kette_form() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	assert_int(s.aufkommen).is_equal(0)
	assert_int(s.ki_kommandos.size()).is_equal(2)
	assert_int((s.ki_kommandos[0] as Dictionary)["offset"] as int).is_equal(100)
	assert_str(String((s.ki_kommandos[0] as Dictionary)["art"])).is_equal("region_erschliessen")
	assert_int(((s.ki_kommandos[0] as Dictionary)["nutzdaten"] as Dictionary)[Investitionen.NUTZ_REGION] as int).is_equal(4)
	assert_int((s.ki_kommandos[1] as Dictionary)["offset"] as int).is_equal(200)
	var takt: Dictionary = (s.ki_kommandos[1] as Dictionary)["nutzdaten"] as Dictionary
	assert_int(takt[Liniennetz.NUTZ_LINIE] as int).is_equal(20_971_520)
	assert_int(takt[Liniennetz.NUTZ_STUFE] as int).is_equal(2)
	assert_int(s.seams.size()).is_equal(3)
	assert_int((s.seams[0] as Dictionary)["betrag"] as int).is_equal(30_000_000)
	assert_int((s.seams[1] as Dictionary)["menge"] as int).is_equal(70)
	assert_int((s.seams[1] as Dictionary)["hafen"] as int).is_equal(7)
	assert_int((s.seams[1] as Dictionary)["ziel"] as int).is_equal(5)
	assert_int((s.seams[2] as Dictionary)["menge"] as int).is_equal(50)
	assert_int((s.seams[2] as Dictionary)["hafen"] as int).is_equal(5)
	assert_int((s.seams[2] as Dictionary)["ziel"] as int).is_equal(7)
	assert_int(s.spieler_kommandos.size()).is_equal(0)


func test_tv3_ki_lauf_form_und_frische_objekte() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	assert_int(s.dauer_s).is_equal(8 * 86_400)
	assert_int(s.welt_seed).is_equal(Szenarien.WELT_SEED)
	assert_int(s.spieler_kommandos.size()).is_equal(0)
	assert_int(s.ki_kommandos.size()).is_equal(0)
	assert_bool(Szenarien.ki_lauf() == s).is_false()
