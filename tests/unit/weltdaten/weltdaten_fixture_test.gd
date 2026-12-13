## Prüft die Fixture `M` (welt_mini): Aufbau, verwürfelte Variante, unabhängige Kopien
## (Weltdaten Story 002, GDD Acceptance Criteria Fixtures).
extends GdUnitTestSuite

const LISTEN: Array[String] = ["regionen", "haefen", "distanzen", "schiffsklassen"]


func _parse(text: String) -> Dictionary:
	var json: JSON = JSON.new()
	assert_int(json.parse(text)).is_equal(OK)
	return json.data as Dictionary


## Normalisiert wie ADR-0004 Abschnitt 3: Zahlen-Strings werden Ganzzahlen, Texte bleiben,
## Listen werden nach dem kanonischen Text des Eintrags sortiert.
func _normalisiert(wert: Variant) -> Variant:
	if wert is Dictionary:
		var d: Dictionary = wert
		var out: Dictionary = {}
		for k: Variant in d.keys():
			out[k] = _normalisiert(d[k])
		return out
	if wert is Array:
		var liste: Array = []
		for e: Variant in wert:
			liste.append(_normalisiert(e))
		liste.sort_custom(func(a: Variant, b: Variant) -> bool: return JSON.stringify(a, "", true) < JSON.stringify(b, "", true))
		return liste
	if wert is String:
		var r: GanzzahlErgebnis = Ganzzahl.lesen(wert)
		if r.ok:
			return r.wert
	return wert


func _ids(liste: Array, schluessel: String) -> Array[int]:
	var out: Array[int] = []
	for e: Variant in liste:
		out.append(int((e as Dictionary)[schluessel]))
	return out


# AC 1
func test_zaehlung_regionen_haefen_distanzen_klassen() -> void:
	var m: Dictionary = _parse(WeltMini.roh())
	assert_int((m["regionen"] as Array).size()).is_equal(2)
	assert_int((m["haefen"] as Array).size()).is_equal(4)
	assert_int((m["distanzen"] as Array).size()).is_equal(6)
	assert_int((m["schiffsklassen"] as Array).size()).is_equal(2)


# AC 1
func test_haefen_gehoeren_zu_den_richtigen_regionen() -> void:
	var m: Dictionary = _parse(WeltMini.roh())
	var region: Dictionary = {}
	for h: Variant in m["haefen"]:
		var e: Dictionary = h
		region[int(e["id"])] = int(e["region_id"])
	assert_dict(region).is_equal({1: 1, 2: 1, 3: 2, 4: 2})
	assert_array(_ids(m["regionen"], "id")).is_equal([1, 2])


# AC 1
func test_distanzzeilen_je_paar_mit_werten_60_80_100() -> void:
	var m: Dictionary = _parse(WeltMini.roh())
	var ist: Dictionary = {}
	for z: Variant in m["distanzen"]:
		var e: Dictionary = z
		ist["%s-%s" % [e["hafen_a"], e["hafen_b"]]] = int(e["distanz"])
	var soll: Dictionary = {"1-2": 60, "1-3": 80, "1-4": 100, "2-3": 100, "2-4": 80, "3-4": 60}
	assert_dict(ist).is_equal(soll)


# AC 1
func test_alle_zahlen_sind_strings_und_lesbar() -> void:
	var m: Dictionary = _parse(WeltMini.roh())
	assert_bool(Ganzzahl.lesen(m["regeldaten_version"]).ok).is_true()
	for liste: String in LISTEN:
		for eintrag: Variant in m[liste]:
			var e: Dictionary = eintrag
			var felder: Dictionary = WeltSchema.EINTRAEGE[_eintragsart(liste)]
			assert_array(e.keys()).contains_exactly_in_any_order(felder.keys().map(func(k: Variant) -> String: return String(k)))
			for f: Variant in felder.keys():
				var def: Dictionary = felder[f]
				var art: StringName = def[WeltSchema.ART]
				var w: Variant = e[String(f)]
				assert_int(typeof(w)).is_equal(TYPE_STRING)
				if art == WeltSchema.ART_TEXTSCHLUESSEL:
					continue
				assert_bool(Ganzzahl.lesen(w).ok).is_true()


func _eintragsart(liste: String) -> StringName:
	match liste:
		"regionen":
			return &"region"
		"haefen":
			return &"hafen"
		"distanzen":
			return &"distanz"
	return &"schiffsklasse"


# AC 1
func test_werte_liegen_in_den_schema_bereichen() -> void:
	var m: Dictionary = _parse(WeltMini.roh())
	for liste: String in LISTEN:
		var felder: Dictionary = WeltSchema.EINTRAEGE[_eintragsart(liste)]
		for eintrag: Variant in m[liste]:
			for f: Variant in felder.keys():
				var def: Dictionary = felder[f]
				if def.has(WeltSchema.MIN):
					var w: int = Ganzzahl.lesen((eintrag as Dictionary)[String(f)]).wert
					assert_int(w).is_between(def[WeltSchema.MIN], def[WeltSchema.MAX])


# AC 1
func test_geldfelder_sind_platzhalter() -> void:
	var m: Dictionary = _parse(WeltMini.roh())
	for k: Variant in m["schiffsklassen"]:
		var e: Dictionary = k
		assert_str(e["kaufpreis"]).is_equal(WeltMini.GELD_PLATZHALTER)
		assert_str(e["betriebskosten_tag"]).is_equal(WeltMini.GELD_PLATZHALTER)


# AC 2
func test_verwuerfelte_variante_hat_andere_reihenfolge() -> void:
	var a: Dictionary = _parse(WeltMini.roh())
	var b: Dictionary = _parse(WeltMini.roh_verwuerfelt())
	assert_str(WeltMini.roh()).is_not_equal(WeltMini.roh_verwuerfelt())
	for liste: String in LISTEN:
		assert_array(b[liste]).is_not_equal(a[liste])
		assert_int((b[liste] as Array).size()).is_equal((a[liste] as Array).size())


# AC 2
func test_beide_varianten_normalisiert_gleich() -> void:
	var a: Variant = _normalisiert(_parse(WeltMini.roh()))
	var b: Variant = _normalisiert(_parse(WeltMini.roh_verwuerfelt()))
	assert_dict(b as Dictionary).is_equal(a as Dictionary)


# AC 3
func test_daten_kopien_sind_unabhaengig() -> void:
	var erste: Dictionary = WeltMini.daten()
	(erste["haefen"] as Array)[0]["name_key"] = "geaendert"
	(erste["distanzen"] as Array).clear()
	var zweite: Dictionary = WeltMini.daten()
	assert_str((zweite["haefen"] as Array)[0]["name_key"]).is_equal("hafen.mini_1")
	assert_int((zweite["distanzen"] as Array).size()).is_equal(6)


# AC 3
func test_verwuerfelte_kopien_sind_unabhaengig() -> void:
	var erste: Dictionary = WeltMini.daten_verwuerfelt()
	(erste["regionen"] as Array)[0]["name_key"] = "geaendert"
	var zweite: Dictionary = WeltMini.daten_verwuerfelt()
	assert_str((zweite["regionen"] as Array)[0]["name_key"]).is_not_equal("geaendert")
	assert_str((WeltMini.daten()["regionen"] as Array)[0]["name_key"]).is_equal("region.mini_a")


# AC 3
func test_roh_aufrufe_sind_gleich_und_unveraendert_nach_aenderung() -> void:
	var vorher: String = WeltMini.roh()
	var d: Dictionary = WeltMini.daten()
	d["regeldaten_version"] = "9"
	assert_str(WeltMini.roh()).is_equal(vorher)
