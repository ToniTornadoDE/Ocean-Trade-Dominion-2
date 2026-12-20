## Fixtures von Investitionen und Netzstile (Story investitionen/004, T-1, GDD "Testvoraussetzungen"): `IN0`, `IN-Welt`,
## `IN-Gleich`, `IN-Gleich-90` und `IN-Solo` liegen als Dateien vor und laden über den echten Lader ohne Verstoß.
## Integrationstest, weil er Dateien liest (Unit-Tests ohne Datei-I/O). Die Fixtures werden nur gelesen.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")


func _buendel(pfad: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(pfad)) as Dictionary


func _laden(pfad: String) -> LadeBefund:
	return RegeldatenLader.new().laden(FileAccess.get_file_as_string(pfad), "", "", "")


func _distanz(buendel: Dictionary, a: int, b: int) -> int:
	for roh: Variant in (buendel["welt"] as Dictionary)["distanzen"] as Array:
		var d: Dictionary = roh as Dictionary
		if int(d["hafen_a"]) == a and int(d["hafen_b"]) == b:
			return int(d["distanz"])
	return -1


func _region_von(buendel: Dictionary, hafen: int) -> int:
	for roh: Variant in (buendel["welt"] as Dictionary)["haefen"] as Array:
		var h: Dictionary = roh as Dictionary
		if int(h["id"]) == hafen:
			return int(h["region_id"])
	return -1


func _haefen_in(buendel: Dictionary, region: int) -> Array[int]:
	var liste: Array[int] = []
	for roh: Variant in (buendel["welt"] as Dictionary)["haefen"] as Array:
		var h: Dictionary = roh as Dictionary
		if int(h["region_id"]) == region:
			liste.append(int(h["id"]))
	return liste


func test_t1_alle_fixtures_laden_ohne_verstoss() -> void:
	for pfad: String in [Szenario.PFAD_IN0, Szenario.PFAD_IN_WELT, Szenario.PFAD_IN_GLEICH,
			Szenario.PFAD_IN_GLEICH_90, Szenario.PFAD_IN_SOLO]:
		var befund: LadeBefund = _laden(pfad)
		assert_object(befund.verstoss_a).is_null()
		assert_bool(befund.ist_gueltig()).is_true()
		assert_object(befund.investitionen_regeldaten).is_not_null()


func test_t1_in_welt_regionen_haefen_distanzen_und_klassen() -> void:
	var b: Dictionary = _buendel(Szenario.PFAD_IN_WELT)
	for r: int in range(1, 7):
		assert_array(_haefen_in(b, r)).is_equal([2 * r - 1, 2 * r])
	assert_int(_distanz(b, 1, 2)).is_equal(65)
	var andere: int = 0
	for roh: Variant in (b["welt"] as Dictionary)["distanzen"] as Array:
		var d: Dictionary = roh as Dictionary
		if int(d["distanz"]) == 100:
			andere += 1
	assert_int(andere).is_equal(65)
	var klassen: Array = (b["welt"] as Dictionary)["schiffsklassen"] as Array
	assert_int(int((klassen[0] as Dictionary)["kaufpreis"])).is_equal(7_200_000)
	assert_int(int((klassen[1] as Dictionary)["kaufpreis"])).is_equal(24_000_000)
	assert_int(klassen.size()).is_equal(2)
	assert_int(int((klassen[0] as Dictionary)["id"])).is_equal(1)
	assert_int(int((klassen[1] as Dictionary)["id"])).is_equal(2)
	# Kennung 99 ist unbekannter Hafen, unbekannte Region und unbekannte Klasse.
	assert_int(_region_von(b, Szenario.UNBEKANNT)).is_equal(-1)
	for roh: Variant in (b["welt"] as Dictionary)["regionen"] as Array:
		assert_int(int((roh as Dictionary)["id"])).is_not_equal(Szenario.UNBEKANNT)
	for roh: Variant in klassen:
		assert_int(int((roh as Dictionary)["id"])).is_not_equal(Szenario.UNBEKANNT)
	assert_int(_haefen_in(b, Szenario.UNBEKANNT).size()).is_equal(0)


func test_t1_gleich_gleich_90_und_solo() -> void:
	var gleich: Dictionary = _buendel(Szenario.PFAD_IN_GLEICH)
	assert_array(_haefen_in(gleich, 1)).is_equal([1, 2, 3])
	assert_int(_distanz(gleich, 1, 2)).is_equal(100)
	assert_int(_distanz(gleich, 1, 3)).is_equal(100)
	assert_int(_distanz(gleich, 2, 3)).is_equal(100)
	var neunzig: Dictionary = _buendel(Szenario.PFAD_IN_GLEICH_90)
	assert_array(_haefen_in(neunzig, 1)).is_equal([1, 2, 3])
	assert_int(_distanz(neunzig, 1, 2)).is_equal(100)
	assert_int(_distanz(neunzig, 1, 3)).is_equal(90)
	assert_int(_distanz(neunzig, 2, 3)).is_equal(100)
	var solo: Dictionary = _buendel(Szenario.PFAD_IN_SOLO)
	assert_array(_haefen_in(solo, 1)).is_equal([1])


func test_t1_in0_traegt_die_startwerte_des_gdd() -> void:
	var b: Dictionary = _buendel(Szenario.PFAD_IN0)
	var inv: Dictionary = b["investitionen"] as Dictionary
	var erwartet: Dictionary = {"linie_preis": 2000000, "kai_preis": 3000000, "region_basis": 6000000,
			"region_faktor_pm": 1800, "start_takt_stufe": 0, "stil_min_linien": 4, "stil_min_haefen": 4,
			"stil_direkt_max_pm": 400, "stil_hub_min_pm": 650, "kais_max": 4}
	for feld: String in erwartet:
		assert_int(int(inv[feld])).is_equal(erwartet[feld])
	for roh: Variant in (b["welt"] as Dictionary)["haefen"] as Array:
		assert_int(int((roh as Dictionary)["start_kais"])).is_equal(1)
	assert_array((b["liniennetz"] as Dictionary)["takt_stufen_s"] as Array).is_equal(["86400", "43200", "28800", "21600"])
	assert_int(int((b["liniennetz"] as Dictionary)["linien_max"])).is_equal(12)
	assert_int(int((b["schiffe"] as Dictionary)["flotte_max"])).is_equal(150)
	assert_int(int((b["wirtschaft"] as Dictionary)["startkapital"])).is_equal(10_000_000)
	assert_int(int((b["wirtschaft"] as Dictionary)["skala_geld"])).is_equal(100)


func test_szenario_in_nennt_ladbare_regeldaten() -> void:
	var befund: LadeBefund = _laden(Szenario.szenario_in()[&"regeldaten_pfad"])
	assert_bool(befund.ist_gueltig()).is_true()
	assert_int(befund.investitionen_regeldaten.kais_max()).is_equal(4)
