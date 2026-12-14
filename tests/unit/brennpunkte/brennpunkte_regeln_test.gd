## Prüft die Stellschrauben der Klasse B von Brennpunkte und Maßnahmen und ihre Kreuzprüfungen im Lader
## (Brennpunkte Story 001; GDD AC-37, Tuning Knobs; ADR-0004 Abschnitte 5 und 6; TR-brennpunkte-010).
extends GdUnitTestSuite

const BM0_PFAD: String = "res://tests/fixtures/brennpunkte/stellschrauben_bm0.json"
const VORGABEN_PFAD: String = "res://assets/data/stellschrauben/vorgaben.json"
const AKTIV_PFAD: String = "res://assets/data/stellschrauben/stellschrauben.json"

# Grenzen aus der Tuning-Knobs-Tabelle: [Feld, kleinster gültiger, größter gültiger].
const GRENZEN: Array = [
	[&"brennpunkt_max", 1, 3],
	[&"massnahmen_je_brennpunkt", 2, 3],
	[&"frachtberg_pm", 1000, 2000],
	[&"leer_schwelle_pm", 100, 400],
	[&"leer_min_schiffe", 2, 4],
]


func _bm0() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(BM0_PFAD)) as Dictionary


func _mit(feld: StringName, wert: int) -> String:
	var d: Dictionary = _bm0()
	d[String(feld)] = str(wert)
	return JSON.stringify(d)


func _regeldaten() -> String:
	var abschnitt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	abschnitt.erase("regeldaten_version")
	return JSON.stringify({"regeldaten_version": "1", "welt": abschnitt})


func _laden(vorgaben: String, aktiv: String) -> LadeBefund:
	return RegeldatenLader.new().laden(_regeldaten(), vorgaben, aktiv, "")


func _bm0_text() -> String:
	return JSON.stringify(_bm0())


func _prueft_bm0(r: BrennpunkteRegeln) -> void:
	assert_int(r.brennpunkt_max).is_equal(3)
	assert_int(r.massnahmen_je_brennpunkt).is_equal(3)
	assert_int(r.frachtberg_pm).is_equal(1500)
	assert_int(r.leer_schwelle_pm).is_equal(250)
	assert_int(r.leer_min_schiffe).is_equal(2)


# Startwerte BM0: gültig, alle fünf Werte lesbar.
func test_bm0_wird_angenommen() -> void:
	var b: LadeBefund = _laden(_bm0_text(), _bm0_text())
	assert_bool(b.ist_gueltig()).is_true()
	assert_array(b.protokoll).is_empty()
	_prueft_bm0(b.brennpunkte_regeln)


# AC-37: frachtberg_pm 2001 wird abgelehnt (Vorgaben: Ladefehler, keine Regeldaten), 2000 angenommen.
func test_ac37_frachtberg_2001_in_den_vorgaben_ist_ladefehler() -> void:
	var b: LadeBefund = _laden(_mit(&"frachtberg_pm", 2001), "")
	assert_bool(b.ist_gueltig()).is_false()
	assert_object(b.regeln).is_null()
	assert_object(b.brennpunkte_regeln).is_null()
	assert_that(b.verstoss_a.art).is_equal(&"invariante")
	assert_that(b.verstoss_a.feld).is_equal(WeltSchema.INV_FRACHTBERG_PM)
	assert_int(b.verstoss_a.stufe).is_equal(4)
	assert_str(b.verstoss_a.kennung).is_equal("frachtberg_pm=2001")
	assert_bool(_laden(_mit(&"frachtberg_pm", 2000), "").ist_gueltig()).is_true()


# AC-37: brennpunkt_max 4 bei engpass_max 3 wird abgelehnt, 3 angenommen; BM0 bleibt gültig (eigene Ladung).
func test_ac37_brennpunkt_max_4_bei_engpass_max_3_ist_ladefehler() -> void:
	var bm0: LadeBefund = _laden(_bm0_text(), _bm0_text())
	var b: LadeBefund = _laden(_mit(&"brennpunkt_max", 4), "")
	assert_bool(b.ist_gueltig()).is_false()
	assert_that(b.verstoss_a.art).is_equal(&"invariante")
	assert_that(b.verstoss_a.feld).is_equal(WeltSchema.INV_BRENNPUNKT_MAX)
	assert_str(b.verstoss_a.kennung).is_equal("brennpunkt_max=4 engpass_max=3")
	assert_bool(_laden(_mit(&"brennpunkt_max", 3), "").ist_gueltig()).is_true()
	assert_bool(bm0.ist_gueltig()).is_true()
	_prueft_bm0(bm0.brennpunkte_regeln)


# Bedingung gegen engpass_max ist der Wert aus Klasse A, nicht 3: bei engpass_max 4 gilt brennpunkt_max 4.
func test_brennpunkt_max_folgt_engpass_max() -> void:
	var lader: RegeldatenLader = RegeldatenLader.new()
	lader.engpass_max = 4
	var b: LadeBefund = lader.laden(_regeldaten(), _mit(&"brennpunkt_max", 4), "", "")
	assert_bool(b.ist_gueltig()).is_true()
	assert_int(b.brennpunkte_regeln.brennpunkt_max).is_equal(4)


# Aktive Datei verletzt: ganze Datei abgelehnt, alle fünf Vorgabewerte gelten, ein Protokolleintrag, Start gelingt.
func test_aktive_datei_mit_frachtberg_2001_wird_abgelehnt() -> void:
	var aktiv: Dictionary = _bm0()
	aktiv["frachtberg_pm"] = "2001"
	aktiv["leer_min_schiffe"] = "4"
	aktiv["brennpunkt_max"] = "2"
	var b: LadeBefund = _laden(_bm0_text(), JSON.stringify(aktiv))
	assert_bool(b.ist_gueltig()).is_true()
	_prueft_bm0(b.brennpunkte_regeln)
	assert_int(b.protokoll.size()).is_equal(1)
	assert_int(b.protokoll[0].stufe).is_equal(5)
	assert_that(b.protokoll[0].feld).is_equal(WeltSchema.INV_FRACHTBERG_PM)
	assert_str(b.protokoll[0].kennung).is_equal("frachtberg_pm=2001")


func test_aktive_datei_mit_brennpunkt_max_4_wird_abgelehnt() -> void:
	var b: LadeBefund = _laden(_bm0_text(), _mit(&"brennpunkt_max", 4))
	assert_bool(b.ist_gueltig()).is_true()
	_prueft_bm0(b.brennpunkte_regeln)
	assert_int(b.protokoll.size()).is_equal(1)
	assert_that(b.protokoll[0].feld).is_equal(WeltSchema.INV_BRENNPUNKT_MAX)
	assert_str(b.protokoll[0].kennung).is_equal("brennpunkt_max=4 engpass_max=3")


# Gültige aktive Datei gilt, kein Protokolleintrag.
func test_gueltige_aktive_datei_gilt() -> void:
	var b: LadeBefund = _laden(_bm0_text(), _mit(&"leer_schwelle_pm", 300))
	assert_array(b.protokoll).is_empty()
	assert_int(b.brennpunkte_regeln.leer_schwelle_pm).is_equal(300)
	assert_int(b.brennpunkte_regeln.frachtberg_pm).is_equal(1500)


# Vorgaben verletzen selbst: Start scheitert, auch wenn die aktive Datei gültig ist.
func test_vorgaben_mit_verstoss_lassen_den_start_scheitern() -> void:
	var b: LadeBefund = _laden(_mit(&"brennpunkt_max", 4), _bm0_text())
	assert_bool(b.ist_gueltig()).is_false()
	assert_object(b.regeln).is_null()
	assert_array(b.protokoll).is_empty()


# TR-brennpunkte-010: eine Brennpunkte-Stellschraube ändert die Regeldaten-Version nicht.
func test_stellschraube_aendert_die_version_nicht() -> void:
	var a: LadeBefund = _laden(_bm0_text(), _bm0_text())
	var b: LadeBefund = _laden(_bm0_text(), _mit(&"massnahmen_je_brennpunkt", 2))
	assert_int(b.brennpunkte_regeln.massnahmen_je_brennpunkt).is_equal(2)
	assert_int(a.regeln.version()).is_equal(1)
	assert_int(b.regeln.version()).is_equal(a.regeln.version())


# Je Wert: Grenzen gültig, eine Stufe darunter und darüber abgelehnt (Vorgaben und aktive Datei).
func test_jede_grenze_jedes_werts() -> void:
	for g: Array in GRENZEN:
		var feld: StringName = g[0]
		for gueltig: int in [g[1], g[2]]:
			var b: LadeBefund = _laden(_mit(feld, gueltig), _mit(feld, gueltig))
			assert_bool(b.ist_gueltig()).override_failure_message("%s=%d" % [feld, gueltig]).is_true()
			assert_array(b.protokoll).is_empty()
			assert_int(b.brennpunkte_regeln.get(String(feld))).is_equal(gueltig)
		for ungueltig: int in [(g[1] as int) - 1, (g[2] as int) + 1]:
			var v: LadeBefund = _laden(_mit(feld, ungueltig), "")
			assert_bool(v.ist_gueltig()).override_failure_message("Vorgaben %s=%d" % [feld, ungueltig]).is_false()
			assert_int(v.verstoss_a.stufe).is_equal(4)
			var a: LadeBefund = _laden(_bm0_text(), _mit(feld, ungueltig))
			assert_bool(a.ist_gueltig()).is_true()
			assert_int(a.protokoll.size()).override_failure_message("aktiv %s=%d" % [feld, ungueltig]).is_equal(1)
			_prueft_bm0(a.brennpunkte_regeln)


# Fehlendes Feld, rohe JSON-Zahl und Dezimalzahl sind Verstöße; kein Klemmen.
func test_feld_fehlt_und_grammatik() -> void:
	var d: Dictionary = _bm0()
	d.erase("leer_min_schiffe")
	var b: LadeBefund = _laden(JSON.stringify(d), "")
	assert_that(b.verstoss_a.art).is_equal(&"feld_fehlt")
	assert_that(b.verstoss_a.feld).is_equal(&"leer_min_schiffe")
	d = _bm0()
	d["frachtberg_pm"] = 1500
	assert_that(_laden(JSON.stringify(d), "").verstoss_a.art).is_equal(&"nicht_ganzzahlig")
	d["frachtberg_pm"] = "1500.5"
	assert_that(_laden(_bm0_text(), JSON.stringify(d)).protokoll[0].art).is_equal(&"nicht_ganzzahlig")
	assert_that(_laden("kein json", "").verstoss_a.art).is_equal(&"format")


# Ohne Texte der Klasse B bleibt sie ungelesen; die Klasse A lädt wie zuvor.
func test_ohne_klasse_b_bleibt_sie_ungelesen() -> void:
	var b: LadeBefund = _laden("", "")
	assert_bool(b.ist_gueltig()).is_true()
	assert_object(b.brennpunkte_regeln).is_null()


# Die ausgelieferten Dateien sind gültig und tragen BM0.
func test_ausgelieferte_dateien_sind_gueltig() -> void:
	var vorgaben: String = FileAccess.get_file_as_string(VORGABEN_PFAD)
	var aktiv: String = FileAccess.get_file_as_string(AKTIV_PFAD)
	assert_str(vorgaben).is_not_empty()
	var b: LadeBefund = _laden(vorgaben, aktiv)
	assert_bool(b.ist_gueltig()).is_true()
	assert_array(b.protokoll).is_empty()
	_prueft_bm0(b.brennpunkte_regeln)

