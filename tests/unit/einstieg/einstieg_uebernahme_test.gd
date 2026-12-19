## Prüft die Logik der Übernahme nach der Gründung und die Abbildung "leer im Tab" ohne Host (einstieg/010; GDD Einstieg
## Regel 2 und 4). Reine Logik: Meldungen von Spielstand, Kern und Blatt in jeder Reihenfolge.
extends GdUnitTestSuite

var _teil1: int = 0
var _ruhe: int = 0


func _einstieg(code: StringName, ist_app: bool, teil1_fertig: bool) -> Einstieg:
	var e: Einstieg = Einstieg.new()
	e.ist_app = ist_app
	e.fortschritt = EinstiegFortschritt.new()
	e.fortschritt.teil1_setzen(teil1_fertig)
	_teil1 = 0
	_ruhe = 0
	e.teil1_beginnt.connect(func() -> void: _teil1 += 1)
	e.ruhe_erreicht.connect(func() -> void: _ruhe += 1)
	e.auf_ladeergebnis(code)
	return e


func test_leer_im_tab_ist_l3_und_kein_programmfehler() -> void:
	var e: Einstieg = _einstieg(&"L2", false, false)
	assert_bool(e.ist_programmfehler()).is_false()
	assert_str(String(e.wahl().code)).is_equal("L3")
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.ANLEITUNG)
	assert_str(String(e.zustand())).is_equal("anleitung")


func test_leer_in_der_app_bleibt_l2_mit_gruendungsblatt() -> void:
	var e: Einstieg = _einstieg(&"L2", true, false)
	assert_str(String(e.wahl().code)).is_equal("L2")
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)


func test_anleitung_verlassen_oeffnet_das_gruendungsblatt_nur_aus_der_anleitung() -> void:
	var e: Einstieg = _einstieg(&"L2", false, false)
	assert_bool(e.anleitung_verlassen()).is_true()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
	assert_str(String(e.zustand())).is_equal("gruendung")
	assert_bool(e.anleitung_verlassen()).is_false()


func test_tab_gruendung_uebernimmt_nach_anleitung_mit_teil1() -> void:
	var e: Einstieg = _einstieg(&"L2", false, false)
	e.anleitung_verlassen()
	e.welt_angelegt(&"ok")
	e.kern_ist_live()
	assert_int(_teil1).is_equal(0)
	e.gruendung_blatt_abgeglitten()
	assert_int(_teil1).is_equal(1)


func test_welt_bestaetigt_vor_dem_abgleiten_des_blatts_uebernimmt_erst_danach() -> void:
	var e: Einstieg = _einstieg(&"L2", true, true)
	e.welt_angelegt(&"ok")
	e.kern_ist_live()
	assert_int(_ruhe).is_equal(0)
	e.gruendung_blatt_abgeglitten()
	assert_int(_ruhe).is_equal(1)
	assert_str(String(e.zustand())).is_equal("bereit")


func test_ohne_welt_bestaetigung_keine_uebernahme() -> void:
	var e: Einstieg = _einstieg(&"L2", true, false)
	e.gruendung_blatt_abgeglitten()
	e.kern_ist_live()
	assert_int(_teil1 + _ruhe).is_equal(0)


func test_nicht_verfuegbar_zaehlt_wie_ok() -> void:
	var e: Einstieg = _einstieg(&"L2", true, false)
	e.gruendung_blatt_abgeglitten()
	e.welt_angelegt(&"nicht_verfuegbar")
	e.kern_ist_live()
	assert_int(_teil1).is_equal(1)


func test_zweites_welt_angelegt_nach_uebernahme_aendert_nichts() -> void:
	var e: Einstieg = _einstieg(&"L2", true, false)
	e.gruendung_blatt_abgeglitten()
	e.welt_angelegt(&"ok")
	e.kern_ist_live()
	var zustaende: Array[StringName] = []
	e.zustand_gewechselt.connect(func(z: StringName) -> void: zustaende.append(z))
	e.welt_angelegt(&"gescheitert")
	e.welt_angelegt(&"ok")
	assert_array(zustaende).is_empty()
	assert_str(String(e.zustand())).is_equal("teil1")
	assert_int(_teil1).is_equal(1)


func test_ladeergebnis_wartet_auf_die_anzeigeart_statt_still_tab() -> void:
	var bekannt: Array[bool] = [false]
	var e: Einstieg = Einstieg.new()
	e.anzeigeart_bekannt_quelle = func() -> bool: return bekannt[0]
	e.ist_app_quelle = func() -> bool: return true
	e.auf_ladeergebnis(&"L2")
	assert_bool(e.ist_verteilt()).is_false()
	assert_bool(e.ist_programmfehler()).is_false()
	bekannt[0] = true
	e.anzeigeart_gemeldet()
	assert_str(String(e.wahl().code)).is_equal("L2")
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)


func test_ist_ios_folgt_der_quelle_und_ist_ohne_quelle_false() -> void:
	var e: Einstieg = Einstieg.new()
	assert_bool(e.ist_ios()).is_false()
	e.ist_ios_quelle = func() -> bool: return true
	assert_bool(e.ist_ios()).is_true()
