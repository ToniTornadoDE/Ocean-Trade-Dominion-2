## Prüft die Zurück-Geste in [WebPlattform] mit dem Fake der Brücke (web-plattform/006, AC-2; ADR-0009 §5). Den Wächter im
## Skript prüft `plattform_shell_presets_test.gd`, den Browser der Chromium-Lauf (Evidence web-plattform-006).
extends GdUnitTestSuite

var _bruecke: FakePlattformBruecke
var _p: WebPlattform
var _signale: Array[String] = []


func before_test() -> void:
	_signale = []
	_bruecke = FakePlattformBruecke.new()
	_p = WebPlattform.new(_bruecke, func() -> float: return 390.0)
	_p.zurueck_geste.connect(func() -> void: _signale.append("zurueck"))
	_p.lage_geaendert.connect(func(_l: PlattformLage) -> void: _signale.append("lage"))
	_p.texteingabe_beendet.connect(func(_g: StringName) -> void: _signale.append("beendet"))


func test_gemeldete_geste_sendet_genau_ein_zurueck() -> void:
	# Act
	_bruecke.einspeisen(WebPlattform.MELDUNG_ZURUECK, true, -1)
	# Assert
	assert_array(_signale).is_equal(["zurueck"])


func test_jede_geste_sendet_wieder_genau_eines() -> void:
	_bruecke.einspeisen(WebPlattform.MELDUNG_ZURUECK, true, -1)
	_bruecke.einspeisen(WebPlattform.MELDUNG_ZURUECK, true, -1)
	assert_array(_signale).is_equal(["zurueck", "zurueck"])


func test_geste_bei_offenem_feld_beendet_die_eingabe_nicht_und_aendert_die_lage_nicht() -> void:
	# Arrange
	_p.texteingabe_oeffnen(&"name", "", Rect2(0, 0, 100, 40))
	var vorher: PlattformLage = _p.lage()
	# Act: Die Geste hat keinen Feldbezug.
	_bruecke.einspeisen(WebPlattform.MELDUNG_ZURUECK, true, -1)
	# Assert
	assert_array(_signale).is_equal(["zurueck"])
	assert_bool(_p.lage() == vorher).is_true()


func test_ohne_meldung_kommt_keine_geste() -> void:
	_bruecke.einspeisen(WebPlattform.MELDUNG_TASTATUR, 0.0, -1)
	assert_array(_signale).not_contains(["zurueck"])
