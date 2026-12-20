## Nachweis Story 016: Die Textdatei `nachweis_texte.json` ist gültig und gleich der Testtabelle `NwTexteFixture` der Unit-Tests.
extends GdUnitTestSuite

const DATEI: String = "res://assets/data/darstellung/nachweis_texte.json"


func test_datei_ist_gueltig() -> void:
	var p: NachweisSatz.TextPruefung = NachweisSatz.pruefen(FileAccess.get_file_as_string(DATEI))
	assert_str(p.fehler).is_empty()
	assert_object(p.satz).is_not_null()


func test_datei_gleicht_testtabelle_schluessel_fuer_schluessel() -> void:
	var datei: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATEI)) as Dictionary
	var tabelle: Dictionary = JSON.parse_string(NwTexteFixture.TABELLE_JSON) as Dictionary
	assert_array(datei.keys()).contains_exactly_in_any_order(tabelle.keys())
	for k: Variant in tabelle:
		assert_str(datei.get(k, "") as String).is_equal(tabelle[k] as String)
