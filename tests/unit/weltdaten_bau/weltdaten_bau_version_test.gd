## Prüft Abdrücke je Version und Kennungsliste des Bauwerkzeugs (Weltdaten Story 021,
## TR-weltdaten-007, TR-weltdaten-003, GDD Regeln 4 und 14, AC-11, AC-12).
extends GdUnitTestSuite


func _welt() -> Dictionary:
	var w: Dictionary = WeltMini.daten()
	w.erase("regeldaten_version")
	w.erase("abdruck")
	return w


func _mantel(version: String = "1", welt: Dictionary = {}) -> String:
	return VersionSpeicher.mantel_bauen(version, {"welt": welt if not welt.is_empty() else _welt()})


# Mantel, wie der Lader ihn liest
func test_mantel_wird_vom_lader_angenommen() -> void:
	var befund: LadeBefund = RegeldatenLader.new().laden(_mantel(), "", "", "")
	assert_object(befund.verstoss_a).is_null()
	assert_int(befund.regeln.version()).is_equal(1)
	assert_int(befund.regeln.welt.distanz(1, 2)).is_equal(60)


func test_mantel_traegt_version_einmal_oben_und_abdruck_im_abschnitt() -> void:
	var m: Dictionary = JSON.parse_string(_mantel())
	assert_str(m["regeldaten_version"]).is_equal("1")
	assert_bool((m["welt"] as Dictionary).has("regeldaten_version")).is_false()
	assert_str((m["welt"] as Dictionary)["abdruck"]).has_length(64)


func test_mantel_ungueltige_version_oder_abschnitt_ist_leer() -> void:
	assert_str(VersionSpeicher.mantel_bauen("1.5", {"welt": _welt()})).is_empty()
	assert_str(VersionSpeicher.mantel_bauen("1", {"welt": 3})).is_empty()


func test_mantel_laesst_eingabe_unveraendert() -> void:
	var w: Dictionary = WeltMini.daten()
	var vorher: Dictionary = w.duplicate(true)
	VersionSpeicher.mantel_bauen("1", {"welt": w})
	assert_dict(w).is_equal(vorher)


# AC 1: gleiche Version, anderer Regeldaten-Wert
func test_gleiche_version_geaenderter_wert_bricht_ab() -> void:
	var gespeichert: String = VersionSpeicher.abdruecke_pruefen("", _mantel()).text
	var w: Dictionary = _welt()
	((w["distanzen"] as Array)[0] as Dictionary)["distanz"] = "70"
	var erg: VersionSpeicher.Ergebnis = VersionSpeicher.abdruecke_pruefen(gespeichert, _mantel("1", w))
	assert_bool(erg.ist_ok()).is_false()
	assert_str(erg.fehler[0]).contains("welt")
	assert_str(erg.text).is_equal(gespeichert)


# AC 1: neue Version besteht und ergänzt; alter Eintrag bleibt
func test_neue_version_besteht_und_ergaenzt() -> void:
	var gespeichert: String = VersionSpeicher.abdruecke_pruefen("", _mantel()).text
	var w: Dictionary = _welt()
	((w["distanzen"] as Array)[0] as Dictionary)["distanz"] = "70"
	var erg: VersionSpeicher.Ergebnis = VersionSpeicher.abdruecke_pruefen(gespeichert, _mantel("2", w))
	assert_bool(erg.ist_ok()).is_true()
	var versionen: Array = (JSON.parse_string(erg.text) as Dictionary)["versionen"]
	assert_int(versionen.size()).is_equal(2)
	assert_dict(versionen[0]).is_equal((JSON.parse_string(gespeichert) as Dictionary)["versionen"][0])


func test_gleicher_inhalt_gleiche_version_besteht_ohne_aenderung() -> void:
	var gespeichert: String = VersionSpeicher.abdruecke_pruefen("", _mantel()).text
	var erg: VersionSpeicher.Ergebnis = VersionSpeicher.abdruecke_pruefen(gespeichert, _mantel())
	assert_bool(erg.ist_ok()).is_true()
	assert_str(erg.text).is_equal(gespeichert)


func test_neuer_oder_fehlender_abschnitt_bei_gleicher_version_bricht_ab() -> void:
	var gespeichert: String = VersionSpeicher.abdruecke_pruefen("", _mantel()).text
	var mehr: String = VersionSpeicher.mantel_bauen("1", {"welt": _welt(), "kern": {"x": "1"}})
	assert_bool(VersionSpeicher.abdruecke_pruefen(gespeichert, mehr).ist_ok()).is_false()
	var mit_kern: String = VersionSpeicher.abdruecke_pruefen("", mehr).text
	assert_bool(VersionSpeicher.abdruecke_pruefen(mit_kern, _mantel()).ist_ok()).is_false()


func test_version_1_0_und_1_gelten_als_dieselbe_version() -> void:
	var gespeichert: String = VersionSpeicher.abdruecke_pruefen("", _mantel("1")).text
	var w: Dictionary = _welt()
	((w["distanzen"] as Array)[0] as Dictionary)["distanz"] = "70"
	assert_bool(VersionSpeicher.abdruecke_pruefen(gespeichert, _mantel("1.0", w)).ist_ok()).is_false()


# AC 2: Darstellung, Texte, Werkzeug-Konstanten, Reihenfolge bleiben ohne Wirkung
func test_reihenfolge_in_der_datei_aendert_abdruck_nicht() -> void:
	var gespeichert: String = VersionSpeicher.abdruecke_pruefen("", _mantel()).text
	var w: Dictionary = _welt()
	(w["haefen"] as Array).reverse()
	(w["distanzen"] as Array).reverse()
	assert_bool(VersionSpeicher.abdruecke_pruefen(gespeichert, _mantel("1", w)).ist_ok()).is_true()


func test_werkzeug_konstanten_liegen_ausserhalb_des_abschnitts() -> void:
	# Sie liegen in `werkzeug.json`, nie im Abschnitt `welt` (Darstellungs- und Textdateien
	# gibt es noch nicht; dort gilt dieselbe Trennung, Prüfung in Story 022).
	var konstanten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/weltdaten/werkzeug.json"))
	assert_bool(konstanten.is_empty()).is_false()
	for schluessel: String in konstanten.keys():
		assert_bool(_welt().has(schluessel)).is_false()


func test_version_und_abdruck_im_abschnitt_aendern_den_abdruck_nicht() -> void:
	# Ein veralteter Abdruck oder eine fremde Version im Abschnitt zählt nicht; das bleibt
	# die einzige Art, wie Kopf-Felder den Abdruck berühren könnten.
	var rein: Dictionary = VersionSpeicher.abdruecke_aus_mantel(_mantel())
	var w: Dictionary = _welt()
	w["abdruck"] = "veraltet"
	w["regeldaten_version"] = "99"
	assert_dict(VersionSpeicher.abdruecke_aus_mantel(_mantel("1", w))).is_equal(rein)


func test_neue_version_mit_gleichem_inhalt_besteht_mit_gleichem_abdruck() -> void:
	# Nur die Version springt; Inhalt und Abdruck bleiben gleich: bestehende Version 1 bleibt
	# unverändert, Version 2 wird angehängt.
	var gespeichert: String = VersionSpeicher.abdruecke_pruefen("", _mantel("1")).text
	var erg: VersionSpeicher.Ergebnis = VersionSpeicher.abdruecke_pruefen(gespeichert, _mantel("2"))
	assert_bool(erg.ist_ok()).is_true()
	var versionen: Array = (JSON.parse_string(erg.text) as Dictionary)["versionen"]
	assert_dict(versionen[1]["abdruecke"]).is_equal(versionen[0]["abdruecke"])


func test_darstellung_im_abschnitt_aendert_den_abdruck() -> void:
	# Gegenprobe: Was im Abschnitt steht, zählt. Darum darf Darstellung nie hinein.
	var w: Dictionary = _welt()
	w["darstellung_probe"] = {"x": "1"}
	assert_that(VersionSpeicher.abdruecke_aus_mantel(_mantel("1", w))).is_not_equal(
			VersionSpeicher.abdruecke_aus_mantel(_mantel()))


func test_name_key_aendert_den_abdruck() -> void:
	# Der Schlüssel zählt zu den Regeldaten (GDD Regel 7), der Text steht außerhalb.
	var a: Dictionary = VersionSpeicher.abdruecke_aus_mantel(_mantel())
	var w: Dictionary = _welt()
	((w["regionen"] as Array)[0] as Dictionary)["name_key"] = "region.anders"
	assert_that(VersionSpeicher.abdruecke_aus_mantel(_mantel("1", w))).is_not_equal(a)


func test_defekte_abdruecke_datei_bricht_ab() -> void:
	assert_bool(VersionSpeicher.abdruecke_pruefen("kein json", _mantel()).ist_ok()).is_false()
	assert_bool(VersionSpeicher.abdruecke_pruefen("{}", _mantel()).ist_ok()).is_false()
	assert_bool(VersionSpeicher.abdruecke_pruefen("", "kein mantel").ist_ok()).is_false()


# AC 3: Kennungen
func test_neue_kennungen_bestehen_und_werden_ergaenzt() -> void:
	var erg: VersionSpeicher.Ergebnis = VersionSpeicher.kennungen_pruefen("", _welt())
	assert_bool(erg.ist_ok()).is_true()
	var k: Dictionary = (JSON.parse_string(erg.text) as Dictionary)["kennungen"]
	assert_dict(k["hafen"]).is_equal({"1": "aktiv", "2": "aktiv", "3": "aktiv", "4": "aktiv"})
	assert_dict(k["region"]).is_equal({"1": "aktiv", "2": "aktiv"})


func test_entfernte_kennung_wird_vermerkt_und_neu_vergeben_bricht_ab() -> void:
	var voll: String = VersionSpeicher.kennungen_pruefen("", _welt()).text
	var w: Dictionary = _welt()
	var haefen: Array = w["haefen"]
	var vierter: Dictionary = haefen.pop_back()
	var ohne: VersionSpeicher.Ergebnis = VersionSpeicher.kennungen_pruefen(voll, w)
	assert_bool(ohne.ist_ok()).is_true()
	var k: Dictionary = (JSON.parse_string(ohne.text) as Dictionary)["kennungen"]
	assert_str(k["hafen"]["4"]).is_equal("entfernt")
	haefen.append(vierter)
	var wieder: VersionSpeicher.Ergebnis = VersionSpeicher.kennungen_pruefen(ohne.text, w)
	assert_bool(wieder.ist_ok()).is_false()
	assert_str(wieder.fehler[0]).contains("hafen").contains("4")
	assert_str(wieder.text).is_equal(ohne.text)


func test_nie_vergebene_neue_kennung_neben_entfernter_besteht() -> void:
	var voll: String = VersionSpeicher.kennungen_pruefen("", _welt()).text
	var w: Dictionary = _welt()
	(w["haefen"] as Array).pop_back()
	(w["haefen"] as Array).append({"id": "9", "name_key": "hafen.neu", "region_id": "2", "start_kais": "1"})
	var erg: VersionSpeicher.Ergebnis = VersionSpeicher.kennungen_pruefen(voll, w)
	assert_bool(erg.ist_ok()).is_true()
	var k: Dictionary = (JSON.parse_string(erg.text) as Dictionary)["kennungen"]
	assert_str(k["hafen"]["9"]).is_equal("aktiv")
	assert_str(k["hafen"]["4"]).is_equal("entfernt")


func test_doppelte_und_ungueltige_kennung_bricht_ab() -> void:
	var w: Dictionary = _welt()
	(w["regionen"] as Array).append({"id": "1", "name_key": "region.dup"})
	assert_bool(VersionSpeicher.kennungen_pruefen("", w).ist_ok()).is_false()
	var v: Dictionary = _welt()
	((v["regionen"] as Array)[0] as Dictionary)["id"] = "1.5"
	assert_bool(VersionSpeicher.kennungen_pruefen("", v).ist_ok()).is_false()
	assert_bool(VersionSpeicher.kennungen_pruefen("kein json", _welt()).ist_ok()).is_false()
