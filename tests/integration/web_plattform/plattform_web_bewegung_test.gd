## Prüft den Systemwert der reduzierten Bewegung in [WebPlattform] mit dem Fake der Brücke (web-plattform/007, AC-1;
## ADR-0009 §7). Das Lesen von `prefers-reduced-motion` im Skript prüft `plattform_shell_presets_test.gd`, den Browser der
## Chromium-Lauf (Evidence web-plattform-007).
extends GdUnitTestSuite

var _bruecke: FakePlattformBruecke
var _p: WebPlattform
var _lagen: Array[PlattformLage] = []


func before_test() -> void:
	_lagen = []
	_bruecke = FakePlattformBruecke.new()
	_p = WebPlattform.new(_bruecke, func() -> float: return 390.0)
	_p.lage_geaendert.connect(func(l: PlattformLage) -> void: _lagen.append(l))


func test_vorgabe_ist_keine_reduzierte_bewegung() -> void:
	assert_bool(_p.lage().reduzierte_bewegung_system).is_false()


func test_meldung_wahr_setzt_den_wert_und_sendet_einmal() -> void:
	# Act
	_bruecke.einspeisen(WebPlattform.MELDUNG_BEWEGUNG, true, -1)
	# Assert
	assert_int(_lagen.size()).is_equal(1)
	assert_bool(_p.lage().reduzierte_bewegung_system).is_true()


func test_gleicher_wert_sendet_nichts() -> void:
	_bruecke.einspeisen(WebPlattform.MELDUNG_BEWEGUNG, false, -1)
	_bruecke.einspeisen(WebPlattform.MELDUNG_BEWEGUNG, true, -1)
	_bruecke.einspeisen(WebPlattform.MELDUNG_BEWEGUNG, true, -1)
	assert_int(_lagen.size()).is_equal(1)


func test_umschalten_sendet_je_wechsel_genau_eines() -> void:
	_bruecke.einspeisen(WebPlattform.MELDUNG_BEWEGUNG, true, -1)
	_bruecke.einspeisen(WebPlattform.MELDUNG_BEWEGUNG, false, -1)
	assert_int(_lagen.size()).is_equal(2)
	assert_bool(_p.lage().reduzierte_bewegung_system).is_false()


func test_wert_ohne_bool_wird_verworfen() -> void:
	_bruecke.einspeisen(WebPlattform.MELDUNG_BEWEGUNG, "reduce", -1)
	_bruecke.einspeisen(WebPlattform.MELDUNG_BEWEGUNG, 1, -1)
	assert_array(_lagen).is_empty()


func test_uebrige_felder_bleiben_unveraendert() -> void:
	_bruecke.einspeisen(WebPlattform.MELDUNG_TASTATUR, 300.0, -1)
	_bruecke.einspeisen(WebPlattform.MELDUNG_BEWEGUNG, true, -1)
	assert_float(_p.lage().tastatur_hoehe).is_equal(300.0)
	assert_bool(_p.lage().querformat).is_false()
