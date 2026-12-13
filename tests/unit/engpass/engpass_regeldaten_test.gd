## Prüft die Regeldaten von Engpass (Engpass Story 001, ADR-0004 Abschnitt 5, TR-engpass-009; GDD AC-1, AC-3, AC-4).
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/engpass_und_grundsaetze/regeldaten_e0.json"

const GRUND_S: int = 1200
const JE_TEU_S: int = 6
const KAP_MAX: int = 300
const KAP_MIN: int = 120


func _pruefen(stau: int, umstieg: int, kurz: int) -> EngpassRegeldaten.Pruefung:
	return EngpassRegeldaten.pruefen(stau, umstieg, kurz, GRUND_S, JE_TEU_S, KAP_MAX, KAP_MIN)


func _e0() -> Dictionary:
	var text: String = FileAccess.get_file_as_string(FIXTURE)
	return JSON.parse_string(text) as Dictionary


func _namen(liste: Array[StringName]) -> Array[StringName]:
	return liste.duplicate()


# Startwerte E0 sind gültig, ohne Fehler und ohne Warnung.
func test_startwerte_sind_gueltig_ohne_warnung() -> void:
	var p: EngpassRegeldaten.Pruefung = _pruefen(21600, 600, 60)
	assert_bool(p.ok()).is_true()
	assert_array(p.warnungen).is_empty()
	assert_int(p.regeldaten.stau_dauer_s).is_equal(21600)
	assert_int(p.regeldaten.umstieg_grenze_teu).is_equal(600)
	assert_int(p.regeldaten.kurz_teu).is_equal(60)


# AC-1: 21600 und 9600 angenommen ohne Warnung, 9599 angenommen mit Warnung.
func test_ac1_stau_dauer_21600_angenommen() -> void:
	var p: EngpassRegeldaten.Pruefung = _pruefen(21600, 600, 60)
	assert_bool(p.ok()).is_true()
	assert_array(p.warnungen).is_empty()


func test_ac1_stau_dauer_9600_angenommen_ohne_warnung() -> void:
	var p: EngpassRegeldaten.Pruefung = _pruefen(9600, 600, 60)
	assert_bool(p.ok()).is_true()
	assert_array(p.warnungen).is_empty()


func test_ac1_stau_dauer_9599_angenommen_mit_warnung() -> void:
	var p: EngpassRegeldaten.Pruefung = _pruefen(9599, 600, 60)
	assert_bool(p.ok()).is_true()
	assert_array(p.warnungen).contains_exactly([&"stau_dauer_s"])
	assert_object(p.regeldaten).is_not_null()


# AC-3: 600 angenommen, 599 abgelehnt (unter 2 * kapazitaet_max).
func test_ac3_umstieg_grenze_600_angenommen() -> void:
	assert_bool(_pruefen(21600, 600, 60).ok()).is_true()


func test_ac3_umstieg_grenze_599_abgelehnt_ohne_regeldaten() -> void:
	var p: EngpassRegeldaten.Pruefung = _pruefen(21600, 599, 60)
	assert_bool(p.ok()).is_false()
	assert_array(p.fehler).contains_exactly([&"umstieg_grenze_teu"])
	assert_object(p.regeldaten).is_null()


# AC-3: Ablehnung ändert gültige, schon gebaute Regeldaten nicht.
func test_ac3_ablehnung_laesst_gueltige_regeldaten_unberuehrt() -> void:
	var alt: EngpassRegeldaten = _pruefen(21600, 600, 60).regeldaten
	var _abgelehnt: EngpassRegeldaten.Pruefung = _pruefen(21600, 599, 60)
	assert_int(alt.umstieg_grenze_teu).is_equal(600)
	assert_int(alt.stau_dauer_s).is_equal(21600)


# AC-4 (Warnung): kurz_teu >= kapazitaet_min warnt, lehnt nicht ab.
func test_ac4_kurz_teu_120_warnt_ohne_ablehnung() -> void:
	var p: EngpassRegeldaten.Pruefung = _pruefen(21600, 600, 120)
	assert_bool(p.ok()).is_true()
	assert_array(p.fehler).is_empty()
	assert_array(p.warnungen).contains_exactly([&"kurz_teu"])


func test_ac4_kurz_teu_119_warnt_nicht() -> void:
	var p: EngpassRegeldaten.Pruefung = _pruefen(21600, 600, 119)
	assert_bool(p.ok()).is_true()
	assert_array(p.warnungen).is_empty()


# Je eine Grenzverletzung: Fehler mit dem Namen des Werts.
func test_stau_dauer_7199_ist_fehler() -> void:
	assert_array(_pruefen(7199, 600, 60).fehler).contains_exactly([&"stau_dauer_s"])


func test_stau_dauer_7200_ist_untere_grenze_und_gueltig() -> void:
	assert_bool(_pruefen(7200, 600, 60).ok()).is_true()


func test_stau_dauer_86401_ist_fehler() -> void:
	assert_array(_pruefen(86401, 600, 60).fehler).contains_exactly([&"stau_dauer_s"])


func test_stau_dauer_86400_ist_obere_grenze_und_gueltig() -> void:
	assert_bool(_pruefen(86400, 600, 60).ok()).is_true()


func test_umstieg_grenze_6001_ist_fehler() -> void:
	assert_array(_pruefen(21600, 6001, 60).fehler).contains_exactly([&"umstieg_grenze_teu"])


func test_umstieg_grenze_6000_ist_obere_grenze_und_gueltig() -> void:
	assert_bool(_pruefen(21600, 6000, 60).ok()).is_true()


func test_umstieg_grenze_239_ist_fehler() -> void:
	# Auch ohne die 2 * kapazitaet_max-Regel liegt 239 unter dem Bereich (240).
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(21600, 239, 60, GRUND_S, JE_TEU_S, 20, 20)
	assert_array(p.fehler).contains_exactly([&"umstieg_grenze_teu"])


func test_umstieg_grenze_240_ist_untere_grenze_bei_kleiner_kapazitaet() -> void:
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(21600, 240, 10, GRUND_S, JE_TEU_S, 120, 20)
	assert_bool(p.ok()).is_true()


func test_kurz_teu_0_ist_fehler() -> void:
	assert_array(_pruefen(21600, 600, 0).fehler).contains_exactly([&"kurz_teu"])


func test_kurz_teu_301_ist_fehler() -> void:
	assert_array(_pruefen(21600, 600, 301).fehler).contains_exactly([&"kurz_teu"])


func test_kurz_teu_1_und_300_sind_gueltig() -> void:
	assert_bool(_pruefen(21600, 600, 1).ok()).is_true()
	assert_bool(_pruefen(21600, 600, 300).ok()).is_true()


# Mehrere Verstöße werden alle gemeldet, in fester Reihenfolge.
func test_mehrere_fehler_in_fester_reihenfolge() -> void:
	var p: EngpassRegeldaten.Pruefung = _pruefen(7199, 6001, 0)
	assert_array(p.fehler).contains_exactly([&"stau_dauer_s", &"umstieg_grenze_teu", &"kurz_teu"])
	assert_object(p.regeldaten).is_null()


# Bei einem Fehler gibt es keine Warnung zu dem Wert, der abgelehnt ist.
func test_abgelehnter_wert_erzeugt_keine_warnung() -> void:
	var p: EngpassRegeldaten.Pruefung = _pruefen(7199, 600, 60)
	assert_array(p.warnungen).is_empty()


func test_engpass_max_ist_drei() -> void:
	assert_int(EngpassRegeldaten.ENGPASS_MAX).is_equal(3)


# Abschnitt aus den Regeldaten (Fixture E0): Zahlen als Strings.
func test_fixture_e0_aus_abschnitt_gueltig() -> void:
	var daten: Dictionary = _e0()
	var bezug: Dictionary = daten["bezug"]
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.aus_abschnitt(
		daten["engpass"] as Dictionary,
		int(bezug["grund_s"] as String), int(bezug["je_teu_s"] as String),
		int(bezug["kapazitaet_max"] as String), int(bezug["kapazitaet_min"] as String))
	assert_bool(p.ok()).is_true()
	assert_array(p.warnungen).is_empty()
	assert_int(p.regeldaten.stau_dauer_s).is_equal(21600)


func test_aus_abschnitt_fehlender_wert_ist_fehler_mit_namen() -> void:
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.aus_abschnitt(
		{"stau_dauer_s": "21600", "umstieg_grenze_teu": "600"}, GRUND_S, JE_TEU_S, KAP_MAX, KAP_MIN)
	assert_array(p.fehler).contains_exactly([&"kurz_teu"])


func test_aus_abschnitt_nicht_ganzzahl_ist_fehler_mit_namen() -> void:
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.aus_abschnitt(
		{"stau_dauer_s": "21600.5", "umstieg_grenze_teu": 600, "kurz_teu": "60"}, GRUND_S, JE_TEU_S, KAP_MAX, KAP_MIN)
	assert_array(p.fehler).contains_exactly([&"stau_dauer_s", &"umstieg_grenze_teu"])
	assert_object(p.regeldaten).is_null()
