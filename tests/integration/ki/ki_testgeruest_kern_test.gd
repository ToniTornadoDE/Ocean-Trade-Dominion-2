## Fixture `KI-Welt` aus der Datei und Prüfsumme P der Szenarien (Story ki/002, TV-1 und TV-3). Integrationstest, weil er
## die Regeldaten-Datei liest und den echten Kern baut.
extends GdUnitTestSuite

const KiWelt := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")


func _baum() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(KiWelt.PFAD_KI0)) as Dictionary


func test_tv1_bundle_laedt_gueltig() -> void:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(KiWelt.PFAD_KI0), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()


func test_tv1_regionen_haefen_und_distanzen_aus_der_datei() -> void:
	var welt: Dictionary = _baum()["welt"] as Dictionary
	var haefen: Array = welt["haefen"] as Array
	assert_int(haefen.size()).is_equal(12)
	assert_int((welt["regionen"] as Array).size()).is_equal(6)
	for roh: Variant in haefen:
		var h: Dictionary = roh as Dictionary
		assert_int(int(h["region_id"])).is_equal(KiWelt.region_von(int(h["id"])))
	var distanzen: Array = welt["distanzen"] as Array
	assert_int(distanzen.size()).is_equal(66)
	for roh: Variant in distanzen:
		var d: Dictionary = roh as Dictionary
		assert_int(int(d["distanz"])).is_equal(KiWelt.distanz(int(d["hafen_a"]), int(d["hafen_b"])))


func test_tv1_ki0_und_in0_werte_aus_der_datei() -> void:
	var b: Dictionary = _baum()
	var ki: Dictionary = b["ki"] as Dictionary
	for schluessel: String in KiWelt.KI0:
		# `ki_name` ist Klasse B und steht nicht im Klasse-A-Abschnitt `ki` (ki/003, offener Punkt der Story).
		if schluessel == "ki_name":
			assert_bool(ki.has(schluessel)).is_false()
			continue
		var soll: Variant = KiWelt.KI0[schluessel]
		if soll is int:
			assert_int(int(ki[schluessel])).is_equal(soll)
		else:
			assert_str(ki[schluessel] as String).is_equal(soll as String)
	var heim: Dictionary = (ki["ki_heimathaefen"] as Array)[0] as Dictionary
	assert_int(int(heim["besitzer"])).is_equal(2)
	assert_int(int(heim["hafen"])).is_equal(5)
	assert_int(int((b["wirtschaft"] as Dictionary)["rahmen_pm"])).is_equal(KiWelt.RAHMEN_PM)
	assert_int(int((b["fracht"] as Dictionary)["deckel_teu"])).is_equal(KiWelt.DECKEL_TEU)
	assert_int(int((b["engpass"] as Dictionary)["stau_dauer_s"])).is_equal(KiWelt.STAU_DAUER_S)
	assert_int(int((b["investitionen"] as Dictionary)["linie_preis"])).is_equal(2_000_000)
	var klassen: Array = (b["welt"] as Dictionary)["schiffsklassen"] as Array
	var k: Dictionary = klassen[0] as Dictionary
	var h: Dictionary = klassen[1] as Dictionary
	assert_int(int(k["betriebskosten_tag"])).is_equal(KiWelt.BETRIEBSKOSTEN_K)
	assert_int(int(h["betriebskosten_tag"])).is_equal(KiWelt.BETRIEBSKOSTEN_H)
	assert_int(int(k["kaufpreis"])).is_equal(KiWelt.KAUFPREIS_K)
	assert_int(int(h["kaufpreis"])).is_equal(KiWelt.KAUFPREIS_H)
	assert_int(int(k["kapazitaet"])).is_equal(KiWelt.KAPAZITAET_K)
	assert_int(int(h["kapazitaet"])).is_equal(KiWelt.KAPAZITAET_H)


func _p_kette() -> String:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	Szenarien.laufen(l, s, 400)
	assert_int(l.ki.ergebnisse.size()).is_equal(2)
	assert_int(l.seams_erledigt).is_equal(3)
	return l.a.summe()


func test_tv3_ki_kette_zweimal_gleiche_pruefsumme() -> void:
	var p1: String = _p_kette()
	var p2: String = _p_kette()
	assert_bool(p1.begins_with(EchterKernAufbau.SUMME_UNGUELTIG)).is_false()
	assert_str(p1).is_equal(p2)


func _p_lauf(sekunden: int) -> String:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	Szenarien.laufen(l, s, sekunden)
	return l.a.summe()


func test_tv3_ki_lauf_zweimal_gleiche_pruefsumme() -> void:
	var p1: String = _p_lauf(86_400)
	var p2: String = _p_lauf(86_400)
	assert_bool(p1.begins_with(EchterKernAufbau.SUMME_UNGUELTIG)).is_false()
	assert_str(p1).is_equal(p2)
