## Prüft Regeldaten von Wirtschaft und Abrechnung (Wirtschaft Story 001, ADR-0004,
## TR-wirtschaft-002; GDD Formulas "Wertebereiche beim Laden", Testvoraussetzung WA0).
extends GdUnitTestSuite

const NAMEN: Array[StringName] = [&"skala_geld", &"erloes_grund", &"erloes_je_sm",
		&"startkapital", &"zins_bp", &"zinsdeckel_pm", &"tilgung_pm", &"rahmen_pm",
		&"perioden_max"]
const WA0: Array[int] = [100, 2000, 50, 10000000, 100, 150, 300, 500, 14]
## Je Wert: knapp unter dem Bereich, knapp darüber (skala_geld: beide Seiten von 100).
const AUSSEN: Array[Array] = [[99, 101], [-1, 100000001], [-1, 1000001],
		[-1, 1000000000001], [-1, 2001], [-1, 1001], [-1, 1001], [-1, 801], [1, 101]]
## Je Wert: untere und obere Grenze.
const GRENZEN: Array[Array] = [[100, 100], [0, 100000000], [0, 1000000],
		[0, 1000000000000], [0, 2000], [0, 1000], [0, 1000], [0, 800], [2, 100]]


func _pruefen(w: Array[int]) -> WirtschaftRegeldaten.Pruefung:
	return WirtschaftRegeldaten.pruefen(w[0], w[1], w[2], w[3], w[4], w[5], w[6], w[7], w[8])


func _mit(index: int, wert: int) -> WirtschaftRegeldaten.Pruefung:
	var w: Array[int] = WA0.duplicate()
	w[index] = wert
	return _pruefen(w)


func _abschnitt() -> Dictionary:
	var d: Dictionary = {}
	for i: int in NAMEN.size():
		d[String(NAMEN[i])] = str(WA0[i])
	return d


# AC-1
func test_wa0_besteht_und_ist_int_lesbar() -> void:
	var p: WirtschaftRegeldaten.Pruefung = _pruefen(WA0)
	assert_bool(p.ok()).is_true()
	assert_array(p.fehler).is_empty()
	var r: WirtschaftRegeldaten = p.regeldaten
	assert_int(r.skala_geld).is_equal(100)
	assert_int(r.erloes_grund).is_equal(2000)
	assert_int(r.erloes_je_sm).is_equal(50)
	assert_int(r.startkapital).is_equal(10000000)
	assert_int(r.zins_bp).is_equal(100)
	assert_int(r.zinsdeckel_pm).is_equal(150)
	assert_int(r.tilgung_pm).is_equal(300)
	assert_int(r.rahmen_pm).is_equal(500)
	assert_int(r.perioden_max).is_equal(14)


# AC-1 über den Abschnitt (Zahlen als Text)
func test_wa0_aus_abschnitt() -> void:
	var p: WirtschaftRegeldaten.Pruefung = WirtschaftRegeldaten.aus_abschnitt(_abschnitt())
	assert_bool(p.ok()).is_true()
	assert_int(p.regeldaten.startkapital).is_equal(10000000)
	assert_int(p.regeldaten.perioden_max).is_equal(14)


# AC-2 und AC-4 (skala_geld)
func test_knapp_ausserhalb_liefert_genau_den_namen() -> void:
	for i: int in NAMEN.size():
		for wert: int in AUSSEN[i]:
			var p: WirtschaftRegeldaten.Pruefung = _mit(i, wert)
			assert_bool(p.ok()).is_false()
			assert_array(p.fehler).contains_exactly([NAMEN[i]])
			assert_object(p.regeldaten).is_null()


# AC-3 Grenzwerte gültig, solange die Summe hält
func test_grenzwerte_sind_gueltig() -> void:
	for i: int in NAMEN.size():
		for wert: int in GRENZEN[i]:
			if i == 2 and wert == 1000000:
				continue # Summe mit WA0-erloes_grund 2000 zu groß; eigener Test unten
			var p: WirtschaftRegeldaten.Pruefung = _mit(i, wert)
			assert_bool(p.ok()).is_true()
			assert_array(p.fehler).is_empty()


func test_grenzen_erloes_grund_und_je_sm_gueltig_bei_haltender_summe() -> void:
	var w: Array[int] = WA0.duplicate()
	w[1] = 100000000
	assert_bool(_pruefen(w).ok()).is_true()
	w[1] = 0
	w[2] = 1000000
	assert_bool(_pruefen(w).ok()).is_true() # 0 + 10^9 liegt genau auf der Grenze
	w[1] = 1
	assert_array(_pruefen(w).fehler).contains_exactly([&"erloes_grund", &"erloes_je_sm"])


# AC-3 Summe
func test_summe_zu_gross_nennt_beide_namen() -> void:
	var w: Array[int] = WA0.duplicate()
	w[1] = 100000000
	w[2] = 1000000
	var p: WirtschaftRegeldaten.Pruefung = _pruefen(w)
	assert_bool(p.ok()).is_false()
	assert_array(p.fehler).contains_exactly([&"erloes_grund", &"erloes_je_sm"])
	assert_object(p.regeldaten).is_null()


func test_mehrere_verstoesse_in_reihenfolge() -> void:
	var w: Array[int] = WA0.duplicate()
	w[0] = 1
	w[4] = 2001
	w[8] = 101
	assert_array(_pruefen(w).fehler).contains_exactly([&"skala_geld", &"zins_bp", &"perioden_max"])


func test_abschnitt_fehlender_oder_nicht_ganzzahliger_wert_ist_fehler() -> void:
	var abschnitt: Dictionary = _abschnitt()
	abschnitt.erase("startkapital")
	abschnitt["zins_bp"] = "1.5"
	var p: WirtschaftRegeldaten.Pruefung = WirtschaftRegeldaten.aus_abschnitt(abschnitt)
	assert_array(p.fehler).contains_exactly([&"startkapital", &"zins_bp"])
	assert_object(p.regeldaten).is_null()


func test_abschnitt_bereichsfehler_wird_gemeldet() -> void:
	var abschnitt: Dictionary = _abschnitt()
	abschnitt["rahmen_pm"] = "801"
	var p: WirtschaftRegeldaten.Pruefung = WirtschaftRegeldaten.aus_abschnitt(abschnitt)
	assert_array(p.fehler).contains_exactly([&"rahmen_pm"])


func test_startkapital_obergrenze_ohne_bitverlust() -> void:
	var abschnitt: Dictionary = _abschnitt()
	abschnitt["startkapital"] = "1000000000000"
	assert_int(WirtschaftRegeldaten.aus_abschnitt(abschnitt).regeldaten.startkapital) \
			.is_equal(1000000000000)
