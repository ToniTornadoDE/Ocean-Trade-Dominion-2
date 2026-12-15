## Prüft `WeltLeser.betriebskosten_tag` mit den echten Regeldaten (Weltdaten Story 028, AC-1 bis AC-3).
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"


## Liest den Abschnitt `welt` der echten Regeldaten als Leser.
func _echter_leser() -> WeltLeser:
	var gelesen: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGELDATEN_PFAD))
	var wurzel: Dictionary = gelesen as Dictionary
	return WeltLeser.aus_abschnitt(wurzel.get("welt", {}) as Dictionary)


# AC-1
func test_jede_klasse_liefert_ihren_wert_aus_den_regeldaten() -> void:
	var leser: WeltLeser = _echter_leser()
	assert_int(leser.klassen().size()).is_greater(0)
	for klasse: int in leser.klassen():
		assert_int(leser.betriebskosten_tag(klasse)).is_equal(leser.feld(WeltLeser.ART_KLASSE, klasse, &"betriebskosten_tag"))
		assert_int(leser.betriebskosten_tag(klasse)).is_greater(0)


# AC-2
func test_unbekannte_klasse_meldet_benannten_fehler_ohne_standardwert() -> void:
	var leser: WeltLeser = _echter_leser()
	var port: FehlerPort = FehlerPort.new()
	assert_int(leser.betriebskosten_tag(999, port)).is_equal(0)
	assert_str(String(port.erste_art())).is_equal("klasse_unbekannt")
	assert_int(port.erster_schluessel()).is_equal(999)


# AC-1: eine bekannte Klasse meldet nichts
func test_bekannte_klasse_meldet_keinen_fehler() -> void:
	var leser: WeltLeser = _echter_leser()
	var port: FehlerPort = FehlerPort.new()
	leser.betriebskosten_tag(1, port)
	assert_str(String(port.erste_art())).is_equal("")


# AC-3: Werte gleich denen des Fixtures W1 (wirtschaft/014), sonst begründete Abweichung
func test_werte_gleich_fixture_w1() -> void:
	var leser: WeltLeser = _echter_leser()
	var w1: WeltdatenW1 = WeltdatenW1.new()
	for klasse: int in [1, 2]:
		assert_int(leser.betriebskosten_tag(klasse)).is_equal(w1.betriebskosten_tag(klasse))
