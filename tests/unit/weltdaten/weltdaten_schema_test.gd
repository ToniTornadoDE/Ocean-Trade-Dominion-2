## Prüft das Schema der Regeldaten (Weltdaten Story 006, ADR-0004 Abschnitt 1, GDD Regeln 1 und 15, AC-20).
extends GdUnitTestSuite

## Erwartete Feldliste je Eintrag, genau die Zeilen der Art Regeldaten und Kopf aus der GDD-Feldtabelle.
const ERWARTET: Dictionary = {
	&"welt": [&"regeldaten_version", &"abdruck"],
	&"region": [&"id", &"name_key"],
	&"hafen": [&"id", &"name_key", &"region_id", &"start_kais"],
	&"distanz": [&"hafen_a", &"hafen_b", &"distanz"],
	&"schiffsklasse": [&"id", &"name_key", &"kapazitaet", &"geschwindigkeit", &"kaufpreis", &"betriebskosten_tag"],
}

const VERBOTEN: Array[StringName] = [
	&"karte_x", &"karte_y", &"namen_seite", &"boegen", &"kuestenlinien", &"kuestenlinie",
	&"wegpunkt", &"wegpunkte", &"besitz", &"besitzer", &"erschlossen", &"karte",
]


func _feldnamen(eintrag: StringName) -> Array[StringName]:
	var namen: Array[StringName] = []
	var felder: Dictionary = WeltSchema.EINTRAEGE[eintrag]
	for k: Variant in felder.keys():
		namen.append(k as StringName)
	return namen


# AC 1
func test_eintraege_entsprechen_der_feldtabelle() -> void:
	var eintraege: Array = WeltSchema.EINTRAEGE.keys()
	eintraege.sort()
	var erwartet: Array = ERWARTET.keys()
	erwartet.sort()
	assert_array(eintraege).is_equal(erwartet)


# AC 1
func test_feldliste_je_eintrag_genau() -> void:
	for eintrag: StringName in ERWARTET.keys():
		var ist: Array = _feldnamen(eintrag)
		var soll: Array = ERWARTET[eintrag]
		ist.sort()
		soll = soll.duplicate()
		soll.sort()
		assert_array(ist).override_failure_message("Felder von %s" % eintrag).is_equal(soll)


# AC 2
func test_keine_verbotenen_felder() -> void:
	for eintrag: StringName in WeltSchema.EINTRAEGE.keys():
		for f: StringName in _feldnamen(eintrag):
			assert_bool(VERBOTEN.has(f)).override_failure_message("verboten: %s.%s" % [eintrag, f]).is_false()
			assert_bool(f.begins_with("karte") or f.begins_with("besitz") or f.begins_with("wegpunkt")).is_false()
	assert_bool(WeltSchema.EINTRAEGE.has(&"darstellung")).is_false()


# AC 3
func test_zahlenbereiche_aus_der_tabelle() -> void:
	var soll: Dictionary = {
		[&"distanz", &"distanz"]: [30, 1000, 1, "sm"],
		[&"schiffsklasse", &"kapazitaet"]: [20, 2000, 1, "TEU"],
		[&"schiffsklasse", &"geschwindigkeit"]: [300, 3000, 100, "Knoten"],
		[&"hafen", &"start_kais"]: [1, 4, 1, "Anzahl"],
	}
	for k: Array in soll.keys():
		var feld: Dictionary = WeltSchema.EINTRAEGE[k[0]][k[1]]
		var w: Array = soll[k]
		assert_int(feld[WeltSchema.MIN]).is_equal(w[0])
		assert_int(feld[WeltSchema.MAX]).is_equal(w[1])
		assert_int(feld[WeltSchema.SKALA]).is_equal(w[2])
		assert_str(feld[WeltSchema.EINHEIT]).is_equal(w[3])


# AC 3
func test_geldfelder_ohne_zahl_mit_verweis_auf_wirtschaft() -> void:
	for f: StringName in [&"kaufpreis", &"betriebskosten_tag"]:
		var feld: Dictionary = WeltSchema.EINTRAEGE[&"schiffsklasse"][f]
		assert_bool(feld.has(WeltSchema.MIN)).is_false()
		assert_bool(feld.has(WeltSchema.MAX)).is_false()
		assert_bool(feld.has(WeltSchema.SKALA)).is_false()
		assert_str(feld[WeltSchema.FESTGELEGT_VON]).is_equal(WeltSchema.WIRTSCHAFT_ABRECHNUNG)
		assert_str(feld[WeltSchema.ART]).is_equal(WeltSchema.ART_GELD)


# AC 3: nur Zahlenfelder mit Bereich tragen min und max, und min <= max
func test_bereiche_sind_stimmig() -> void:
	for eintrag: StringName in WeltSchema.EINTRAEGE.keys():
		for f: StringName in _feldnamen(eintrag):
			var feld: Dictionary = WeltSchema.EINTRAEGE[eintrag][f]
			assert_bool(feld.has(WeltSchema.ART)).is_true()
			assert_bool(feld.has(WeltSchema.MIN)).is_equal(feld.has(WeltSchema.MAX))
			if feld.has(WeltSchema.MIN):
				assert_bool(int(feld[WeltSchema.MIN]) <= int(feld[WeltSchema.MAX])).is_true()
