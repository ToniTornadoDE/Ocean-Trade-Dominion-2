## Test-Messung Story 010: `LWME`-Text bauen (TR-messung-007 Teil Inhalt; GDD `test-messung.md` Regel 12, UI
## Requirements „Format `LWME` Version 1“, Formel `lwme_groesse`; ADR-0004 §2). Die Größen sind der Punkt der Tests.
extends GdUnitTestSuite

const FELDER: Array[String] = ["fmt", "person", "erzeugt", "builds", "arten", "test_tage", "start", "weltwechsel",
		"besuche", "eingriffe", "verworfen"]
const U32_MAX: int = 4_294_967_295
const I32_MAX: int = 2_147_483_647
const UTC_10: int = 9_999_999_999


# Beispiel der Formel `lwme_groesse`.
func _beispiel() -> MessungStand:
	var s: MessungStand = MessungStand.new()
	s.person = 0xA1B2C3D4
	s.start_utc_s = 1_795_000_000
	s.start_offset_min = 60
	s.builds.append("0.3.1")
	s.builds.append("0.4.0")
	for i: int in 56:
		s.besuch_anhaengen(MessungStand.BesuchsSatz.new(1_795_000_000, 60, 0, 500, 3))
	for i: int in 168:
		s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(123, 1, 0, 2, 3, 1, 1, 1, 0))
	return s


# Grenzfall aus AC-13b.
func _grenzfall() -> MessungStand:
	var s: MessungStand = MessungStand.new()
	s.person = 0xA1B2C3D4
	s.start_utc_s = UTC_10
	s.start_offset_min = -720
	for i: int in 16:
		s.builds.append("x".repeat(32))
	for i: int in 16:
		s.weltwechsel.append(MessungStand.Weltwechsel.new(UTC_10, 512, 512))
	for i: int in 512:
		s.besuch_anhaengen(MessungStand.BesuchsSatz.new(UTC_10, -720, 15, 1000, 12))
	var f: int = MessungStand.FEHLT
	for i: int in 512:
		s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(U32_MAX, 5, MessungStand.STATUS_NICHT_ERMITTELT, f, f, f, f,
				1, 15))
	s.besuche_verworfen = I32_MAX
	s.eingriffe_verworfen = I32_MAX
	s.builds_verworfen = I32_MAX
	s.weltwechsel_verworfen = I32_MAX
	return s


# --- AC-13b ------------------------------------------------------------------------------------------------------

func test_ac13b_grenzfall_ist_genau_37612_byte() -> void:
	var text: String = LwmeText.bauen(_grenzfall(), UTC_10, -720, 60)

	assert_int(text.to_utf8_buffer().size()).is_equal(37_612)


func test_ac13b_beispiel_der_formel_ist_genau_5381_byte() -> void:
	var text: String = LwmeText.bauen(_beispiel(), 1_796_210_000, 60, 14)

	assert_int(text.to_utf8_buffer().size()).is_equal(5_381)


# --- AC-24 -------------------------------------------------------------------------------------------------------

func test_ac24_text_ist_json_mit_den_feldern_in_reihenfolge() -> void:
	var text: String = LwmeText.bauen(_beispiel(), 1_796_210_000, 60, 14)

	var d: Variant = JSON.parse_string(text)

	assert_int(typeof(d)).is_equal(TYPE_DICTIONARY)
	var schluessel: Array = (d as Dictionary).keys()
	assert_array(schluessel).is_equal(FELDER)
	assert_bool(schluessel.has("log") or schluessel.has("verwaltung") or schluessel.has("kern")).is_false()


func test_ac24_text_ist_kompakt_ohne_leerzeichen_und_beginnt_mit_fmt_1() -> void:
	var text: String = LwmeText.bauen(_beispiel(), 1_796_210_000, 60, 14)

	assert_bool(text.begins_with("{\"fmt\":1,\"person\":\"a1b2c3d4\",\"erzeugt\":[1796210000,60],")).is_true()
	assert_bool(text.contains(" ")).is_false()
	assert_bool(text.contains("\"arten\":[\"takt_setzen\",\"schiffszahl_setzen\",\"grundsatz_setzen\",\"linie_kaufen\","
			+ "\"kai_kaufen\",\"linie_aufloesen\"]")).is_true()


func test_ac24_status_1_und_2_schreiben_null_status_0_und_3_die_werte() -> void:
	# Arrange
	var s: MessungStand = MessungStand.new()
	var f: int = MessungStand.FEHLT
	s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(1, 0, 0, -2, 3, -1, 1, 1, 0))
	s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(2, 3, 1, f, f, f, f, 0, 0))
	s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(3, 2, 2, f, f, f, f, 0, 0))
	s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(4, 1, 3, 1, 2, 1, 1, 1, 0))

	# Act
	var text: String = LwmeText.bauen(s, 1, 0, 14)

	# Assert
	assert_bool(text.contains("\"eingriffe\":[[1,0,0,-2,3,-1,1,1,0],[2,3,1,null,null,null,null,0,0],"
			+ "[3,2,2,null,null,null,null,0,0],[4,1,3,1,2,1,1,1,0]]")).is_true()


func test_ac24_leere_messung_hat_leere_listen_und_null_zaehler() -> void:
	var text: String = LwmeText.bauen(MessungStand.new(), 1_796_210_000, 60, 14)

	assert_bool(text.contains("\"builds\":[]")).is_true()
	assert_bool(text.ends_with("\"weltwechsel\":[],\"besuche\":[],\"eingriffe\":[],"
			+ "\"verworfen\":{\"besuche\":0,\"eingriffe\":0,\"builds\":0,\"weltwechsel\":0}}")).is_true()


func test_ac24_kennung_mit_anfuehrungszeichen_und_umlaut_bleibt_gueltiges_json() -> void:
	var s: MessungStand = MessungStand.new()
	s.builds.append("0.\"3\"\\ä")

	var d: Variant = JSON.parse_string(LwmeText.bauen(s, 1, 0, 14))

	assert_str(((d as Dictionary)["builds"] as Array)[0] as String).is_equal("0.\"3\"\\ä")


func test_ac24_dateiname_traegt_das_lokale_datum() -> void:
	# 2026-12-21 23:30 UTC mit +60 Minuten ist lokal schon der 22.
	assert_str(LwmeText.dateiname(1_797_895_800, 60)).is_equal("otd-messung-2026-12-22.json")
	assert_str(LwmeText.dateiname(1_797_895_800, 0)).is_equal("otd-messung-2026-12-21.json")


func test_dateiname_rechnet_schalttag_und_tage_vor_1970() -> void:
	# Grenzwerte: Schalttag 2000 (Anfang und letzte Sekunde) und negative Sekunden.
	assert_str(LwmeText.dateiname(951_782_400, 0)).is_equal("otd-messung-2000-02-29.json")
	assert_str(LwmeText.dateiname(951_868_799, 0)).is_equal("otd-messung-2000-02-29.json")
	assert_str(LwmeText.dateiname(-86_400, 0)).is_equal("otd-messung-1969-12-31.json")
	assert_str(LwmeText.dateiname(0, -1)).is_equal("otd-messung-1969-12-31.json")
