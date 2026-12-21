## Zeitraffer Story 001: Regeldatei mit Ladeprüfung, Laufdauer F1 (AC-3), Ablehnung ungültiger Regeldaten
## (AC-4) und `zeitraffer_us` F6 (AC-10). Liest die echte Regeldatei des Zeitraffers.
extends GdUnitTestSuite

const PFAD: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## `besuch_pause_s` aus `assets/data/regeldaten/kern_klasse_b.json` (Kern, Klasse B).
const BESUCH_PAUSE_S: int = 300


func _roh() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PFAD))


func _regeln() -> ZeitrafferRegeln:
	var r: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD), BESUCH_PAUSE_S)
	assert_object(r).is_not_null()
	return r


func _mit(feld: String, wert: Variant) -> ZeitrafferRegeln:
	var d: Dictionary = _roh()
	d[feld] = wert
	return ZeitrafferRegeln.aus_text(JSON.stringify(d), BESUCH_PAUSE_S)


func test_regeldatei_laedt_mit_den_startwerten() -> void:
	var r: ZeitrafferRegeln = _regeln()
	assert_int(r.lauf_min_s).is_equal(1800)
	assert_int(r.lauf_min_ms).is_equal(2000)
	assert_int(r.lauf_max_ms).is_equal(5000)
	assert_int(r.lauf_voll_s).is_equal(43200)
	assert_int(r.warte_hinweis_ms).is_equal(600)
	assert_int(r.logbuch_zeilen_max).is_equal(128)


# AC-3: Grenzen von F1.
func test_ac3_unter_lauf_min_s_gibt_es_keinen_lauf() -> void:
	var r: ZeitrafferRegeln = _regeln()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_bool(r.hat_lauf(1799)).is_false()
	assert_int(r.lauf_ms(1799, fehler)).is_equal(0)


func test_ac3_laufdauer_an_den_grenzen() -> void:
	var r: ZeitrafferRegeln = _regeln()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_bool(r.hat_lauf(1800)).is_true()
	assert_int(r.lauf_ms(1800, fehler)).is_equal(2125)
	assert_int(r.lauf_ms(21600, fehler)).is_equal(3500)
	assert_int(r.lauf_ms(43200, fehler)).is_equal(5000)
	assert_int(r.lauf_ms(8640000, fehler)).is_equal(5000)
	assert_int(fehler.wert).is_equal(0)


# AC-4: ungültige Regeldaten werden abgelehnt.
func test_ac4_lauf_min_ms_ueber_lauf_max_ms_wird_abgelehnt() -> void:
	var d: Dictionary = _roh()
	d["lauf_min_ms"] = 4000
	d["lauf_max_ms"] = 3000
	assert_object(ZeitrafferRegeln.aus_text(JSON.stringify(d), BESUCH_PAUSE_S)).is_null()


func test_ac4_lauf_voll_s_null_wird_abgelehnt() -> void:
	assert_object(_mit("lauf_voll_s", 0)).is_null()


func test_fehlender_oder_gebrochener_wert_wird_abgelehnt() -> void:
	var d: Dictionary = _roh()
	d.erase("warte_hinweis_ms")
	assert_object(ZeitrafferRegeln.aus_text(JSON.stringify(d), BESUCH_PAUSE_S)).is_null()
	assert_object(_mit("punkt_abstand_dp", 4.5)).is_null()
	assert_object(_mit("logbuch_zeilen_max", "128")).is_null()
	assert_object(ZeitrafferRegeln.aus_text("kein json", BESUCH_PAUSE_S)).is_null()


func test_lauf_min_s_muss_ueber_besuch_pause_s_liegen() -> void:
	var roh: String = FileAccess.get_file_as_string(PFAD)
	assert_object(ZeitrafferRegeln.aus_text(roh, 1800)).is_null()
	assert_object(ZeitrafferRegeln.aus_text(roh, 1799)).is_not_null()


# AC-10: F6.
func test_ac10_sechs_stunden_melden_3500000_und_tipp_meldet_null() -> void:
	var r: ZeitrafferRegeln = _regeln()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(r.zeitraffer_us(21600, false, fehler)).is_equal(3500000)
	assert_int(r.zeitraffer_us(21600, true, fehler)).is_equal(0)


func test_ohne_lauf_meldet_f6_null() -> void:
	assert_int(_regeln().zeitraffer_us(600, false, Fehlerzaehler.new())).is_equal(0)


# Story 005: `strom_max_n` (VORLÄUFIG) kommt aus der Regeldatei und wird gegen seinen Bereich geprüft.
func test_strom_max_n_laedt_den_startwert() -> void:
	assert_int(_regeln().strom_max_n).is_equal(512)


func test_strom_max_n_ausserhalb_des_bereichs_wird_abgelehnt() -> void:
	assert_object(_mit("strom_max_n", 63)).is_null()
	assert_object(_mit("strom_max_n", 4097)).is_null()
	assert_object(_mit("strom_max_n", 64)).is_not_null()
	assert_object(_mit("strom_max_n", 4096)).is_not_null()


func test_fehlender_strom_max_n_wird_abgelehnt() -> void:
	var d: Dictionary = _roh()
	d.erase("strom_max_n")
	assert_object(ZeitrafferRegeln.aus_text(JSON.stringify(d), BESUCH_PAUSE_S)).is_null()
