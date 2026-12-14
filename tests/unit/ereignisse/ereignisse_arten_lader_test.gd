## Prüft die Liste `ereignisarten` im Abschnitt `ereignisse`: Weitergabe der Phasen an `Regeldaten.ereignisphasen()` und die
## Ladeprüfung nach ADR-0005 Abschnitt 5 (doppelte ID oder Name, Phase 255, ID 65535, fehlender Name). Story 013 AC-B1.
extends GdUnitTestSuite

const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"


func _arten(eintraege: Array) -> Array:
	var liste: Array = []
	for e: Array in eintraege:
		liste.append({"name": e[0], "id": e[1], "phase": e[2]})
	return liste


func _laden(arten: Variant) -> LadeBefund:
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EV_R0_PFAD)) as Dictionary
	if arten != null:
		ev["ereignisarten"] = arten
	var welt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	welt.erase("regeldaten_version")
	var b: Dictionary = {"regeldaten_version": "1", "welt": welt, "ereignisse": AbdruckHelfer.mit_abdruck(ev)}
	return RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")


func _gueltig() -> Array:
	return _arten([["ereignis_planen", "40", "3"], ["ereignis_beginn", "41", "4"], ["ereignis_ende", "42", "4"]])


func _verstoss(arten: Array, art: StringName, feld: StringName, kennung: String) -> void:
	var b: LadeBefund = _laden(arten)
	assert_bool(b.ist_gueltig()).is_false()
	assert_object(b.verstoss_a).is_not_null()
	assert_str(str(b.verstoss_a.art)).is_equal(str(art))
	assert_str(str(b.verstoss_a.feld)).is_equal(str(feld))
	assert_str(b.verstoss_a.kennung).is_equal(kennung)
	assert_str(str(b.verstoss_a.abschnitt)).is_equal("ereignisse")


func test_phasen_kommen_aus_der_liste_in_die_regeldaten() -> void:
	var b: LadeBefund = _laden(_gueltig())
	assert_bool(b.ist_gueltig()).is_true()
	var phasen: Dictionary = b.regeln.ereignisphasen()
	assert_int(phasen.size()).is_equal(3)
	assert_int(phasen[&"ereignis_planen"] as int).is_equal(3)
	assert_int(phasen[&"ereignis_beginn"] as int).is_equal(4)
	assert_int(phasen[&"ereignis_ende"] as int).is_equal(4)


func test_ohne_liste_sind_die_phasen_leer_und_die_daten_gueltig() -> void:
	var b: LadeBefund = _laden(null)
	assert_bool(b.ist_gueltig()).is_true()
	assert_dict(b.regeln.ereignisphasen()).is_empty()


func test_echte_regeldaten_geben_die_drei_phasen_weiter() -> void:
	var b: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(b.ist_gueltig()).is_true()
	var phasen: Dictionary = b.regeln.ereignisphasen()
	assert_int(phasen[&"ereignis_planen"] as int).is_equal(3)
	assert_int(phasen[&"ereignis_beginn"] as int).is_equal(4)
	assert_int(phasen[&"ereignis_ende"] as int).is_equal(4)


func test_doppelte_id_ist_ein_verstoss() -> void:
	_verstoss(_arten([["ereignis_planen", "40", "3"], ["ereignis_beginn", "40", "4"]]), Verstoss.ART_KENNUNG, &"id", "ereignis_beginn")


func test_doppelter_name_ist_ein_verstoss() -> void:
	_verstoss(_arten([["ereignis_planen", "40", "3"], ["ereignis_planen", "41", "4"]]), Verstoss.ART_KENNUNG, &"name", "ereignis_planen")


func test_phase_255_ist_ein_verstoss() -> void:
	_verstoss(_arten([["ereignis_planen", "40", "255"]]), Verstoss.ART_BEREICH, &"phase", "ereignis_planen")


func test_phase_254_ist_gueltig_und_phase_0_auch() -> void:
	var b: LadeBefund = _laden(_arten([["ereignis_planen", "40", "254"], ["ereignis_beginn", "41", "0"]]))
	assert_bool(b.ist_gueltig()).is_true()
	assert_int(b.regeln.ereignisphasen()[&"ereignis_planen"] as int).is_equal(254)


func test_negative_phase_ist_ein_verstoss() -> void:
	_verstoss(_arten([["ereignis_planen", "40", "-1"]]), Verstoss.ART_BEREICH, &"phase", "ereignis_planen")


func test_id_65535_ist_ein_verstoss() -> void:
	_verstoss(_arten([["ereignis_planen", "65535", "3"]]), Verstoss.ART_KENNUNG, &"id", "ereignis_planen")


func test_id_ueber_65535_ist_ein_bereichsverstoss() -> void:
	_verstoss(_arten([["ereignis_planen", "65536", "3"]]), Verstoss.ART_BEREICH, &"id", "ereignis_planen")


func test_id_65534_ist_gueltig() -> void:
	assert_bool(_laden(_arten([["ereignis_planen", "65534", "3"]])).ist_gueltig()).is_true()


func test_fehlender_oder_leerer_name_ist_ein_verstoss() -> void:
	_verstoss([{"id": "40", "phase": "3"}], Verstoss.ART_FELD_FEHLT, &"name", "#0")
	_verstoss(_arten([["", "40", "3"]]), Verstoss.ART_FELD_FEHLT, &"name", "")


func test_fehlende_id_oder_phase_ist_ein_verstoss() -> void:
	_verstoss([{"name": "a", "phase": "3"}], Verstoss.ART_FELD_FEHLT, &"id", "a")
	_verstoss([{"name": "a", "id": "40"}], Verstoss.ART_FELD_FEHLT, &"phase", "a")


func test_zahl_ohne_ganzzahlgrammatik_ist_ein_verstoss() -> void:
	_verstoss(_arten([["a", "4.5", "3"]]), Verstoss.ART_NICHT_GANZZAHLIG, &"id", "a")
	_verstoss(_arten([["a", "40", "x"]]), Verstoss.ART_NICHT_GANZZAHLIG, &"phase", "a")


func test_leere_oder_falsche_liste_ist_ein_verstoss() -> void:
	var leer: LadeBefund = _laden([])
	assert_str(str(leer.verstoss_a.art)).is_equal(str(Verstoss.ART_TABELLE_LEER))
	var falsch: LadeBefund = _laden("x")
	assert_str(str(falsch.verstoss_a.art)).is_equal(str(Verstoss.ART_FELD_FEHLT))


func test_ungueltige_liste_liefert_keine_regeln() -> void:
	var b: LadeBefund = _laden(_arten([["a", "40", "255"]]))
	assert_object(b.regeln).is_null()
	assert_object(b.ereignis_regeln).is_null()
