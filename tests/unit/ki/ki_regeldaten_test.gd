## Prüfung der Regeldaten der KI-Reederei (Story ki/003, GDD AC-6, ADR-0004 Abschnitt 2 und 5). Reine Funktionen auf
## Ganzzahlen, kein Dateizugriff: die Werte von Fracht, Welt und Engpass kommen als Zahlen herein.
extends GdUnitTestSuite

const KI_WELT: GDScript = preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const DECKEL_TEU: int = 600
const KAPAZITAET_MAX: int = 300
const STAU_DAUER_S: int = 21600


# Region je Hafen der KI-Welt (Region r hat die Häfen 2r - 1 und 2r); `solo` macht Region 4 zur Region mit einem Hafen.
func _regionen(solo: bool = false) -> Dictionary:
	var r: Dictionary = {}
	for hafen: int in range(1, 13):
		r[hafen] = (hafen + 1) / 2
	if solo:
		r.erase(8)
	return r


func _ki0() -> Dictionary:
	var w: Dictionary = {}
	for name: Variant in KI_WELT.KI0:
		if name != "ki_name":
			w[StringName(name as String)] = KI_WELT.KI0[name]
	w[&"ki_heimathaefen"] = {2: 5}
	return w


func _pruefen(aenderung: Dictionary, solo: bool = false) -> KiRegeldaten.Pruefung:
	var w: Dictionary = _ki0()
	for name: StringName in aenderung:
		w[name] = aenderung[name]
	return KiRegeldaten.pruefen(w, DECKEL_TEU, KAPAZITAET_MAX, STAU_DAUER_S, _regionen(solo))


func _angenommen(aenderung: Dictionary) -> void:
	var p: KiRegeldaten.Pruefung = _pruefen(aenderung)
	assert_array(p.fehler).is_empty()
	assert_object(p.regeldaten).is_not_null()


func _abgelehnt(aenderung: Dictionary, feld: StringName, solo: bool = false) -> void:
	var p: KiRegeldaten.Pruefung = _pruefen(aenderung, solo)
	assert_array(p.fehler).is_equal([feld])
	assert_object(p.regeldaten).is_null()


func test_ki0_wird_angenommen_und_getter_liefern_die_startwerte() -> void:
	var r: KiRegeldaten = _pruefen({}).regeldaten
	assert_int(r.takt_s()).is_equal(3600)
	assert_int(r.reserve_tage()).is_equal(2)
	assert_int(r.hochsee_sm()).is_equal(400)
	assert_int(r.schwelle_teu()).is_equal(120)
	assert_int(r.last_pm()).is_equal(1500)
	assert_int(r.ruhe_s()).is_equal(86400)
	assert_int(r.heimathafen_ersatz()).is_equal(1)
	assert_dict(r.heimathaefen()).is_equal({2: 5})


func test_ac6_ki_takt_s() -> void:
	for wert: int in [1800, 3600, 7200, 86400]:
		_angenommen({&"ki_takt_s": wert})
	for wert: int in [1200, 5000, 172800, 0, -3600]:
		_abgelehnt({&"ki_takt_s": wert}, &"ki_takt_s")


func test_ac6_ki_schwelle_teu() -> void:
	_angenommen({&"ki_schwelle_teu": 1})
	_angenommen({&"ki_schwelle_teu": 600})
	_abgelehnt({&"ki_schwelle_teu": 0}, &"ki_schwelle_teu")
	_abgelehnt({&"ki_schwelle_teu": 601}, &"ki_schwelle_teu")


func test_ac6_ki_last_pm() -> void:
	_angenommen({&"ki_last_pm": 500})
	_angenommen({&"ki_last_pm": 2000})
	_abgelehnt({&"ki_last_pm": 499}, &"ki_last_pm")
	_abgelehnt({&"ki_last_pm": 2001}, &"ki_last_pm")


func test_ki_last_pm_obergrenze_folgt_der_groessten_kapazitaet() -> void:
	# 1000 * 600 / 400 = 1500: 1500 passt, 1501 nicht.
	var w: Dictionary = _ki0()
	w[&"ki_last_pm"] = 1500
	assert_bool(KiRegeldaten.pruefen(w, DECKEL_TEU, 400, STAU_DAUER_S, _regionen()).ok()).is_true()
	w[&"ki_last_pm"] = 1501
	assert_array(KiRegeldaten.pruefen(w, DECKEL_TEU, 400, STAU_DAUER_S, _regionen()).fehler).is_equal([&"ki_last_pm"])


func test_ac6_ki_hochsee_sm() -> void:
	_angenommen({&"ki_hochsee_sm": 100})
	_angenommen({&"ki_hochsee_sm": 1001})
	_abgelehnt({&"ki_hochsee_sm": 99}, &"ki_hochsee_sm")
	_abgelehnt({&"ki_hochsee_sm": 1002}, &"ki_hochsee_sm")


func test_ac6_ki_ruhe_s() -> void:
	_angenommen({&"ki_ruhe_s": 21600})
	_angenommen({&"ki_ruhe_s": 604800})
	_abgelehnt({&"ki_ruhe_s": 21599}, &"ki_ruhe_s")
	_abgelehnt({&"ki_ruhe_s": 604801}, &"ki_ruhe_s")


func test_ac6_ki_reserve_tage() -> void:
	_angenommen({&"ki_reserve_tage": 0})
	_angenommen({&"ki_reserve_tage": 10})
	_abgelehnt({&"ki_reserve_tage": 11}, &"ki_reserve_tage")
	_abgelehnt({&"ki_reserve_tage": -1}, &"ki_reserve_tage")


func test_ac6_ki_heimathaefen() -> void:
	_angenommen({&"ki_heimathaefen": {2: 5}})
	# Region 4 hat in `IN-Solo` nur den Hafen 7.
	_abgelehnt({&"ki_heimathaefen": {2: 7}}, &"ki_heimathaefen", true)
	_abgelehnt({&"ki_heimathaefen": {2: 13}}, &"ki_heimathaefen")
	_abgelehnt({&"ki_heimathaefen": {1: 5}}, &"ki_heimathaefen")
	_abgelehnt({&"ki_heimathaefen": {5: 5}}, &"ki_heimathaefen")
	_abgelehnt({&"ki_heimathaefen": {}}, &"ki_heimathaefen")


func test_ac6_ki_heimathafen_ersatz() -> void:
	_angenommen({&"ki_heimathafen_ersatz": 1})
	_abgelehnt({&"ki_heimathafen_ersatz": 6}, &"ki_heimathafen_ersatz")
	_abgelehnt({&"ki_heimathafen_ersatz": 5}, &"ki_heimathafen_ersatz")
	_abgelehnt({&"ki_heimathafen_ersatz": 13}, &"ki_heimathafen_ersatz")
	# Ersatzhafen in einer Region mit nur einem Hafen.
	_abgelehnt({&"ki_heimathafen_ersatz": 7}, &"ki_heimathafen_ersatz", true)


func test_fehlender_wert_ist_ein_fehler_mit_dem_namen() -> void:
	var w: Dictionary = _ki0()
	w.erase(&"ki_ruhe_s")
	var p: KiRegeldaten.Pruefung = KiRegeldaten.pruefen(w, DECKEL_TEU, KAPAZITAET_MAX, STAU_DAUER_S, _regionen())
	assert_array(p.fehler).is_equal([&"ki_ruhe_s"])
	assert_object(p.regeldaten).is_null()


func test_aus_abschnitt_liest_text_und_liste() -> void:
	var a: Dictionary = {"ki_takt_s": "3600", "ki_reserve_tage": "2", "ki_hochsee_sm": "400", "ki_schwelle_teu": "120",
		"ki_last_pm": "1500", "ki_ruhe_s": "86400", "ki_heimathafen_ersatz": "1", "ki_name": "Südkreuz",
		"ki_heimathaefen": [{"besitzer": "2", "hafen": "5"}]}
	var p: KiRegeldaten.Pruefung = KiRegeldaten.aus_abschnitt(a, DECKEL_TEU, KAPAZITAET_MAX, STAU_DAUER_S, _regionen())
	assert_bool(p.ok()).is_true()
	assert_dict(p.regeldaten.heimathaefen()).is_equal({2: 5})


func test_aus_abschnitt_meldet_unlesbare_werte_und_listen() -> void:
	var a: Dictionary = {"ki_takt_s": "3600.5", "ki_reserve_tage": "2", "ki_hochsee_sm": "400", "ki_schwelle_teu": "120",
		"ki_last_pm": "1500", "ki_ruhe_s": "86400", "ki_heimathafen_ersatz": "1",
		"ki_heimathaefen": [{"besitzer": "2", "hafen": "5"}, {"besitzer": "2", "hafen": "6"}]}
	var p: KiRegeldaten.Pruefung = KiRegeldaten.aus_abschnitt(a, DECKEL_TEU, KAPAZITAET_MAX, STAU_DAUER_S, _regionen())
	assert_array(p.fehler).is_equal([&"ki_takt_s", &"ki_heimathaefen"])
	a["ki_takt_s"] = "3600"
	a["ki_heimathaefen"] = "5"
	p = KiRegeldaten.aus_abschnitt(a, DECKEL_TEU, KAPAZITAET_MAX, STAU_DAUER_S, _regionen())
	assert_array(p.fehler).is_equal([&"ki_heimathaefen"])
