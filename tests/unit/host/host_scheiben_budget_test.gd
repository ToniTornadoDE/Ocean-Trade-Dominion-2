## Prüft HostScheiben, Messen und Budget-Formel (Host-Story 006; ADR-0003 §4).
## Werte kommen aus `scheiben_werte.json` (Text, gelesen mit `Ganzzahl.lesen`).
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"

var _roh: Dictionary = {}


func before_test() -> void:
	_roh = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))


## Liest die Klasse-B-Werte der Fixture als Ganzzahlen; [param aenderungen] überschreibt einzelne.
func _werte(aenderungen: Dictionary = {}) -> Dictionary:
	var aus: Dictionary = {}
	var b: Dictionary = _roh["klasse_b"]
	for schluessel: String in b:
		aus[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	for schluessel: Variant in aenderungen:
		aus[schluessel] = aenderungen[schluessel]
	return aus


func _scheiben(aenderungen: Dictionary = {}, quelle: Callable = Callable()) -> HostScheiben:
	var werte: HostScheiben.Werte = HostScheiben.Werte.aus_dictionary(_werte(aenderungen))
	return HostScheiben.new(werte, quelle)


func _abstaende(scheiben: HostScheiben, anzahl: int, us: int) -> void:
	for i: int in anzahl:
		scheiben.abstand_melden(us)


func test_ist_scheiben_port_und_gedrosselt_ist_vorerst_false() -> void:
	var s: HostScheiben = _scheiben()
	assert_bool(s is ScheibenPort).is_true()
	assert_bool(s.gedrosselt()).is_false()


func test_budget_normal_und_klemmung_auf_min() -> void:
	# AC-1 (Kern AC-27): 16 667 - 6 000 - 2 000 = 8 667; render 30 000 ergibt budget_min_us.
	var s: HostScheiben = _scheiben()
	_abstaende(s, 30, 16667)
	assert_int(s.budget_us()).is_equal(8667)
	var hoch: HostScheiben = _scheiben({&"render_us": Ganzzahl.lesen(_roh["render_sehr_hoch_us"]).wert})
	_abstaende(hoch, 30, 16667)
	assert_int(hoch.budget_us()).is_equal(2000)


func test_frame_us_ist_median_der_letzten_30_abstaende() -> void:
	# AC-2: erst 30 Ausreißer, dann 30 Normalwerte; nur die letzten 30 zählen.
	var s: HostScheiben = _scheiben()
	_abstaende(s, 30, 30000)
	_abstaende(s, 30, 16667)
	assert_int(s.frame_us()).is_equal(16667)
	# Median, nicht Mittelwert: 16 Werte 20 000 und 14 Werte 10 000 ergeben 20 000.
	var m: HostScheiben = _scheiben()
	_abstaende(m, 14, 10000)
	_abstaende(m, 16, 20000)
	assert_int(m.frame_us()).is_equal(20000)


func test_weniger_als_30_werte_nutzen_die_vorhandenen() -> void:
	# AC-2: 3 Werte 20 000, 24 000, 22 000 ergeben 22 000.
	var s: HostScheiben = _scheiben()
	s.abstand_melden(20000)
	s.abstand_melden(24000)
	s.abstand_melden(22000)
	assert_int(s.frame_us()).is_equal(22000)
	# 22 000 - 6 000 - 2 000 = 14 000, gedeckelt auf budget_max_us.
	assert_int(s.budget_us()).is_equal(10000)


func test_ohne_werte_gilt_der_platzhalter_aus_der_datei() -> void:
	# AC-2: kein Abstand gemeldet, Platzhalter 16 667 (Wert `frame_us` der Datei).
	var s: HostScheiben = _scheiben()
	assert_int(s.frame_us()).is_equal(16667)
	assert_int(s.budget_us()).is_equal(8667)
	var anders: HostScheiben = _scheiben({&"frame_us": 20000})
	assert_int(anders.frame_us()).is_equal(20000)


func test_ohne_zeichnen_gilt_render_leer_und_deckel_budget_max() -> void:
	# AC-3: 16 667 - 1 000 - 2 000 = 13 667, gedeckelt auf budget_max_us 10 000.
	var s: HostScheiben = _scheiben()
	s.zeichnen_angekuendigt(false)
	assert_int(s.budget_us()).is_equal(10000)
	# Mit größerem render_leer_us unter dem Deckel: 16 667 - 5 000 - 2 000 = 9 667.
	var t: HostScheiben = _scheiben({&"render_leer_us": 5000})
	t.zeichnen_angekuendigt(false)
	assert_int(t.budget_us()).is_equal(9667)
	t.zeichnen_angekuendigt(true)
	assert_int(t.budget_us()).is_equal(8667)


func test_bild_abschliessen_setzt_zeichnen_wieder_auf_ja() -> void:
	# AC-3: die Ankündigung gilt für ein Bild; ohne neue Ankündigung wird gezeichnet.
	var t: HostScheiben = _scheiben({&"render_leer_us": 5000})
	t.zeichnen_angekuendigt(false)
	t.bild_abschliessen()
	assert_int(t.budget_us()).is_equal(8667)


func test_bildkosten_ziehen_ab_nie_unter_min_und_werden_zurueckgesetzt() -> void:
	# AC-4
	var s: HostScheiben = _scheiben()
	s.bildkosten_anmelden(1000)
	s.bildkosten_anmelden(500)
	assert_int(s.budget_us()).is_equal(8667 - 1500)
	s.bildkosten_anmelden(100000)
	assert_int(s.budget_us()).is_equal(2000)
	s.bild_abschliessen()
	assert_int(s.budget_us()).is_equal(8667)


func test_negative_bildkosten_werden_ignoriert() -> void:
	# AC-4 (Randfall): Kosten können das Budget nie erhöhen.
	var s: HostScheiben = _scheiben()
	s.bildkosten_anmelden(-5000)
	assert_int(s.budget_us()).is_equal(8667)


func test_werte_kommen_aus_der_datei_nicht_aus_dem_code() -> void:
	# AC-5: jeder Wert ändert das Ergebnis; fehlender Wert ergibt null.
	assert_int(_scheiben({&"reserve_us": 3000}).budget_us()).is_equal(16667 - 6000 - 3000)
	assert_int(_scheiben({&"render_us": 4000}).budget_us()).is_equal(10000)
	assert_int(_scheiben({&"budget_max_us": 8000}).budget_us()).is_equal(8000)
	assert_int(_scheiben({&"render_us": 16000}).budget_us()).is_equal(2000)
	assert_int(_scheiben({&"render_us": 16000, &"budget_min_us": 3500}).budget_us()).is_equal(3500)
	for schluessel: StringName in [&"frame_us", &"render_us", &"render_leer_us", &"reserve_us", &"budget_min_us", &"budget_max_us",
			&"nachhol_bild_teiler", &"nachhol_bild_max_us"]:
		var unvollstaendig: Dictionary = _werte()
		unvollstaendig.erase(schluessel)
		assert_object(HostScheiben.Werte.aus_dictionary(unvollstaendig)).is_null()


func test_messen_us_liefert_monotone_wanduhr() -> void:
	# Standardquelle: Time.get_ticks_usec(), nie rückwärts.
	var s: HostScheiben = _scheiben()
	var a: int = s.messen_us()
	var b: int = s.messen_us()
	assert_int(a).is_greater_equal(0)
	assert_int(b).is_greater_equal(a)


func test_messen_us_nutzt_eine_ersatzquelle() -> void:
	var zaehler: Array[int] = [5000]
	var s: HostScheiben = _scheiben({}, func() -> int: return zaehler[0])
	assert_int(s.messen_us()).is_equal(5000)
	zaehler[0] = 7000
	assert_int(s.messen_us()).is_equal(7000)


func test_ungueltige_werte_ergeben_null() -> void:
	# Sprint-Review: negativer Wert, nicht ganzzahliger Wert und budget_min_us über budget_max_us.
	assert_object(HostScheiben.Werte.aus_dictionary(_werte({&"render_us": -1}))).is_null()
	assert_object(HostScheiben.Werte.aus_dictionary(_werte({&"frame_us": 16667.5}))).is_null()
	assert_object(HostScheiben.Werte.aus_dictionary(_werte({&"budget_min_us": 10001}))).is_null()
	assert_object(HostScheiben.Werte.aus_dictionary(_werte({&"budget_min_us": 10000}))).is_not_null()
	# Ein Teiler unter 1 ergäbe keine Zahl; eine Obergrenze 0 schaltet den Teil ab.
	assert_object(HostScheiben.Werte.aus_dictionary(_werte({&"nachhol_bild_teiler": 0}))).is_null()
	assert_object(HostScheiben.Werte.aus_dictionary(_werte({&"nachhol_bild_max_us": -1}))).is_null()
	assert_object(HostScheiben.Werte.aus_dictionary(_werte({&"nachhol_bild_max_us": 0}))).is_not_null()


# Simulationskern AC-85 (ADR-0003 §4, Nachtrag 2026-12-22): Budget bei [param frame_us] in Nachholen und in Live.
func test_nachholen_erhaelt_ein_drittel_der_bildzeit_bis_zur_obergrenze(frame_us: int, nachholen_us: int, live_us: int,
		_test_parameters: Array = [[16667, 8667, 8667], [319000, 106333, 10000], [600000, 150000, 10000]]) -> void:
	var s: HostScheiben = _scheiben()
	_abstaende(s, 30, frame_us)
	assert_int(s.budget_us()).is_equal(live_us)
	s.nachholen_melden(true)
	assert_int(s.budget_us()).is_equal(nachholen_us)
	s.nachholen_melden(false)
	assert_int(s.budget_us()).is_equal(live_us)


func test_nachholen_teil_sinkt_nicht_durch_ueberzug_und_bildkosten() -> void:
	# 240 lange Bilder: Die Überzugsregel steht auf ihrer höchsten Stufe, in Live bleibt budget_min_us.
	var s: HostScheiben = _scheiben()
	_abstaende(s, 240, 319000)
	s.bildkosten_anmelden(5000)
	assert_int(s.budget_us()).is_equal(2000)
	s.nachholen_melden(true)
	assert_int(s.budget_us()).is_equal(106333)


func test_nachholen_werte_kommen_aus_der_datei() -> void:
	var s: HostScheiben = _scheiben({&"nachhol_bild_teiler": 2, &"nachhol_bild_max_us": 120000})
	_abstaende(s, 30, 200000)
	s.nachholen_melden(true)
	assert_int(s.budget_us()).is_equal(100000)
	_abstaende(s, 30, 400000)
	assert_int(s.budget_us()).is_equal(120000)
	var aus: HostScheiben = _scheiben({&"nachhol_bild_max_us": 0})
	_abstaende(aus, 30, 319000)
	aus.nachholen_melden(true)
	assert_int(aus.budget_us()).is_equal(10000)


func test_datei_des_spiels_enthaelt_alle_werte() -> void:
	assert_object(HostScheiben.Werte.laden()).is_not_null()
