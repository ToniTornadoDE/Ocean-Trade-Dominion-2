## Prüft die Liste `kommandoarten` im Abschnitt `ereignisse`: Weitergabe an `Regeldaten.kommandoart_nummern()` und
## `Regeldaten.ereignisart_ids()` sowie die Ladeprüfung nach ADR-0005 Abschnitt 4 (doppelte Nummer oder doppelter Name,
## Bereich 0 bis 65 535, fehlender Name, leere Liste). Fix: Kern.ereignis_tabellen_setzen ohne Aufrufer im Spiel.
extends GdUnitTestSuite

const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"


func _kommandos(eintraege: Array) -> Array:
	var liste: Array = []
	for e: Array in eintraege:
		liste.append({"name": e[0], "nummer": e[1]})
	return liste


func _laden(kommandos: Variant) -> LadeBefund:
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EV_R0_PFAD)) as Dictionary
	ev["ereignisarten"] = [{"name": "ereignis_planen", "id": "40", "phase": "3"}]
	if kommandos != null:
		ev["kommandoarten"] = kommandos
	var welt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	welt.erase("regeldaten_version")
	var b: Dictionary = {"regeldaten_version": "1", "welt": welt, "ereignisse": AbdruckHelfer.mit_abdruck(ev)}
	return RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")


func _verstoss(kommandos: Variant, art: StringName, feld: StringName, kennung: String) -> void:
	var b: LadeBefund = _laden(kommandos)
	assert_bool(b.ist_gueltig()).is_false()
	assert_object(b.verstoss_a).is_not_null()
	assert_str(str(b.verstoss_a.art)).is_equal(str(art))
	assert_str(str(b.verstoss_a.feld)).is_equal(str(feld))
	assert_str(b.verstoss_a.kennung).is_equal(kennung)
	assert_str(str(b.verstoss_a.abschnitt)).is_equal("ereignisse")


func test_nummern_und_ids_kommen_aus_den_listen_in_die_regeldaten() -> void:
	var b: LadeBefund = _laden(_kommandos([["takt_setzen", "1"], ["linie_kaufen", "40"]]))
	assert_bool(b.ist_gueltig()).is_true()
	assert_dict(b.regeln.kommandoart_nummern()).is_equal({&"takt_setzen": 1, &"linie_kaufen": 40})
	assert_dict(b.regeln.ereignisart_ids()).is_equal({&"ereignis_planen": 40})


func test_ohne_liste_sind_die_nummern_leer_und_die_daten_gueltig() -> void:
	var b: LadeBefund = _laden(null)
	assert_bool(b.ist_gueltig()).is_true()
	assert_dict(b.regeln.kommandoart_nummern()).is_empty()


func test_echte_regeldaten_tragen_die_zehn_kommandoarten_aus_adr_0005() -> void:
	var b: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(b.ist_gueltig()).is_true()
	var n: Dictionary = b.regeln.kommandoart_nummern()
	assert_int(n.size()).is_equal(10)
	assert_int(n[&"linie_kaufen"] as int).is_equal(40)
	assert_int(n[&"region_erschliessen"] as int).is_equal(43)
	assert_bool(b.regeln.ereignisart_ids().has(&"stichtag")).is_true()


func test_leere_liste_ist_ein_verstoss() -> void:
	_verstoss([], Verstoss.ART_TABELLE_LEER, &"kommandoarten", "")


func test_doppelte_nummer_ist_ein_verstoss() -> void:
	_verstoss(_kommandos([["takt_setzen", "1"], ["linie_aufloesen", "1"]]), Verstoss.ART_KENNUNG, &"nummer",
			"linie_aufloesen")


func test_doppelter_name_ist_ein_verstoss() -> void:
	_verstoss(_kommandos([["takt_setzen", "1"], ["takt_setzen", "2"]]), Verstoss.ART_KENNUNG, &"name", "takt_setzen")


func test_nummer_65536_ist_ein_verstoss_65535_und_0_sind_gueltig() -> void:
	_verstoss(_kommandos([["takt_setzen", "65536"]]), Verstoss.ART_BEREICH, &"nummer", "takt_setzen")
	var b: LadeBefund = _laden(_kommandos([["takt_setzen", "65535"], ["linie_aufloesen", "0"]]))
	assert_bool(b.ist_gueltig()).is_true()


func test_fehlender_name_ist_ein_verstoss() -> void:
	_verstoss([{"nummer": "1"}], Verstoss.ART_FELD_FEHLT, &"name", "#0")


func test_nummer_ohne_ganzzahl_ist_ein_verstoss() -> void:
	_verstoss(_kommandos([["takt_setzen", "1.5"]]), Verstoss.ART_NICHT_GANZZAHLIG, &"nummer", "takt_setzen")
