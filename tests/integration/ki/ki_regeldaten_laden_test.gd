## Ladepfad der KI-Regeldaten (Story ki/003, GDD AC-6, AC-7, ADR-0004 Abschnitt 5). Der Lader liest den Abschnitt `ki` nach
## Fracht und Engpass und reicht `deckel_teu`, die größte `kapazitaet`, `stau_dauer_s` und die Region je Hafen hinein. Die
## Fixture `regeldaten_ki0.json` trägt `KI0`; Tests ändern sie im Speicher und rechnen die Abdrücke neu, damit eine Ablehnung
## aus Stufe 2 kommt und nicht aus Stufe 1.
extends GdUnitTestSuite

const PFAD: String = "res://tests/fixtures/ki-reederei/regeldaten_ki0.json"
const SOLO_PFAD: String = "res://tests/fixtures/investitionen-und-netzstile/regeldaten_in_solo.json"
const MVP_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const ABSCHNITT: String = "ki"


func _buendel(pfad: String = PFAD) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(pfad)) as Dictionary


func _laden(b: Dictionary) -> LadeBefund:
	for name: Variant in b.keys():
		if b[name] is Dictionary:
			var a: Dictionary = b[name] as Dictionary
			a.erase("abdruck")
			a["abdruck"] = Abdruck.rechnen(a)
	return RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")


func _mit(aenderung: Dictionary) -> LadeBefund:
	var b: Dictionary = _buendel()
	for name: String in aenderung:
		var wert: Variant = aenderung[name]
		(b[ABSCHNITT] as Dictionary)[name] = wert if wert is Array else str(wert)
	return _laden(b)


func _angenommen(aenderung: Dictionary) -> void:
	var befund: LadeBefund = _mit(aenderung)
	assert_object(befund.verstoss_a).is_null()
	assert_bool(befund.ist_gueltig()).is_true()
	assert_object(befund.ki_regeldaten).is_not_null()


func _abgelehnt(befund: LadeBefund, feld: String) -> void:
	assert_object(befund.verstoss_a).is_not_null()
	assert_int(befund.verstoss_a.stufe).is_equal(2)
	assert_str(String(befund.verstoss_a.abschnitt)).is_equal(ABSCHNITT)
	assert_str(String(befund.verstoss_a.feld)).is_equal(feld)
	assert_object(befund.regeln).is_null()
	assert_object(befund.ki_regeldaten).is_null()


func _verweigert(aenderung: Dictionary, feld: String) -> void:
	_abgelehnt(_mit(aenderung), feld)


func test_ki0_laedt_und_liefert_das_typisierte_objekt() -> void:
	var befund: LadeBefund = _laden(_buendel())
	assert_bool(befund.ist_gueltig()).is_true()
	var r: KiRegeldaten = befund.ki_regeldaten
	assert_int(r.takt_s()).is_equal(3600)
	assert_int(r.reserve_tage()).is_equal(2)
	assert_int(r.hochsee_sm()).is_equal(400)
	assert_int(r.schwelle_teu()).is_equal(120)
	assert_int(r.last_pm()).is_equal(1500)
	assert_int(r.ruhe_s()).is_equal(86400)
	assert_int(r.heimathafen_ersatz()).is_equal(1)
	assert_dict(r.heimathaefen()).is_equal({2: 5})


func test_buendel_ohne_abschnitt_laedt_ohne_objekt() -> void:
	var b: Dictionary = _buendel()
	b.erase(ABSCHNITT)
	var befund: LadeBefund = _laden(b)
	assert_bool(befund.ist_gueltig()).is_true()
	assert_object(befund.ki_regeldaten).is_null()


func test_abschnitt_ohne_fracht_ist_verstoss() -> void:
	var b: Dictionary = _buendel()
	b.erase("fracht")
	var befund: LadeBefund = _laden(b)
	assert_object(befund.verstoss_a).is_not_null()
	assert_str(String(befund.verstoss_a.abschnitt)).is_equal(ABSCHNITT)


func test_ac6_ki_takt_s() -> void:
	for wert: int in [1800, 3600, 7200, 86400]:
		_angenommen({"ki_takt_s": wert})
	for wert: int in [1200, 5000, 172800]:
		_verweigert({"ki_takt_s": wert}, "ki_takt_s")


func test_ac6_ki_schwelle_teu_gegen_deckel_teu() -> void:
	_angenommen({"ki_schwelle_teu": 1})
	_angenommen({"ki_schwelle_teu": 600})
	_verweigert({"ki_schwelle_teu": 0}, "ki_schwelle_teu")
	_verweigert({"ki_schwelle_teu": 601}, "ki_schwelle_teu")


func test_ac6_ki_last_pm_gegen_deckel_und_kapazitaet() -> void:
	_angenommen({"ki_last_pm": 500})
	_angenommen({"ki_last_pm": 2000})
	_verweigert({"ki_last_pm": 499}, "ki_last_pm")
	_verweigert({"ki_last_pm": 2001}, "ki_last_pm")


func test_ac6_ki_hochsee_sm() -> void:
	_angenommen({"ki_hochsee_sm": 100})
	_angenommen({"ki_hochsee_sm": 1001})
	_verweigert({"ki_hochsee_sm": 99}, "ki_hochsee_sm")
	_verweigert({"ki_hochsee_sm": 1002}, "ki_hochsee_sm")


func test_ac6_ki_ruhe_s_gegen_stau_dauer() -> void:
	_angenommen({"ki_ruhe_s": 21600})
	_angenommen({"ki_ruhe_s": 604800})
	_verweigert({"ki_ruhe_s": 21599}, "ki_ruhe_s")
	_verweigert({"ki_ruhe_s": 604801}, "ki_ruhe_s")


func test_ac6_ki_reserve_tage() -> void:
	_angenommen({"ki_reserve_tage": 0})
	_angenommen({"ki_reserve_tage": 10})
	_verweigert({"ki_reserve_tage": 11}, "ki_reserve_tage")


func test_ac6_ki_heimathaefen_und_ersatz() -> void:
	_angenommen({"ki_heimathaefen": [{"besitzer": "2", "hafen": "5"}]})
	_verweigert({"ki_heimathafen_ersatz": 6}, "ki_heimathafen_ersatz")
	_verweigert({"ki_heimathaefen": [{"besitzer": "2", "hafen": "13"}]}, "ki_heimathaefen")


# `IN-Solo`: Region 1 hat nur den Hafen 1.
func test_ac6_heimathafen_in_region_mit_einem_hafen() -> void:
	var b: Dictionary = _buendel()
	b["welt"] = _buendel(SOLO_PFAD)["welt"]
	(b[ABSCHNITT] as Dictionary)["ki_heimathaefen"] = [{"besitzer": "2", "hafen": "1"}]
	(b[ABSCHNITT] as Dictionary)["ki_heimathafen_ersatz"] = "5"
	_abgelehnt(_laden(b), "ki_heimathaefen")
	# Gegenprobe: derselbe Aufbau mit Hafen 5 (Region 3 hat zwei Häfen) wird angenommen.
	(b[ABSCHNITT] as Dictionary)["ki_heimathaefen"] = [{"besitzer": "2", "hafen": "5"}]
	(b[ABSCHNITT] as Dictionary)["ki_heimathafen_ersatz"] = "3"
	assert_bool(_laden(b).ist_gueltig()).is_true()


func test_ac6_ablehnung_laesst_die_alten_regeldaten_unberuehrt() -> void:
	var alt: LadeBefund = _laden(_buendel())
	var neu: LadeBefund = _mit({"ki_takt_s": 5000})
	assert_bool(neu.ist_gueltig()).is_false()
	assert_bool(alt.ist_gueltig()).is_true()
	assert_int(alt.ki_regeldaten.takt_s()).is_equal(3600)


func test_abdruck_des_abschnitts_wird_geprueft() -> void:
	var b: Dictionary = _buendel()
	(b[ABSCHNITT] as Dictionary)["ki_takt_s"] = "7200"
	var befund: LadeBefund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_int(befund.verstoss_a.stufe).is_equal(1)
	assert_str(String(befund.verstoss_a.abschnitt)).is_equal(ABSCHNITT)


# AC-7: Die Regeldaten-Datei des MVP trägt die Schlüssel von `KI0` der Klasse A; `ki_zug_us` steht nicht darin. `ki_name` ist
# Klasse B und steht nicht im abdruckpflichtigen Abschnitt (offener Punkt der Story: eigene Gruppe, eigene Story).
func test_ac7_mvp_regeldaten_tragen_die_startwerte_der_klasse_a() -> void:
	var b: Dictionary = _buendel(MVP_PFAD)
	var a: Dictionary = b[ABSCHNITT] as Dictionary
	for name: String in ["ki_takt_s", "ki_reserve_tage", "ki_hochsee_sm", "ki_schwelle_teu", "ki_last_pm", "ki_ruhe_s",
			"ki_heimathafen_ersatz", "ki_heimathaefen"]:
		assert_bool(a.has(name)).is_true()
	assert_bool(a.has("ki_name")).is_false()
	assert_bool(JSON.stringify(b).contains("ki_zug_us")).is_false()
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(MVP_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var r: KiRegeldaten = befund.ki_regeldaten
	assert_int(r.takt_s()).is_equal(3600)
	assert_int(r.reserve_tage()).is_equal(2)
	assert_int(r.hochsee_sm()).is_equal(400)
	assert_int(r.schwelle_teu()).is_equal(120)
	assert_int(r.last_pm()).is_equal(1500)
	assert_int(r.ruhe_s()).is_equal(86400)
	assert_int(r.heimathafen_ersatz()).is_equal(1)
	assert_dict(r.heimathaefen()).is_equal({2: 5})
