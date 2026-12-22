## Zeitraffer Story 011: Werte-Datei des Logstreifens und Zeichenliste ohne Bild (AC-16 Teil Streifen, AC-12 Teil
## Darstellung, Edge Case „Bildmaß ändert sich“). Das Aussehen belegen die Screenshots der Szene
## `tests/web/zeitraffer_lauf_szene.tscn`.
extends GdUnitTestSuite

const B: GDScript = preload("res://tests/fixtures/zeitraffer/logstreifen_beispiel.gd")


func _roh() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(ZeitrafferBildWerte.PFAD))


func _werte() -> ZeitrafferBildWerte:
	return ZeitrafferBildWerte.laden()


func _lauf(t_lauf: int, wartet: bool, hinweis: bool, hoehe: int = B.HOEHE) -> Array[Dictionary]:
	var z: LogstreifenZeichen = LogstreifenZeichen.new()
	z.t0 = B.T0
	z.abw_s = B.ABW_S
	z.ankuenfte = B.ankuenfte()
	z.klammer_beginne = B.beginne()
	z.klammer_enden = B.enden()
	z.stichtage = B.stichtage()
	z.t_lauf = t_lauf
	z.hinweis = hinweis
	z.bild = LogstreifenZeichen.Bild.WARTEN if wartet else LogstreifenZeichen.Bild.LAUF
	return z.rechnen(_werte(), B.punkt_abstand_dp(), B.BREITE, hoehe, Fehlerzaehler.new())


func _rolle(befehle: Array[Dictionary], rolle: StringName) -> Array[Dictionary]:
	return LogstreifenZeichen.mit_rolle(befehle, rolle)


func test_werte_datei_laedt() -> void:
	var w: ZeitrafferBildWerte = _werte()
	assert_object(w).is_not_null()
	assert_int(w.wochentage.size()).is_equal(7)
	assert_int(w.decke_pct).is_equal(55)


func test_werte_lehnt_ungueltiges_ab() -> void:
	assert_object(ZeitrafferBildWerte.aus_text("kein json")).is_null()
	var faelle: Array[Callable] = [
		func(d: Dictionary) -> void: d.erase("petrol"),
		func(d: Dictionary) -> void: d["knochenweiss"] = "#GGGGGG",
		func(d: Dictionary) -> void: d["decke_pct"] = 101,
		func(d: Dictionary) -> void: d["punkt_d"] = 0,
		func(d: Dictionary) -> void: d["lochung_x"] = 2.5,
		func(d: Dictionary) -> void: d["klammer_x1"] = ZeitrafferRegeln.STREIFEN_B,
		func(d: Dictionary) -> void: d["wochentage"] = ["Mo"],
		func(d: Dictionary) -> void: (d["texte"] as Dictionary).erase("zr.aufholen_pille"),
	]
	for fall: Callable in faelle:
		var d: Dictionary = _roh()
		fall.call(d)
		assert_object(ZeitrafferBildWerte.aus_text(JSON.stringify(d))).is_null()


func test_zeit_text_wochentag_und_uhrzeit() -> void:
	var w: ZeitrafferBildWerte = _werte()
	assert_str(w.zeit_text(B.T0)).is_equal("Mo 23:40")
	assert_str(w.zeit_text(B.T_HALB)).is_equal("Di 06:40")
	assert_str(w.zeit_text(B.MONTAG_S + 7 * 86400 + 60)).is_equal("Mo 00:01")


# Simulationskern: Spielzeit zählt ab der UTC-Epoche. Der 1. Januar 1970 war ein Donnerstag, der 8. November 2026 ein Sonntag.
func test_zeit_text_nennt_den_wochentag_des_kalenders() -> void:
	var w: ZeitrafferBildWerte = _werte()
	assert_str(w.zeit_text(0)).is_equal("Do 00:00")
	assert_str(w.zeit_text(-1)).is_equal("Mi 23:59")
	assert_str(w.zeit_text(1_794_096_000)).is_equal("So 00:00")


func test_lauf_halb_streifen_56_gesamtzeit_und_etikett() -> void:
	var befehle: Array[Dictionary] = _lauf(B.T_HALB, false, false)
	var streifen: Array[Dictionary] = _rolle(befehle, &"streifen")
	assert_int(streifen.size()).is_equal(1)
	assert_float((streifen[0].rect as Rect2).size.x).is_equal(56.0)
	var gesamt: Array[Dictionary] = _rolle(befehle, &"gesamt")
	assert_str(gesamt[0].text).is_equal("14 h")
	assert_str(String(gesamt[0].schluessel)).is_equal("zr.gesamt_kurz_h")
	assert_str(_rolle(befehle, &"etikett")[0].text).is_equal("Di 06:40")
	assert_int(_rolle(befehle, &"warte_pille").size()).is_equal(0)
	assert_int(_rolle(befehle, &"decke").size()).is_equal(0)


func test_zeichen_nur_ueber_dem_laeufer() -> void:
	var befehle: Array[Dictionary] = _lauf(B.T_HALB, false, false)
	var y_l: float = (_rolle(befehle, &"laeufer")[0].rect as Rect2).get_center().y
	var punkte: Array[Dictionary] = _rolle(befehle, &"punkt")
	assert_int(punkte.size()).is_equal(6)
	for p: Dictionary in punkte:
		assert_bool((p.mitte as Vector2).y <= y_l).is_true()
	for s: Dictionary in _rolle(befehle, &"strich"):
		assert_bool((s.rect as Rect2).position.y <= y_l).is_true()
	assert_int(_rolle(befehle, &"marke").size()).is_equal(1)
	assert_int(_rolle(befehle, &"klammer").size()).is_equal(1)


func test_vor_abfahrt_keine_zeichen() -> void:
	var befehle: Array[Dictionary] = _lauf(B.T0, false, false)
	for rolle: StringName in [&"punkt", &"strich", &"marke", &"klammer"]:
		assert_int(_rolle(befehle, rolle).size()).is_equal(0)
	assert_str(_rolle(befehle, &"etikett")[0].text).is_equal("Mo 23:40")


func test_warten_toent_und_pille_erst_mit_hinweis() -> void:
	var ohne: Array[Dictionary] = _lauf(B.T_WARTEN, true, false)
	assert_int(_rolle(ohne, &"toenung_warten").size()).is_equal(1)
	assert_int(_rolle(ohne, &"warte_pille").size()).is_equal(0)
	var mit: Array[Dictionary] = _lauf(B.T_WARTEN, true, true)
	var pille: Array[Dictionary] = _rolle(mit, &"warte_pille")
	assert_str(pille[0].text).is_equal("Netz holt auf …")
	assert_float(pille[0].y).is_equal(float(B.HOEHE - 34 - 16 - 32))
	assert_float(pille[0].anker_x).is_equal((56 + B.BREITE) / 2.0)
	assert_int(_rolle(_lauf(B.T_HALB, false, true), &"warte_pille").size()).is_equal(0)


func test_aufholen_decke_ohne_streifen_mit_zwei_zeiten() -> void:
	var z: LogstreifenZeichen = LogstreifenZeichen.new()
	z.bild = LogstreifenZeichen.Bild.AUFHOLEN
	z.gerechnet_s = B.GERECHNET_S
	z.ziel_s = B.ZIEL_S
	var befehle: Array[Dictionary] = z.rechnen(_werte(), 4, B.BREITE, B.HOEHE, Fehlerzaehler.new())
	assert_int(_rolle(befehle, &"streifen").size()).is_equal(0)
	var decke: Array[Dictionary] = _rolle(befehle, &"decke")
	assert_float((decke[0].rect as Rect2).size.x).is_equal(float(B.BREITE))
	assert_float((decke[0].farbe as Color).a).is_equal_approx(0.55, 0.001)
	var pille: Dictionary = _rolle(befehle, &"aufholen_pille")[0]
	assert_str(pille.text).is_equal("Netz holt auf · Di 03:00 von Di 13:40")
	assert_float(pille.y).is_equal(406.0)


func test_bildmass_aendert_lage_ohne_neuen_lauf() -> void:
	var hoch: float = (_rolle(_lauf(B.T_HALB, false, false), &"laeufer")[0].rect as Rect2).get_center().y
	var flach: float = (_rolle(_lauf(B.T_HALB, false, false, 700), &"laeufer")[0].rect as Rect2).get_center().y
	assert_float(hoch).is_equal(435.0)
	assert_float(flach).is_equal(363.0)


func test_knoten_zeichnet_nur_bei_aenderung() -> void:
	var s: Logstreifen = auto_free(Logstreifen.new())
	s.einrichten(_werte(), 4)
	s.size = Vector2(B.BREITE, B.HOEHE)
	assert_int(s.zeichen().size()).is_equal(0)
	s.lauf_setzen(B.T0, B.ABW_S, B.ankuenfte(), B.beginne(), B.enden(), B.stichtage())
	s.stand_setzen(B.T_HALB, false, false)
	assert_int(s.bild()).is_equal(LogstreifenZeichen.Bild.LAUF)
	s.stand_setzen(B.T_WARTEN, true, true)
	assert_int(s.bild()).is_equal(LogstreifenZeichen.Bild.WARTEN)
	assert_int(_rolle(s.zeichen(), &"warte_pille").size()).is_equal(1)
	s.aufholen_setzen(B.GERECHNET_S, B.ZIEL_S)
	assert_int(_rolle(s.zeichen(), &"streifen").size()).is_equal(0)
	assert_int(s.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
