## Prüft die Wege über „neue Welt“ und das Abbrechen im Einstieg ohne Host (identitaet/011; GDD Reederei-Identität
## Regeln 2 und 7, States „Laden gescheitert“ und „Gründung“). Reine Logik: kein Knoten, kein Speicher.
extends GdUnitTestSuite

var _bildschirme: Array[Verteilung.Bildschirm] = []
var _zustaende: Array[StringName] = []


func _einstieg(code: StringName, live: bool = true) -> Einstieg:
	var e: Einstieg = Einstieg.new()
	e.ist_app = true
	e.fortschritt = EinstiegFortschritt.new()
	e.fortschritt.teil1_setzen(true)
	_bildschirme.clear()
	_zustaende.clear()
	e.bildschirm_gewechselt.connect(func(b: Verteilung.Bildschirm) -> void: _bildschirme.append(b))
	e.zustand_gewechselt.connect(func(z: StringName) -> void: _zustaende.append(z))
	e.auf_ladeergebnis(code)
	if live:
		e.kern_ist_live()
	return e


func test_der_fall_ist_vor_jeder_wahl_leer() -> void:
	assert_int(_einstieg(&"L2").gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)
	assert_int(Einstieg.new().gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)


func test_neue_welt_aus_der_meldung_oeffnet_das_blatt_im_fall_laden_gescheitert() -> void:
	for code: StringName in [&"L4", &"L5", &"L6"]:
		var e: Einstieg = _einstieg(code)
		assert_bool(e.neue_welt_waehlen()).is_true()
		assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
		assert_str(String(e.zustand())).is_equal("gruendung")
		assert_int(e.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LADEN_GESCHEITERT)
		assert_array(_bildschirme).is_equal([Verteilung.Bildschirm.GRUENDUNGSBLATT])


func test_neue_welt_gibt_es_nur_mit_dem_knopf_der_meldung() -> void:
	# L7 trägt kein „Neue Welt“; Karte, Anleitung, Uhr-Rückfrage und Blatt öffnen nie über diesen Weg.
	for code: StringName in [&"L7", &"L8", &"L9", &"L1", &"L2", &"L10"]:
		var e: Einstieg = _einstieg(code)
		var vorher: Verteilung.Bildschirm = e.bildschirm()
		assert_bool(e.neue_welt_waehlen()).is_false()
		assert_int(e.bildschirm()).is_equal(vorher)
		assert_int(e.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)
	assert_bool(Einstieg.new().neue_welt_waehlen()).is_false()


func test_abbrechen_fuehrt_aus_laden_gescheitert_zur_meldung_zurueck() -> void:
	var e: Einstieg = _einstieg(&"L6")
	e.neue_welt_waehlen()
	assert_bool(e.gruendung_abbrechen()).is_true()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.MELDUNG)
	assert_str(String(e.zustand())).is_equal("meldung")
	assert_int(e.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)
	assert_bool(e.wahl().hat_knopf(&"neue_welt")).is_true()
	# Die Meldung bietet „neue Welt“ weiter an.
	assert_bool(e.neue_welt_waehlen()).is_true()


func test_neue_welt_bei_bestehender_welt_und_abbrechen_stellen_den_zustand_wieder_her() -> void:
	for teil1_fertig: bool in [true, false]:
		var e: Einstieg = _einstieg(&"L1", false)
		e.fortschritt.teil1_setzen(teil1_fertig)
		e.kern_ist_live()
		var zustand_vorher: StringName = e.zustand()
		assert_bool(e.neue_welt_bei_bestehender_welt()).is_true()
		assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
		assert_str(String(e.zustand())).is_equal("gruendung")
		assert_int(e.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.BESTEHENDE_WELT)
		assert_bool(e.gruendung_abbrechen()).is_true()
		assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
		assert_str(String(e.zustand())).is_equal(String(zustand_vorher))
		assert_int(e.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)


func test_neue_welt_bei_bestehender_welt_braucht_die_karte() -> void:
	for code: StringName in [&"L4", &"L2", &"L8", &"L10"]:
		var e: Einstieg = _einstieg(code)
		assert_bool(e.neue_welt_bei_bestehender_welt()).is_false()
	assert_bool(Einstieg.new().neue_welt_bei_bestehender_welt()).is_false()


func test_abbrechen_gibt_es_im_leeren_fall_nicht() -> void:
	var e: Einstieg = _einstieg(&"L2")
	assert_bool(e.gruendung_abbrechen()).is_false()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
	assert_bool(Einstieg.new().gruendung_abbrechen()).is_false()


func test_nach_der_bestaetigung_gibt_es_kein_abbrechen() -> void:
	var e: Einstieg = _einstieg(&"L6")
	e.neue_welt_waehlen()
	e.welt_angelegt(&"ok")
	assert_bool(e.gruendung_abbrechen()).is_false()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)


func test_nach_gescheitertem_schreiben_gibt_es_kein_abbrechen_und_keine_neue_welt() -> void:
	var e: Einstieg = _einstieg(&"L6")
	e.neue_welt_waehlen()
	e.welt_angelegt(&"gescheitert")
	assert_bool(e.gruendung_abbrechen()).is_false()
	assert_bool(e.neue_welt_waehlen()).is_false()
	assert_bool(e.neue_welt_bei_bestehender_welt()).is_false()
	assert_bool(e.darf_gruendungsblatt_oeffnen()).is_false()


func test_abbrechen_zweimal_wirkt_nur_einmal() -> void:
	var e: Einstieg = _einstieg(&"L5")
	e.neue_welt_waehlen()
	assert_bool(e.gruendung_abbrechen()).is_true()
	assert_bool(e.gruendung_abbrechen()).is_false()
	assert_int(_bildschirme.size()).is_equal(2)


func test_bestaetigung_nach_neue_welt_aus_der_karte_uebernimmt_wie_bisher() -> void:
	var e: Einstieg = _einstieg(&"L1")
	e.neue_welt_bei_bestehender_welt()
	e.welt_angelegt(&"ok")
	e.gruendung_blatt_abgeglitten()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	assert_str(String(e.zustand())).is_equal("bereit")


func test_nach_gruendung_ist_neue_welt_und_abbrechen_moeglich_und_eine_zweite_uebernahme_wirkt() -> void:
	var e: Einstieg = _einstieg(&"L2")
	e.welt_angelegt(&"ok")
	e.gruendung_blatt_abgeglitten()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	assert_bool(e.neue_welt_bei_bestehender_welt()).is_true()
	assert_bool(e.gruendung_abbrechen()).is_true()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	# Zweiter Versuch, diesmal bestätigt: der Einstieg übernimmt die neue Welt wieder.
	assert_bool(e.neue_welt_bei_bestehender_welt()).is_true()
	e.welt_angelegt(&"ok")
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
	e.gruendung_blatt_abgeglitten()
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)


func test_teil1_zweig_von_neue_welt_bei_bestehender_welt() -> void:
	var e: Einstieg = _einstieg(&"L2")
	e.fortschritt.teil1_setzen(false)
	e.welt_angelegt(&"ok")
	e.gruendung_blatt_abgeglitten()
	assert_str(String(e.zustand())).is_equal("teil1")
	assert_bool(e.neue_welt_bei_bestehender_welt()).is_true()
	assert_bool(e.gruendung_abbrechen()).is_true()
	assert_str(String(e.zustand())).is_equal("teil1")
	assert_int(e.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)


func test_gruenden_ist_nur_im_leeren_fall_oder_nach_dem_streifen_erlaubt() -> void:
	assert_bool(_einstieg(&"L2").gruenden_erlaubt()).is_true()
	var e: Einstieg = _einstieg(&"L6")
	assert_bool(e.neue_welt_streifen_bestaetigt()).is_false()
	e.neue_welt_waehlen()
	assert_bool(e.gruenden_erlaubt()).is_false()
	assert_bool(e.neue_welt_streifen_bestaetigt()).is_true()
	assert_bool(e.gruenden_erlaubt()).is_true()
	# Abbrechen nimmt die Bestätigung zurück; die nächste „neue Welt“ braucht den Streifen neu.
	e.gruendung_abbrechen()
	e.neue_welt_waehlen()
	assert_bool(e.gruenden_erlaubt()).is_false()


func test_fall_ist_nach_der_uebernahme_wieder_leer() -> void:
	var e: Einstieg = _einstieg(&"L1")
	e.neue_welt_bei_bestehender_welt()
	e.welt_angelegt(&"ok")
	e.gruendung_blatt_abgeglitten()
	assert_int(e.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)
	# Ein Öffnen über den alten Weg trägt dann keinen Abbrechen-Fall ohne Rückweg.
	assert_bool(e.gruendungsblatt_oeffnen()).is_true()
	assert_int(e.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)


func test_fall_ist_nach_gescheitertem_schreiben_leer() -> void:
	var e: Einstieg = _einstieg(&"L6")
	e.neue_welt_waehlen()
	e.welt_angelegt(&"gescheitert")
	assert_int(e.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)


func test_blatt_weg_wird_beim_abbrechen_wiederhergestellt() -> void:
	# Das Blatt der ersten Gründung ist abgeglitten; das gilt nach einer abgebrochenen „neue Welt“ weiter (symmetrisch zur Übernahme).
	var e: Einstieg = _einstieg(&"L2")
	e.welt_angelegt(&"ok")
	e.gruendung_blatt_abgeglitten()
	assert_bool(e.get("_blatt_weg") as bool).is_true()
	e.neue_welt_bei_bestehender_welt()
	assert_bool(e.get("_blatt_weg") as bool).is_false()
	e.gruendung_abbrechen()
	assert_bool(e.get("_blatt_weg") as bool).is_true()
	assert_bool(e.get("_uebernommen") as bool).is_true()
