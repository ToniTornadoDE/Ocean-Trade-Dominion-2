## Prüft die Textdatei des Gründungsblatts gegen die echten Dateien (Reederei-Identität Story 008; Weltdaten Regel 7).
## Datei-I/O, deshalb unter `tests/integration/`.
extends GdUnitTestSuite


func test_die_datei_ist_gueltig_und_kennt_jede_hausfarbe_und_hamburg() -> void:
	var texte: GruendungsblattTexte = GruendungsblattTexte.laden()
	assert_object(texte).is_not_null()
	var protokoll: Array[Verstoss] = []
	var leser: HausfarbenLeser = HausfarbenLeser.aus_text(FileAccess.get_file_as_string(
			"res://assets/data/darstellung/hausfarben.json"), protokoll)
	var schluessel: Array = (JSON.parse_string(FileAccess.get_file_as_string(
			"res://assets/data/darstellung/hausfarben.json")) as Dictionary)["hausfarben"].keys()
	assert_int(schluessel.size()).is_equal(7)
	for k: String in schluessel:
		assert_str(texte.text(StringName(GruendungsblattTexte.FARBE_VORSATZ + k))).is_not_empty()
		assert_str(leser.hex(StringName(k))).is_not_empty()
	assert_str(texte.text(&"hafen.hamburg")).is_equal("Hamburg")


func test_fehlender_pflichtschluessel_ergibt_null() -> void:
	assert_object(GruendungsblattTexte.aus_text("{}")).is_null()
	assert_object(GruendungsblattTexte.aus_text("[]")).is_null()


func test_pruefung_nennt_den_grund() -> void:
	assert_str(GruendungsblattTexte.pruefen("kein json").fehler).is_equal("kein_json")
	assert_str(GruendungsblattTexte.pruefen('{"identitaet.titel": 3}').fehler).is_equal("kein_text")
	assert_str(GruendungsblattTexte.pruefen("{}").fehler).starts_with("fehlt:")
	assert_str(GruendungsblattTexte.pruefen(FileAccess.get_file_as_string(GruendungsblattTexte.DATEI)).fehler).is_equal("")
