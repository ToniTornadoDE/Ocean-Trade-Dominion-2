## Prüft Regeldaten von Schiffe und Reisen (Schiffe und Reisen Story 001, ADR-0004, TR-schiffe-011;
## GDD Tuning Knobs, Testvoraussetzung S1).
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/schiffe/regeldaten_s1.json"

const NAMEN: Array[StringName] = [&"zeit_faktor_pm", &"grund_s", &"je_teu_s",
		&"fuell_plan_pm", &"flotte_max", &"anteil_schiffe_pm"]
const S1: Array[int] = [500, 1200, 6, 500, 150, 700]
## Je Wert: knapp unter dem Bereich, knapp darüber.
const AUSSEN: Array[Array] = [[199, 1001], [599, 3601], [1, 21], [299, 1001], [0, 268], [499, 901]]
## Je Wert: untere und obere Grenze.
const GRENZEN: Array[Array] = [[200, 1000], [600, 3600], [2, 20], [300, 1000], [1, 267], [500, 900]]


func _mit(index: int, wert: int) -> SchiffeRegeldaten.Pruefung:
	var w: Array[int] = S1.duplicate()
	w[index] = wert
	return SchiffeRegeldaten.pruefen(w[0], w[1], w[2], w[3], w[4], w[5])


func test_s1_besteht_und_ist_int_lesbar() -> void:
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.pruefen(500, 1200, 6, 500, 150, 700)
	assert_bool(p.ok()).is_true()
	assert_array(p.fehler).is_empty()
	var r: SchiffeRegeldaten = p.regeldaten
	assert_int(r.zeit_faktor_pm).is_equal(500)
	assert_int(r.grund_s).is_equal(1200)
	assert_int(r.je_teu_s).is_equal(6)
	assert_int(r.fuell_plan_pm).is_equal(500)
	assert_int(r.flotte_max).is_equal(150)
	assert_int(r.anteil_schiffe_pm).is_equal(700)


func test_s1_aus_fixture_abschnitt() -> void:
	var abschnitt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE)) as Dictionary
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.aus_abschnitt(abschnitt)
	assert_bool(p.ok()).is_true()
	assert_int(p.regeldaten.flotte_max).is_equal(150)
	assert_int(p.regeldaten.anteil_schiffe_pm).is_equal(700)


func test_knapp_ausserhalb_liefert_genau_den_namen() -> void:
	for i: int in NAMEN.size():
		for wert: int in AUSSEN[i]:
			var p: SchiffeRegeldaten.Pruefung = _mit(i, wert)
			assert_bool(p.ok()).is_false()
			assert_array(p.fehler).contains_exactly([NAMEN[i]])
			assert_object(p.regeldaten).is_null()


func test_grenzwerte_sind_gueltig() -> void:
	for i: int in NAMEN.size():
		for wert: int in GRENZEN[i]:
			var p: SchiffeRegeldaten.Pruefung = _mit(i, wert)
			assert_bool(p.ok()).is_true()
			assert_array(p.fehler).is_empty()


func test_mehrere_verstoesse_in_reihenfolge() -> void:
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.pruefen(199, 1200, 21, 500, 0, 700)
	assert_array(p.fehler).contains_exactly([&"zeit_faktor_pm", &"je_teu_s", &"flotte_max"])


func test_abschnitt_fehlender_oder_nicht_ganzzahliger_wert_ist_fehler() -> void:
	var abschnitt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE)) as Dictionary
	abschnitt.erase("grund_s")
	abschnitt["je_teu_s"] = "6.5"
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.aus_abschnitt(abschnitt)
	assert_array(p.fehler).contains_exactly([&"grund_s", &"je_teu_s"])
	assert_object(p.regeldaten).is_null()


func test_abschnitt_bereichsfehler_wird_gemeldet() -> void:
	var abschnitt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE)) as Dictionary
	abschnitt["flotte_max"] = "268"
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.aus_abschnitt(abschnitt)
	assert_array(p.fehler).contains_exactly([&"flotte_max"])
