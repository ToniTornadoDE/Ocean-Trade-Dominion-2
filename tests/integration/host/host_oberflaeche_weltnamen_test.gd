## EO Story 023 (Befund Web: Hafennamen erscheinen als Schlüssel `hafen.hamburg`): Die Textquelle der Oberfläche
## [method HostOberflaeche.schluessel_als_text], über die auch die Karte Hafennamen auflöst, kennt die Namen der
## Weltdaten aus `welt_namen.json`. Liest echte Dateien, darum unter `tests/integration/`.
extends GdUnitTestSuite

const REGELDATEN: String = "res://assets/data/regeldaten/regeldaten.json"


func test_echte_dateien_loesen_hafennamen_auf() -> void:
	# Arrange
	var a: HostOberflaeche = HostOberflaeche.aus_roh(HostOberflaeche.dateien_lesen())

	# Act
	var texte: Dictionary = a.texte()

	# Assert
	assert_str(a.fehler_pfad).is_empty()
	assert_str(String(texte.get("hafen.hamburg", ""))).is_equal("Hamburg")
	assert_str(String(texte.get("hafen.rotterdam", ""))).is_equal("Rotterdam")
	assert_str(String(texte.get("eo_leiste_welt", ""))).is_not_empty()


func test_jeder_name_key_der_regeldaten_hat_einen_text() -> void:
	# Arrange
	var roh: String = FileAccess.get_file_as_string(REGELDATEN)
	var re: RegEx = RegEx.create_from_string("\"name_key\":\\s*\"([^\"]+)\"")
	var texte: Dictionary = HostOberflaeche.aus_roh(HostOberflaeche.dateien_lesen()).texte()

	# Act
	var fehlend: Array[String] = []
	var gesehen: int = 0
	for m: RegExMatch in re.search_all(roh):
		gesehen += 1
		var s: String = m.get_string(1)
		if String(texte.get(s, "")).is_empty():
			fehlend.append(s)

	# Assert
	assert_int(gesehen).is_greater(0)
	assert_array(fehlend).is_empty()


func test_fehlende_namensdatei_macht_die_werte_ungueltig() -> void:
	# Arrange
	var roh: Dictionary = HostOberflaeche.dateien_lesen()
	roh[HostOberflaeche.PFAD_WELTNAMEN] = ""

	# Act
	var a: HostOberflaeche = HostOberflaeche.aus_roh(roh)

	# Assert
	assert_str(a.fehler_pfad).is_equal(HostOberflaeche.PFAD_WELTNAMEN)
