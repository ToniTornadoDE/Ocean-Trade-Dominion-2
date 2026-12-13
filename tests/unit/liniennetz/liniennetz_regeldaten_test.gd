## Prüft LiniennetzRegeldaten (Liniennetz Story 001, AC-78, TR-liniennetz-010).
extends GdUnitTestSuite

const R1_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/regeldaten_r1.json"


func _stufen() -> Array[int]:
	return [86400, 43200, 28800, 21600]


func _pruefen(stufen: Array[int] = _stufen(), haefen: int = 4, linien: int = 12, fenster: int = 6,
		schwelle: int = 250) -> LiniennetzRegeldaten.Pruefung:
	return LiniennetzRegeldaten.pruefen(stufen, haefen, linien, fenster, schwelle)


func _fehler(p: LiniennetzRegeldaten.Pruefung) -> Array[StringName]:
	return p.fehler


func test_r1_aus_fixture_besteht() -> void:
	var wurzel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R1_PFAD))
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(wurzel["liniennetz"])
	assert_array(_fehler(p)).is_empty()
	assert_bool(p.ok()).is_true()
	assert_array(p.regeldaten.takt_stufen_s()).is_equal([86400, 43200, 28800, 21600])
	assert_int(p.regeldaten.haefen_je_linie_max()).is_equal(4)
	assert_int(p.regeldaten.linien_max()).is_equal(12)
	assert_int(p.regeldaten.abstaende_fenster()).is_equal(6)
	assert_int(p.regeldaten.lage_schwelle_pm()).is_equal(250)


func test_r1_direkt_besteht() -> void:
	assert_bool(_pruefen().ok()).is_true()


func test_stufe_teilt_tag_nicht() -> void:
	assert_array(_fehler(_pruefen([86400, 50000] as Array[int]))).is_equal([&"takt_stufen_s"])


func test_stufe_null_negativ_und_leere_liste() -> void:
	assert_array(_fehler(_pruefen([0] as Array[int]))).is_equal([&"takt_stufen_s"])
	assert_array(_fehler(_pruefen([-86400] as Array[int]))).is_equal([&"takt_stufen_s"])
	assert_array(_fehler(_pruefen([] as Array[int]))).is_equal([&"takt_stufen_s"])


func test_stufe_groesser_als_tag_ist_fehler() -> void:
	assert_array(_fehler(_pruefen([172800] as Array[int]))).is_equal([&"takt_stufen_s"])


func test_fenster_grenzen() -> void:
	assert_bool(_pruefen(_stufen(), 4, 12, 4, 250).ok()).is_true()
	assert_bool(_pruefen(_stufen(), 4, 12, 8, 250).ok()).is_true()
	assert_array(_fehler(_pruefen(_stufen(), 4, 12, 3, 250))).is_equal([&"abstaende_fenster"])
	assert_array(_fehler(_pruefen(_stufen(), 4, 12, 9, 250))).is_equal([&"abstaende_fenster"])


func test_haefen_grenzen() -> void:
	assert_bool(_pruefen(_stufen(), 2).ok()).is_true()
	assert_bool(_pruefen(_stufen(), 5).ok()).is_true()
	assert_array(_fehler(_pruefen(_stufen(), 1))).is_equal([&"haefen_je_linie_max"])
	assert_array(_fehler(_pruefen(_stufen(), 6))).is_equal([&"haefen_je_linie_max"])


func test_linien_grenzen() -> void:
	assert_bool(_pruefen(_stufen(), 4, 6).ok()).is_true()
	assert_bool(_pruefen(_stufen(), 4, 20).ok()).is_true()
	assert_array(_fehler(_pruefen(_stufen(), 4, 5))).is_equal([&"linien_max"])
	assert_array(_fehler(_pruefen(_stufen(), 4, 21))).is_equal([&"linien_max"])


func test_schwelle_obergrenze() -> void:
	assert_bool(_pruefen(_stufen(), 4, 12, 6, 400).ok()).is_true()
	assert_array(_fehler(_pruefen(_stufen(), 4, 12, 6, 401))).is_equal([&"lage_schwelle_pm"])


func test_schwelle_untergrenze_haengt_von_n_ab() -> void:
	# N = 3 ist ungültig (Fenster 4 bis 8); die Schwelle wird dann nur gegen 200 bis 400 geprüft.
	assert_array(_fehler(_pruefen(_stufen(), 4, 12, 3, 250))).is_equal([&"abstaende_fenster"])
	# N = 8: Untergrenze max(200, 125) = 200.
	assert_bool(_pruefen(_stufen(), 4, 12, 8, 399).ok()).is_true()
	assert_array(_fehler(_pruefen(_stufen(), 4, 12, 8, 124))).is_equal([&"lage_schwelle_pm"])
	assert_array(_fehler(_pruefen(_stufen(), 4, 12, 8, 199))).is_equal([&"lage_schwelle_pm"])
	assert_bool(_pruefen(_stufen(), 4, 12, 8, 200).ok()).is_true()
	# N = 4: Untergrenze max(200, 250) = 250.
	assert_array(_fehler(_pruefen(_stufen(), 4, 12, 4, 249))).is_equal([&"lage_schwelle_pm"])
	assert_bool(_pruefen(_stufen(), 4, 12, 4, 250).ok()).is_true()
	# N = 6: Aufrundung 1000 / 6 = 167, Untergrenze 200.
	assert_int(LiniennetzRegeldaten.schwelle_untergrenze(6)).is_equal(200)
	assert_int(LiniennetzRegeldaten.schwelle_untergrenze(5)).is_equal(200)
	assert_int(LiniennetzRegeldaten.schwelle_untergrenze(4)).is_equal(250)


func test_mehrere_verstoesse_in_fester_reihenfolge() -> void:
	var p: LiniennetzRegeldaten.Pruefung = _pruefen([50000] as Array[int], 9, 99, 99, 999)
	assert_array(_fehler(p)).is_equal([&"takt_stufen_s", &"haefen_je_linie_max", &"linien_max",
			&"abstaende_fenster", &"lage_schwelle_pm"])
	assert_object(p.regeldaten).is_null()


func test_abschnitt_lesefehler_nennen_den_wert() -> void:
	var a: Dictionary = {"takt_stufen_s": ["86400"], "haefen_je_linie_max": 4,
		"linien_max": "12", "abstaende_fenster": "6"}
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(a)
	assert_array(_fehler(p)).is_equal([&"haefen_je_linie_max", &"lage_schwelle_pm"])
	var b: Dictionary = {"takt_stufen_s": ["86400", "x"], "haefen_je_linie_max": "4",
		"linien_max": "12", "abstaende_fenster": "6", "lage_schwelle_pm": "250"}
	assert_array(_fehler(LiniennetzRegeldaten.aus_abschnitt(b))).is_equal([&"takt_stufen_s"])
	assert_array(_fehler(LiniennetzRegeldaten.aus_abschnitt({}))).is_equal([&"takt_stufen_s",
			&"haefen_je_linie_max", &"linien_max", &"abstaende_fenster", &"lage_schwelle_pm"])


func test_abschnitt_wertefehler_nennen_den_wert() -> void:
	var a: Dictionary = {"takt_stufen_s": ["86400", "50000"], "haefen_je_linie_max": "4",
		"linien_max": "12", "abstaende_fenster": "6", "lage_schwelle_pm": "250"}
	assert_array(_fehler(LiniennetzRegeldaten.aus_abschnitt(a))).is_equal([&"takt_stufen_s"])


func test_stufenliste_ist_kopie() -> void:
	var r: LiniennetzRegeldaten = _pruefen().regeldaten
	var k: Array[int] = r.takt_stufen_s()
	k.append(1)
	assert_int(r.takt_stufen_s().size()).is_equal(4)
