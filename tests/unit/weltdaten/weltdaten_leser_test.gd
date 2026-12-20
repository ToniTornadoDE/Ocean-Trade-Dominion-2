## Prüft WeltLeser und Regeldaten (Weltdaten Story 007, GDD Regeln 2, 4, 5, AC-13, AC-19).
extends GdUnitTestSuite


func _leser() -> WeltLeser:
	return WeltLeser.aus_abschnitt(WeltMini.daten_verwuerfelt())


# AC 1
func test_kennungen_aus_verwuerfelter_eingabe_aufsteigend() -> void:
	var leser: WeltLeser = _leser()
	assert_array(Array(leser.haefen())).is_equal([1, 2, 3, 4])
	assert_array(Array(leser.regionen())).is_equal([1, 2])
	assert_array(Array(leser.klassen())).is_equal([1, 2])


# AC 1
func test_distanzpaare_aufsteigend_aus_verwuerfelter_eingabe() -> void:
	var erwartet: Array[Vector2i] = [Vector2i(1, 2), Vector2i(1, 3), Vector2i(1, 4), Vector2i(2, 3), Vector2i(2, 4), Vector2i(3, 4)]
	assert_array(_leser().distanz_paare()).is_equal(erwartet)


# AC 1
func test_aufsteigende_fixture_und_verwuerfelte_geben_dasselbe() -> void:
	var a: WeltLeser = WeltLeser.aus_abschnitt(WeltMini.daten())
	var b: WeltLeser = _leser()
	assert_array(Array(a.haefen())).is_equal(Array(b.haefen()))
	assert_array(a.distanz_paare()).is_equal(b.distanz_paare())


# AC 2
func test_aenderung_einer_packed_rueckgabe_aendert_den_leser_nicht() -> void:
	var leser: WeltLeser = _leser()
	var h: PackedInt64Array = leser.haefen()
	h[0] = 99
	h.append(7)
	assert_array(Array(leser.haefen())).is_equal([1, 2, 3, 4])
	assert_bool(leser.hat_kennung(&"hafen", 99)).is_false()


# AC 2
func test_aenderung_der_paarliste_aendert_den_leser_nicht() -> void:
	var leser: WeltLeser = _leser()
	var p: Array[Vector2i] = leser.distanz_paare()
	p.clear()
	assert_int(leser.distanz_paare().size()).is_equal(6)


# AC 2
func test_leser_hat_keine_schreibende_methode() -> void:
	var erlaubt: Array[String] = ["schluessel", "hat_kennung", "regionen", "haefen", "klassen", "distanz_paare", "distanz", "hat_distanz", "feld", "text_schluessel", "betriebskosten_tag"]
	var skript: GDScript = load("res://src/welt/welt_leser.gd")
	for m: Dictionary in skript.get_script_method_list():
		var name: String = m["name"]
		if not name.begins_with("_") and name != "aus_abschnitt":
			assert_bool(erlaubt.has(name)).override_failure_message("unerwartete Methode: " + name).is_true()


# AC 2
func test_eingabe_und_leser_teilen_keinen_container() -> void:
	var roh: Dictionary = WeltMini.daten()
	var leser: WeltLeser = WeltLeser.aus_abschnitt(roh)
	(roh["haefen"] as Array).clear()
	(roh["distanzen"] as Array).clear()
	assert_int(leser.haefen().size()).is_equal(4)
	assert_int(leser.distanz(1, 2)).is_equal(60)


# AC 3
func test_hat_kennung() -> void:
	var leser: WeltLeser = _leser()
	assert_bool(leser.hat_kennung(&"hafen", 4)).is_true()
	assert_bool(leser.hat_kennung(&"hafen", 5)).is_false()
	assert_bool(leser.hat_kennung(&"hafen", 0)).is_false()
	assert_bool(leser.hat_kennung(&"unbekannt", 1)).is_false()
	assert_bool(leser.hat_kennung(&"region", 2)).is_true()
	assert_bool(leser.hat_kennung(&"klasse", 2)).is_true()
	assert_bool(leser.hat_kennung(&"klasse", 3)).is_false()


# AC 3
func test_distanz_und_feld_liefern_ganzzahlen() -> void:
	var leser: WeltLeser = _leser()
	assert_int(leser.distanz(1, 2)).is_equal(60)
	assert_int(leser.distanz(2, 3)).is_equal(100)
	assert_int(leser.distanz(3, 4)).is_equal(60)
	assert_int(leser.distanz(4, 3)).is_equal(60)
	assert_int(leser.distanz(1, 9)).is_equal(0)
	assert_int(leser.feld(&"hafen", 3, &"region_id")).is_equal(2)
	assert_int(leser.feld(&"klasse", 2, &"kapazitaet")).is_equal(400)
	assert_int(leser.feld(&"klasse", 1, &"geschwindigkeit")).is_equal(1200)
	assert_int(leser.feld(&"hafen", 9, &"region_id")).is_equal(0)
	assert_int(leser.feld(&"hafen", 1, &"gibt_es_nicht")).is_equal(0)
	assert_int(leser.feld(&"hafen", 1, &"name_key")).is_equal(0)


func test_regeldaten_haelt_version_und_welt() -> void:
	var leser: WeltLeser = _leser()
	var regeln: Regeldaten = Regeldaten.new(1, leser)
	assert_int(regeln.version()).is_equal(1)
	assert_object(regeln.welt).is_same(leser)
	assert_object(regeln.abschnitt(&"welt")).is_same(leser)
	assert_object(regeln.abschnitt(&"unbekannt")).is_null()
	assert_that((regeln.abschnitt(&"welt") as RegelLeser).schluessel()).is_equal(&"welt")


func test_leere_regeldaten_haben_keinen_abschnitt() -> void:
	var leer: Regeldaten = Regeldaten.new()
	assert_int(leer.version()).is_equal(0)
	assert_object(leer.welt).is_null()
	assert_object(leer.abschnitt(&"welt")).is_null()


func test_weltleser_ist_ein_regel_leser() -> void:
	assert_bool(_leser() is RegelLeser).is_true()
