## Zustand „Teil 1“ des Einstiegs nach Gründung, Laden und ohne Speicher (einstieg/015, 016; GDD Einstieg Regel 4,
## States and Transitions, AC-15, AC-16; EI-UX-AC-29).
extends GdUnitTestSuite


func _neu(code: StringName, teil1_fertig: bool = false) -> Einstieg:
	var e: Einstieg = Einstieg.new()
	e.ist_app = true
	e.fortschritt = EinstiegFortschritt.new()
	e.fortschritt.teil1_setzen(teil1_fertig)
	e.auf_ladeergebnis(code)
	return e


func _ohne_speicher(teil1_fertig: bool = false) -> Einstieg:
	var e: Einstieg = _neu(&"L10", teil1_fertig)
	e.sheet_schliessen()
	e.kern_ist_live()
	return e


func test_ohne_speicher_steht_teil_1_erst_nach_live_und_abgeglittenem_blatt_an() -> void:
	var e: Einstieg = _ohne_speicher()
	assert_bool(e.teil1_steht_an()).is_false()
	assert_bool(e.teil1_beginnen()).is_false()

	e.gruendung_blatt_abgeglitten()

	assert_str(String(e.zustand())).is_equal("ohne_speicher")
	assert_bool(e.teil1_steht_an()).is_true()
	assert_bool(e.teil1_beginnen()).is_true()
	assert_str(String(e.zustand())).is_equal("teil1")


func test_ohne_speicher_fuehrt_das_ende_zurueck_und_das_blatt_bleibt_gesperrt() -> void:
	var e: Einstieg = _ohne_speicher()
	e.gruendung_blatt_abgeglitten()
	e.teil1_beginnen()
	assert_bool(e.darf_gruendungsblatt_oeffnen()).is_false()
	assert_bool(e.neue_welt_bei_bestehender_welt()).is_false()

	e.teil1_beenden()

	assert_str(String(e.zustand())).is_equal("ohne_speicher")
	assert_bool(e.fortschritt.teil1_fertig()).is_true()
	assert_bool(e.teil1_steht_an()).is_false()
	assert_bool(e.darf_gruendungsblatt_oeffnen()).is_false()


func test_ohne_speicher_mit_fertigem_teil_1_steht_nichts_an() -> void:
	var e: Einstieg = _ohne_speicher(true)
	e.gruendung_blatt_abgeglitten()
	assert_bool(e.teil1_steht_an()).is_false()


func test_nach_dem_laden_steht_teil_1_nur_ohne_fertig_an() -> void:
	assert_bool(_neu(&"L1", true).teil1_steht_an()).is_false()
	var e: Einstieg = _neu(&"L1")
	assert_str(String(e.zustand())).is_equal("bereit")
	assert_bool(e.teil1_steht_an()).is_true()
	assert_bool(e.teil1_beginnen()).is_true()
	assert_str(String(e.zustand())).is_equal("teil1")


func test_abbruch_laesst_die_werte_und_teil_1_steht_wieder_an() -> void:
	var e: Einstieg = _neu(&"L1")
	e.teil1_beginnen()

	e.teil1_abbrechen()

	assert_str(String(e.zustand())).is_equal("bereit")
	assert_bool(e.fortschritt.teil1_fertig()).is_false()
	assert_bool(e.fortschritt.teil2_fertig()).is_false()
	assert_bool(e.teil1_steht_an()).is_true()


func test_bei_meldung_und_gescheiterter_gruendung_steht_nichts_an() -> void:
	assert_bool(_neu(&"L4").teil1_steht_an()).is_false()
	var e: Einstieg = _neu(&"L2")
	e.welt_angelegt(&"gescheitert")
	e.sheet_schliessen()
	e.kern_ist_live()
	assert_bool(e.teil1_steht_an()).is_false()
