## Test-Messung Story 011, AC-23 (GDD `test-messung.md` Regel 11): In den Texttabellen der Darstellung tragen nur die
## sieben Schlüssel von „Messung teilen“ das Wort `messung`, und ihre Texte nennen keine Zahl und keine Quote.
extends GdUnitTestSuite

const ORDNER: String = "res://assets/data/darstellung"
const DATEI: String = ORDNER + "/messung_teilen.json"
const ERLAUBT: Array[String] = ["menue.messung_teilen", "menue.messung_teilen.untertitel", "messung.sheet.titel",
		"messung.sheet.satz", "messung.kopieren", "messung.datei_teilen", "messung.kopiert"]


func test_ac23_nur_die_sieben_schluessel_enthalten_messung() -> void:
	var funde: Array[String] = []
	var dateien: int = 0
	for name: String in DirAccess.get_files_at(ORDNER):
		if name.ends_with(".json"):
			dateien += 1
			_sammeln(JSON.parse_string(FileAccess.get_file_as_string(ORDNER + "/" + name)), funde)

	assert_int(dateien).is_greater(1)
	assert_array(funde).contains_exactly_in_any_order(ERLAUBT)


# Gegenprobe: Der Scan findet einen verbotenen Schlüssel auch in der Tiefe und in anderer Schreibweise.
func test_der_scan_findet_einen_versteckten_schluessel() -> void:
	var funde: Array[String] = []

	_sammeln({"a": [{"tage_Messung": "x"}], "b": "Messung"}, funde)

	assert_array(funde).contains_exactly(["tage_Messung"])


func test_ac23_die_texte_nennen_keine_zahl_und_keine_quote() -> void:
	var tabelle: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	assert_bool(tabelle is Dictionary).is_true()
	if not (tabelle is Dictionary):
		return
	var verboten: RegEx = RegEx.create_from_string("(?i)[0-9%{]|quote|serie|prozent")
	for k: String in ERLAUBT + ["zwischenablage"]:
		assert_bool((tabelle as Dictionary).has(k)).is_true()
		assert_object(verboten.search(str(tabelle.get(k, "")))).override_failure_message("Text zu %s" % k).is_null()


# Wortlaute aus GDD UI Requirements
func test_die_datei_ist_gueltig_und_traegt_die_wortlaute_des_gdd() -> void:
	var t: MessungTeilenWerte = MessungTeilenWerte.aus_text(FileAccess.get_file_as_string(DATEI))

	assert_object(t).is_not_null()
	assert_str(t.menue_titel).is_equal("Messung teilen")
	assert_str(t.menue_untertitel).is_equal("Für die Testauswertung")
	assert_str(t.sheet_titel).is_equal("Messung teilen")
	assert_str(t.sheet_satz).is_equal(
			"Für die Testauswertung. Enthält Besuchszeiten und Prognose-Vergleiche, keinen Spielstand.")
	assert_str(t.kopieren).is_equal("Als Text kopieren")
	assert_str(t.datei_teilen).is_equal("Datei teilen")
	assert_str(t.kopiert).is_equal("Kopiert")


func test_ein_fehlender_oder_leerer_text_macht_die_tabelle_ungueltig() -> void:
	var voll: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	assert_object(MessungTeilenWerte.aus_text(JSON.stringify(voll))).is_not_null()

	for k: String in ERLAUBT:
		var ohne: Dictionary = voll.duplicate()
		ohne.erase(k)
		assert_object(MessungTeilenWerte.aus_text(JSON.stringify(ohne))).is_null()
		ohne[k] = ""
		assert_object(MessungTeilenWerte.aus_text(JSON.stringify(ohne))).is_null()
	assert_object(MessungTeilenWerte.aus_text("[]")).is_null()


func test_ungueltige_masse_und_farben_machen_die_datei_ungueltig() -> void:
	var voll: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	for paar: Array in [["untertitel_groesse", 0], ["vorschau_zeilen", 1.5], ["vorschau_zeichen", "6"],
			["vorschau_schrift", -1], ["vorschau_rand", 0], ["untertitel_farbe", "x"], ["vorschau_grund", 3]]:
		var d: Dictionary = voll.duplicate()
		d[paar[0]] = paar[1]
		assert_object(MessungTeilenWerte.aus_text(JSON.stringify(d))).override_failure_message(str(paar)).is_null()


func _sammeln(wert: Variant, funde: Array[String]) -> void:
	if wert is Dictionary:
		for k: Variant in wert:
			if str(k).to_lower().contains("messung"):
				funde.append(str(k))
			_sammeln(wert[k], funde)
	elif wert is Array:
		for w: Variant in wert:
			_sammeln(w, funde)
