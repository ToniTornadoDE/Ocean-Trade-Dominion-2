## Unit-Tests für [SpielstandSheetsWerte] (EO Story 032): strenges Lesen, Zahl und Zeit als Text.
extends GdUnitTestSuite

const SCHLUESSEL: Array[String] = ["zurueck", "stand", "spielzeit", "gesichert", "zeichen", "export_datei", "export_datei_unterzeile",
		"export_text", "export_text_unterzeile", "export_roh", "export_roh_grund", "export_als_datei", "export_kopiert",
		"export_gescheitert", "import_gescheitert", "wird_importiert",
		"import_datei_unterzeile", "import_text_unterzeile", "text_hinweis", "pruefen", "wird_geprueft",
		"wird_ersetzt", "wird_angelegt"]


func test_gueltige_daten_werden_gelesen() -> void:
	var w: SpielstandSheetsWerte = SpielstandSheetsWerte.aus_text(JSON.stringify(_daten()))

	assert_object(w).is_not_null()
	assert_int(w.feld_h).is_equal(96)
	assert_str(w.zahl(1336)).is_equal("1.336")
	assert_str(w.zahl(12)).is_equal("12")


func test_zeit_rechnet_zeitzone_ein() -> void:
	var w: SpielstandSheetsWerte = SpielstandSheetsWerte.aus_text(JSON.stringify(_daten()))

	assert_str(w.zeit(0, 0)).is_equal("01.01. 00:00")
	assert_str(w.zeit(0, 90)).is_equal("01.01. 01:30")


func test_fehlendes_oder_ungueltiges_feld_liefert_null() -> void:
	for feld: String in ["texte", "feld_h", "schrift_leise", "tausender_trenner"]:
		var d: Dictionary = _daten()
		d.erase(feld)
		assert_object(SpielstandSheetsWerte.aus_text(JSON.stringify(d))).is_null()
	var leer: Dictionary = _daten()
	leer["texte"]["pruefen"] = ""
	assert_object(SpielstandSheetsWerte.aus_text(JSON.stringify(leer))).is_null()
	var bruch: Dictionary = _daten()
	bruch["feld_h"] = 1.5
	assert_object(SpielstandSheetsWerte.aus_text(JSON.stringify(bruch))).is_null()


func _daten() -> Dictionary:
	var texte: Dictionary = {"zeit": "{tag}.{monat}. {stunde}:{minute}"}
	for k: String in SCHLUESSEL:
		texte[k] = k
	return {"texte": texte, "tausender_trenner": ".", "feld_h": 96, "feld_schrift": 13, "vorschau_zeichen": 200,
			"schrift_leise": "#C8C0B0", "umriss": 2, "kerbe_b": 16, "kerbe_h": 10}
