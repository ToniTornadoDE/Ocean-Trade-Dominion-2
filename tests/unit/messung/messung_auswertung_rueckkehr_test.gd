## Test-Messung Story 012: Auswertungswerkzeug, Testtag und Rückkehr-Tage (TR-messung-009 Teil Werkzeug; GDD
## `test-messung.md` Formeln `lokaler_tag und testtag` und `rueckkehr_tage`, Edge Cases „Tab und App“ und Uhr; ADR-0008).
## Fixtures: `tests/fixtures/messung/` (Texte im Format `LWME` Version 1).
extends GdUnitTestSuite

const ORDNER: String = "res://tests/fixtures/messung/"
const N: int = 14


func _lesen(name: String) -> LwmeAuswertung.Messung:
	var m: LwmeAuswertung.Messung = LwmeAuswertung.lesen(FileAccess.get_file_as_string(ORDNER + name))
	assert_object(m).override_failure_message(name).is_not_null()
	return m


func _utc(jahr: int, monat: int, tag: int, stunde: int, minute: int = 0, sekunde: int = 0) -> int:
	return Time.get_unix_time_from_datetime_dict({"year": jahr, "month": monat, "day": tag, "hour": stunde,
			"minute": minute, "second": sekunde})


# --- AC-12 -------------------------------------------------------------------------------------------------------

func test_ac12_testtage_nach_lokalem_kalendertag() -> void:
	# Arrange: Start 2027-09-01 18:00:00 UTC mit +120
	var start: int = _utc(2027, 9, 1, 18)

	# Act + Assert
	assert_int(LwmeAuswertung.testtag(_utc(2027, 9, 1, 21, 59, 59), 120, start, 120)).is_equal(1)
	assert_int(LwmeAuswertung.testtag(_utc(2027, 9, 1, 22), 120, start, 120)).is_equal(2)
	assert_int(LwmeAuswertung.testtag(_utc(2027, 10, 31, 23, 30), 60, start, 120)).is_equal(62)
	assert_int(LwmeAuswertung.testtag(_utc(2027, 9, 1, 17), 120, start, 120)).is_equal(1)
	assert_int(LwmeAuswertung.testtag(_utc(2027, 8, 31, 21), 120, start, 120)).is_equal(0)


func test_ac12_lokaler_tag_rundet_bei_negativer_summe_ab() -> void:
	assert_int(LwmeAuswertung.tag_lokal(0, -60)).is_equal(-1)
	assert_int(LwmeAuswertung.tag_lokal(86_399, 0)).is_equal(0)


# --- AC-14 -------------------------------------------------------------------------------------------------------

func test_ac14_rueckkehr_tage_der_fixture_sind_11() -> void:
	var m: LwmeAuswertung.Messung = _lesen("rueckkehr_14.json")

	assert_int(LwmeAuswertung.rueckkehr_tage([m], N)).is_equal(11)


func test_ac14_nur_besuche_an_testtag_1_ergeben_0() -> void:
	assert_int(LwmeAuswertung.rueckkehr_tage([_lesen("nur_start.json")], N)).is_equal(0)


func test_ac14_ohne_besuchssatz_ergibt_0() -> void:
	assert_int(LwmeAuswertung.rueckkehr_tage([_lesen("ohne_besuche.json")], N)).is_equal(0)


func test_ac14_ohne_besuchssatz_der_runde_ergibt_0() -> void:
	var r: PackedStringArray = PackedStringArray(["9.9.9"])

	assert_int(LwmeAuswertung.rueckkehr_tage([_lesen("rueckkehr_14.json")], N, r)).is_equal(0)


# --- AC-17 -------------------------------------------------------------------------------------------------------

func test_ac17_gleiche_person_zaehlt_die_vereinigung_ab_dem_frueheren_start() -> void:
	# Arrange: Tab (Testtage 1, 2, 3, 5) und App ab Tag 3 des Tabs (dort 1, 2, 3, 6 = Tab-Tage 3, 4, 5, 8)
	var texte: Array[String] = []
	for name: String in ["person_tab.json", "person_app.json", "person_andere.json"]:
		texte.append(FileAccess.get_file_as_string(ORDNER + name))

	# Act
	var je_person: Dictionary = LwmeAuswertung.rueckkehr_je_person(texte, N)

	# Assert: Vereinigung {1, 2, 3, 4, 5, 8} ohne Tag 1 = 5; die andere Person getrennt mit Tag 2 = 1
	assert_int(je_person.size()).is_equal(2)
	assert_int(je_person["aaaa0001"]).is_equal(5)
	assert_int(je_person["bbbb0002"]).is_equal(1)


# --- AC-22 (Teil Werkzeug) ---------------------------------------------------------------------------------------

func test_ac22_besuch_einen_tag_vor_dem_start_zaehlt_nicht() -> void:
	# Fixture: Start, Besuch bei start − 86 400, Besuch an Testtag 2
	assert_int(LwmeAuswertung.rueckkehr_tage([_lesen("vor_dem_start.json")], N)).is_equal(1)


# --- Leser -------------------------------------------------------------------------------------------------------

func test_leser_liest_grosse_ganzzahlen_genau() -> void:
	var m: LwmeAuswertung.Messung = LwmeAuswertung.lesen(LwmeText.bauen(_grosser_stand(), 9_007_199_254_740_993, 0, 14))

	assert_int(m.erzeugt_utc_s).is_equal(9_007_199_254_740_993)
	assert_int(m.besuche[0][0]).is_equal(9_007_199_254_740_993)


func test_leser_lehnt_fliesskomma_und_falsches_format_ab() -> void:
	assert_object(LwmeAuswertung.lesen("{\"fmt\":1.5}")).is_null()
	assert_object(LwmeAuswertung.lesen("{\"fmt\":2}")).is_null()
	assert_object(LwmeAuswertung.lesen("kein json")).is_null()


func test_leser_liest_den_text_des_spiels_zurueck() -> void:
	var s: MessungStand = _grosser_stand()
	s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(7, 2, MessungStand.STATUS_OHNE_PROGNOSE))

	var m: LwmeAuswertung.Messung = LwmeAuswertung.lesen(LwmeText.bauen(s, 1, 60, 14))

	assert_str(m.person).is_equal("a1b2c3d4")
	assert_array(m.builds).is_equal(["0.3.1"])
	assert_array(m.eingriffe[0]).is_equal([7, 2, 1, null, null, null, null, 0, 0])
	assert_int(m.test_tage).is_equal(14)


func _grosser_stand() -> MessungStand:
	var s: MessungStand = MessungStand.new()
	s.person = 0xA1B2C3D4
	s.builds.append("0.3.1")
	s.besuch_anhaengen(MessungStand.BesuchsSatz.new(9_007_199_254_740_993, 0, 0, 500, 3))
	return s
