## Prüft Lader Stufe 1 und den Anfang von Stufe 2 (Weltdaten Story 008, GDD Regel 13, AC-14, AC-18, AC-21).
## `M` gilt als Abschnitt samt Kopf; `_buendel` packt ihn in den Mantel aus ADR-0004 Abschnitt 1.
extends GdUnitTestSuite


# Mantel `{regeldaten_version, welt: {abdruck, ...}}` als Text; der Abschnitt trägt `abdruck` aus `mit_abdruck`.
func _buendel(welt_roh: Dictionary) -> String:
	var abschnitt: Dictionary = AbdruckHelfer.mit_abdruck(welt_roh)
	abschnitt.erase("regeldaten_version")
	return JSON.stringify({"regeldaten_version": "1", "welt": abschnitt})


func _laden(text: String) -> LadeBefund:
	return RegeldatenLader.new().laden(text, "", "", "")


func _verstoss(befund: LadeBefund, art: StringName) -> void:
	assert_object(befund.regeln).is_null()
	assert_object(befund.verstoss_a).is_not_null()
	assert_that(befund.verstoss_a.art).is_equal(art)


func test_gueltiges_m_liefert_regeldaten() -> void:
	var befund: LadeBefund = _laden(_buendel(WeltMini.daten()))
	assert_object(befund.verstoss_a).is_null()
	assert_bool(befund.ist_gueltig()).is_true()
	assert_int(befund.regeln.version()).is_equal(1)
	assert_int(befund.regeln.welt.distanz(1, 2)).is_equal(60)


# AC 1
func test_distanz_ohne_angepassten_abdruck_ist_abdruck_verstoss() -> void:
	var abschnitt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	abschnitt.erase("regeldaten_version")
	((abschnitt["distanzen"] as Array)[0] as Dictionary)["distanz"] = "70"
	var befund: LadeBefund = _laden(JSON.stringify({"regeldaten_version": "1", "welt": abschnitt}))
	_verstoss(befund, &"abdruck")
	assert_int(befund.verstoss_a.stufe).is_equal(1)
	assert_that(befund.verstoss_a.abschnitt).is_equal(&"welt")


# AC 1
func test_fehlender_abdruck_ist_abdruck_verstoss() -> void:
	var abschnitt: Dictionary = WeltMini.daten()
	abschnitt.erase("regeldaten_version")
	abschnitt.erase("abdruck")
	_verstoss(_laden(JSON.stringify({"regeldaten_version": "1", "welt": abschnitt})), &"abdruck")


func test_kein_json_objekt_ist_format_verstoss() -> void:
	_verstoss(_laden("[1, 2"), &"format")


# AC 2
func test_distanz_65_5_ist_nicht_ganzzahlig_ohne_rundung() -> void:
	var m: Dictionary = WeltMini.daten()
	((m["distanzen"] as Array)[0] as Dictionary)["distanz"] = "65.5"
	var befund: LadeBefund = _laden(_buendel(m))
	_verstoss(befund, &"nicht_ganzzahlig")
	assert_int(befund.verstoss_a.stufe).is_equal(2)
	assert_that(befund.verstoss_a.feld).is_equal(&"distanz")
	assert_str(befund.verstoss_a.kennung).is_equal("1:2")


# AC 2
func test_distanz_65_0_wird_als_65_gelesen() -> void:
	var m: Dictionary = WeltMini.daten()
	((m["distanzen"] as Array)[0] as Dictionary)["distanz"] = "65.0"
	var befund: LadeBefund = _laden(_buendel(m))
	assert_object(befund.verstoss_a).is_null()
	assert_int(befund.regeln.welt.distanz(1, 2)).is_equal(65)


func test_rohe_json_zahl_ist_nicht_ganzzahlig() -> void:
	var text: String = _buendel(WeltMini.daten())
	var bundle: Dictionary = JSON.parse_string(text)
	var m: Dictionary = (bundle["welt"] as Dictionary).duplicate(true)
	((m["haefen"] as Array)[0] as Dictionary)["start_kais"] = 1.0
	var befund: LadeBefund = _laden(_buendel(m))
	_verstoss(befund, &"nicht_ganzzahlig")
	assert_that(befund.verstoss_a.feld).is_equal(&"start_kais")
	assert_str(befund.verstoss_a.kennung).is_equal("1")


# AC 3
func test_schiffsklasse_ohne_kaufpreis_ist_feld_fehlt() -> void:
	var m: Dictionary = WeltMini.daten()
	((m["schiffsklassen"] as Array)[1] as Dictionary).erase("kaufpreis")
	var befund: LadeBefund = _laden(_buendel(m))
	_verstoss(befund, &"feld_fehlt")
	assert_that(befund.verstoss_a.feld).is_equal(&"kaufpreis")
	assert_str(befund.verstoss_a.kennung).is_equal("2")
	assert_that(befund.verstoss_a.abschnitt).is_equal(&"welt")


# AC 3
func test_leere_haefen_tabelle_ist_tabelle_leer() -> void:
	var m: Dictionary = WeltMini.daten()
	m["haefen"] = []
	var befund: LadeBefund = _laden(_buendel(m))
	_verstoss(befund, &"tabelle_leer")
	assert_that(befund.verstoss_a.feld).is_equal(&"haefen")


# Regel 13: tabelle_leer vor feld_fehlt vor nicht_ganzzahlig
func test_reihenfolge_leer_vor_fehlt_vor_zahl() -> void:
	var m: Dictionary = WeltMini.daten()
	((m["schiffsklassen"] as Array)[0] as Dictionary).erase("kaufpreis")
	((m["distanzen"] as Array)[0] as Dictionary)["distanz"] = "65.5"
	_verstoss(_laden(_buendel(m)), &"feld_fehlt")
	m["regionen"] = []
	_verstoss(_laden(_buendel(m)), &"tabelle_leer")


func test_eingabe_m_bleibt_unveraendert() -> void:
	var m: Dictionary = WeltMini.daten()
	var vorher: Dictionary = m.duplicate(true)
	_laden(_buendel(m))
	assert_dict(m).is_equal(vorher)


# Entscheidung 3 der Story: Fehlt oder ist die Bündelversion ungültig, meldet Stufe 2 mit leerem Abschnitt.
func test_fehlende_regeldaten_version_ist_feld_fehlt_ohne_abschnitt() -> void:
	var abschnitt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	abschnitt.erase("regeldaten_version")
	var befund: LadeBefund = _laden(JSON.stringify({"welt": abschnitt}))
	_verstoss(befund, &"feld_fehlt")
	assert_int(befund.verstoss_a.stufe).is_equal(2)
	assert_that(befund.verstoss_a.feld).is_equal(&"regeldaten_version")
	assert_that(befund.verstoss_a.abschnitt).is_equal(&"")


func test_gebrochene_regeldaten_version_ist_nicht_ganzzahlig() -> void:
	var abschnitt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	abschnitt.erase("regeldaten_version")
	var befund: LadeBefund = _laden(JSON.stringify({"regeldaten_version": "1.5", "welt": abschnitt}))
	_verstoss(befund, &"nicht_ganzzahlig")
	assert_that(befund.verstoss_a.feld).is_equal(&"regeldaten_version")


func test_fehlender_abschnitt_welt_ist_abdruck_verstoss() -> void:
	var befund: LadeBefund = _laden(JSON.stringify({"regeldaten_version": "1"}))
	_verstoss(befund, &"abdruck")
	assert_that(befund.verstoss_a.abschnitt).is_equal(&"welt")
