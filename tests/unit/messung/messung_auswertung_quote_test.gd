## Test-Messung Story 013: Auswertungswerkzeug, Trefferquote und Runden je Build (TR-messung-009 Teil Werkzeug; GDD
## `test-messung.md` Formel `treffer und trefferquote_pm` samt Nebenwerten, Regel 7 Status 3; ADR-0008).
extends GdUnitTestSuite

const ORDNER: String = "res://tests/fixtures/messung/"
const N: int = 14


func _quote(name: String) -> LwmeAuswertung.Quote:
	var m: LwmeAuswertung.Messung = LwmeAuswertung.lesen(FileAccess.get_file_as_string(ORDNER + name))
	assert_object(m).override_failure_message(name).is_not_null()
	return LwmeAuswertung.quote([m])


# --- AC-15 -------------------------------------------------------------------------------------------------------

func test_ac15_a_ohne_bewerteten_satz_keine_daten_ohne_zahl() -> void:
	var q: LwmeAuswertung.Quote = _quote("quote_keine.json")

	assert_bool(q.keine_daten()).is_true()
	assert_int(q.bewertet_n).is_equal(0)
	assert_str(q.als_text()).is_equal("keine Daten")


func test_ac15_b_kaum_wirkung_gegen_plus_2_ist_kein_treffer() -> void:
	var q: LwmeAuswertung.Quote = _quote("quote_kaum.json")

	assert_bool(q.keine_daten()).is_false()
	assert_int(q.quote_pm).is_equal(0)


func test_ac15_c_null_gegen_null_ist_ein_treffer() -> void:
	assert_int(_quote("quote_null_null.json").quote_pm).is_equal(1000)


func test_ac15_d_31_von_40_ergeben_775() -> void:
	var q: LwmeAuswertung.Quote = _quote("quote_40.json")

	assert_int(q.bewertet_n).is_equal(40)
	assert_int(q.treffer_n).is_equal(31)
	assert_int(q.quote_pm).is_equal(775)
	assert_str(q.als_text()).is_equal("775 ‰")


func test_ac15_status_1_und_2_aendern_keine_ausgabe() -> void:
	# Jede Fixture trägt einen Satz mit Status 1 und einen mit Status 2; ohne sie gleiche Werte
	for name: String in ["quote_kaum.json", "quote_null_null.json", "quote_40.json"]:
		var m: LwmeAuswertung.Messung = LwmeAuswertung.lesen(FileAccess.get_file_as_string(ORDNER + name))
		var ohne: LwmeAuswertung.Messung = LwmeAuswertung.lesen(FileAccess.get_file_as_string(ORDNER + name))
		ohne.eingriffe = ohne.eingriffe.filter(func(e: Array) -> bool: return e[2] != 1 and e[2] != 2)
		assert_int(ohne.eingriffe.size()).is_equal(m.eingriffe.size() - 2)

		var a: LwmeAuswertung.Quote = LwmeAuswertung.quote([m])
		var b: LwmeAuswertung.Quote = LwmeAuswertung.quote([ohne])

		assert_array([a.bewertet_n, a.treffer_n, a.quote_pm]).override_failure_message(name) \
				.is_equal([b.bewertet_n, b.treffer_n, b.quote_pm])


# --- AC-16 -------------------------------------------------------------------------------------------------------

func test_ac16_runden_je_build_getrennt() -> void:
	# Arrange
	var m: LwmeAuswertung.Messung = LwmeAuswertung.lesen(FileAccess.get_file_as_string(ORDNER + "runden.json"))

	# Act
	var runden: Dictionary = LwmeAuswertung.runden([m], N)

	# Assert
	assert_array(runden.keys()).is_equal(["0.3.1", "0.4.0"])
	var a: LwmeAuswertung.Runde = runden["0.3.1"]
	assert_array([a.rueckkehr_tage, a.quote.quote_pm, a.quote.gegenrichtung_n, a.quote.stufe_genau_n,
			a.quote.unvollstaendig_n]).is_equal([2, 500, 1, 1, 0])
	var b: LwmeAuswertung.Runde = runden["0.4.0"]
	assert_array([b.rueckkehr_tage, b.quote.quote_pm, b.quote.gegenrichtung_n, b.quote.stufe_genau_n,
			b.quote.unvollstaendig_n]).is_equal([4, 1000, 0, 2, 1])


# --- AC-28 (Teil Werkzeug) ---------------------------------------------------------------------------------------

func test_ac28_status_3_zaehlt_nicht_und_steht_getrennt() -> void:
	var m: LwmeAuswertung.Messung = LwmeAuswertung.lesen(FileAccess.get_file_as_string(ORDNER + "runden.json"))

	var runden: Dictionary = LwmeAuswertung.runden([m], N)

	var a: LwmeAuswertung.Quote = (runden["0.3.1"] as LwmeAuswertung.Runde).quote
	assert_int(a.bewertet_n).is_equal(2)
	assert_int(a.mit_kauf_n).is_equal(1)
	assert_int(a.mit_kauf_treffer_n).is_equal(1)
	var b: LwmeAuswertung.Quote = (runden["0.4.0"] as LwmeAuswertung.Runde).quote
	assert_int(b.bewertet_n).is_equal(3)
	assert_int(b.mit_kauf_n).is_equal(1)
	assert_int(b.mit_kauf_treffer_n).is_equal(0)
