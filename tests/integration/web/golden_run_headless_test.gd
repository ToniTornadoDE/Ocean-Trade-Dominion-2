## Golden-Run, Headless-Referenz (Story simulationskern/043, AC-49 und AC-50; ADR-0008 §5).
## Chrome und Safari belegen dieselbe Rechnung ueber die Szene tests/web/golden_run_szene.tscn;
## ihre Ergebnisse stehen als Ergebnis-JSON in production/qa/evidence/. Hier laeuft nur die
## Headless-Seite: Bitgleichheit der Sonden, Wiederholbarkeit je Seed, E und Zaehler gleich 0 und
## die Form des Ergebnis-JSON.
extends GdUnitTestSuite

const SCHEMA: String = "res://tests/integration/web/golden_run_ergebnis.schema.json"


func test_sonde_breite_64_bit_ist_exakt() -> void:
	# AC-49: 2^62 + (2^62 - 1) = 2^63 - 1 ohne Ueberlauf.
	var sonden: Dictionary = GoldenRun.sonden()
	assert_str(sonden["breite_64"] as String).is_equal("9223372036854775807")


func test_sonde_murmur3_vektoren_stimmen() -> void:
	var sonden: Dictionary = GoldenRun.sonden()
	assert_bool(sonden["murmur3_alle_gleich"] as bool).is_true()
	assert_int((sonden["murmur3_vektoren"] as Array).size()).is_greater(0)


func test_sonde_bereichsgrenzen_liegen_fest() -> void:
	var grenzen: Array = GoldenRun.sonden()["grenzen"] as Array
	assert_array(grenzen).contains_exactly(["0", "4294967295", "9223372036854775807", "-9223372036854775808"])


func test_drei_seeds_sind_fest() -> void:
	assert_array(GoldenRun.seeds()).contains_exactly([1, 20261213, 4294967295])


func test_lauf_je_seed_ist_wiederholbar_mit_e_null() -> void:
	# AC-50 (headless): gleiche Pruefsumme bei gleichem Seed in zwei frischen Aufbauten, E = 0.
	for welt_seed: int in GoldenRun.seeds():
		var a: Dictionary = GoldenRun.lauf(welt_seed)
		var b: Dictionary = GoldenRun.lauf(welt_seed)
		assert_str(a["pruefsumme"] as String).is_equal(b["pruefsumme"] as String)
		assert_str(a["pruefsumme"] as String).is_not_empty()
		assert_str(a["e"] as String).is_equal("0")
		for name: String in (a["system_zaehler"] as Dictionary).keys():
			assert_str((a["system_zaehler"] as Dictionary)[name] as String).is_equal("0")


func test_system_zaehler_nennt_jedes_system_der_ordnung() -> void:
	# ADR-0008 §5: der Lauf meldet jeden System-Zaehler. Ein leeres Dictionary waere eine leere Pruefung.
	var zaehler: Dictionary = GoldenRun.lauf(1)["system_zaehler"] as Dictionary
	assert_int(zaehler.size()).is_equal(Kern.SYSTEMORDNUNG.size())
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		assert_bool(zaehler.has(str(schluessel))).is_true()
		assert_str(zaehler[str(schluessel)] as String).is_equal("0")


func test_seed_erreicht_den_lauf_und_aendert_die_pruefsumme() -> void:
	# AC-50: drei Seeds mit gleicher Summe waeren kein Beleg; der Seed muss die Rechnung erreichen.
	var summen: Array[String] = []
	for welt_seed: int in GoldenRun.seeds():
		var summe: String = GoldenRun.lauf(welt_seed)["pruefsumme"] as String
		assert_bool(summen.has(summe)).is_false()
		summen.append(summe)


func test_lauf_rechnet_wirklich_und_log_wirkt() -> void:
	# Ein Lauf, der nichts rechnet, waere trivial gleich: das Log und die Termine muessen laufen.
	var a: Dictionary = GoldenRun.lauf(1)
	assert_int(a["spielzeit_s"] as int).is_greater(86500)
	assert_int(a["angenommen"] as int).is_equal(4)


func test_ergebnis_json_traegt_pruefsumme_als_text() -> void:
	var ergebnis: Dictionary = GoldenRun.ergebnis(&"headless")
	var text: String = JSON.stringify(ergebnis)
	var zurueck: Dictionary = JSON.parse_string(text) as Dictionary
	_gegen_schema(zurueck)
	for lauf: Variant in zurueck["laeufe"] as Array:
		assert_int(typeof((lauf as Dictionary)["pruefsumme"])).is_equal(TYPE_STRING)
	assert_int((zurueck["laeufe"] as Array).size()).is_equal(3)


# Prueft Pflichtfelder und Typen nach dem Schema (kein voller Schema-Prueffer in Godot).
func _gegen_schema(wert: Dictionary) -> void:
	var schema: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SCHEMA)) as Dictionary
	for feld: String in schema["required"] as Array:
		assert_bool(wert.has(feld)).is_true()
	var lauf_schema: Dictionary = ((schema["properties"] as Dictionary)["laeufe"] as Dictionary)["items"] as Dictionary
	for lauf: Variant in wert["laeufe"] as Array:
		for feld: String in lauf_schema["required"] as Array:
			assert_bool((lauf as Dictionary).has(feld)).is_true()
