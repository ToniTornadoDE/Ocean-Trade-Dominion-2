## Gesten der Blätter des Zeitraffers mit Touch-Ereignissen über [Input] (GDD `zeitraffer-rueckkehr-logbuch.md`
## Regeln 13 und 14, Game Feel „Halbblatt ziehen“, UI Requirements „Logbuch“; UX-Spec `design/ux/zeitraffer.md`,
## Interaction Map): Griff oder Kopf nach unten schließt, das Halbblatt öffnet nach oben das Logbuch. Dazu die Grenze zum
## Tipp auf eine Ergebniskarte (AC-26): Scrollen und Ziehen zeigen keine Bahn.
extends GdUnitTestSuite

const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const SZENE_LB: String = "res://src/anzeige/zeitraffer/logbuch_blatt.tscn"
const SZENE_HB: String = "res://src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn"
const BILD: Vector2i = Vector2i(390, 844)
const T_S: int = 1_800_000_000
const BLATT_PCT: int = 45
const X: float = 195.0
const SCHRITTE: int = 8
const ZEILEN: int = 30
const BEZUG: int = 7
const LANGES_BILD_MS: int = 150
## Wartezeit über der Rückfederung (200 ms).
const FEDER_WARTEN_S: float = 0.4

var _ms: int = 0
var _x: float = X
var _geschlossen: Array[bool] = []
var _verlangt: int = 0
var _hoch: Array[bool] = []
var _bahnen: Array = []


func before_test() -> void:
	_ms = 1000
	_x = X
	_geschlossen = []
	_verlangt = 0
	_hoch = []
	_bahnen = []


func _verlauf() -> Array[LogbuchListe.Eintrag]:
	var liste: Array[LogbuchListe.Eintrag] = []
	for i: int in ZEILEN:
		var e: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
		e.zeile = LogbuchQuelle.Zeile.new(T_S + i, 1, 0, 0)
		liste.append(e)
	return liste


func _karte_werte() -> ErgebniskarteWerte:
	return ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE))


# Ein fertiges Fenster mit Kerbe; im Logbuch steht seine Karte am Ende der Liste.
func _fenster() -> Array:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.stufe_text = "Plus · mittel"
	d.satz = "Satz"
	d.betrag_text = "+1"
	d.kerbe = true
	return [{"daten": d, "rechnet": false, "beginn_s": T_S + ZEILEN, "bezug": BEZUG, "neu": true}]


func _karte_mitte(b: Control) -> float:
	return (b.find_child("Fenster0", true, false) as Control).get_global_rect().get_center().y


func _logbuch(fenster: Array = []) -> LogbuchBlatt:
	var b: LogbuchBlatt = (load(SZENE_LB) as PackedScene).instantiate()
	add_child(auto_free(b))
	b.einrichten(ZeitrafferBildWerte.laden(), _karte_werte(), BILD)
	b.uhr_setzen(func() -> int: return _ms)
	b.inhalt_setzen(_verlauf(), fenster, T_S - 1, T_S + ZEILEN)
	b.bahn_zeigen_verlangt.connect(func(bezug: Variant) -> void: _bahnen.append(bezug))
	b.geschlossen.connect(func(aus: bool) -> void: _geschlossen.append(aus))
	b.oeffnen(LogbuchBlatt.Filter.ALLE, true)
	await _bilder(4)
	return b


func _halbblatt(fenster: Array = []) -> RueckkehrHalbblatt:
	var b: RueckkehrHalbblatt = (load(SZENE_HB) as PackedScene).instantiate()
	add_child(auto_free(b))
	b.einrichten(ZeitrafferBildWerte.laden(), _karte_werte(), BLATT_PCT, BILD)
	b.uhr_setzen(func() -> int: return _ms)
	b.inhalt_setzen(T_S, 1200, fenster, _verlauf())
	b.bahn_zeigen_verlangt.connect(func(bezug: Variant) -> void: _bahnen.append(bezug))
	b.schliessen_verlangt.connect(func() -> void: _verlangt += 1)
	b.logbuch_neu_verlangt.connect(func(aus: bool) -> void: _hoch.append(aus))
	await _bilder(4)
	return b


func _bilder(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func _finger(y: float, gedrueckt: bool) -> void:
	var t: InputEventScreenTouch = InputEventScreenTouch.new()
	t.position = Vector2(_x, y)
	t.pressed = gedrueckt
	Input.parse_input_event(t)
	Input.flush_buffered_events()


func _bewegen(y: float) -> void:
	var d: InputEventScreenDrag = InputEventScreenDrag.new()
	d.position = Vector2(_x, y)
	Input.parse_input_event(d)
	Input.flush_buffered_events()


# Setzt den Finger bei [param von_y] auf und zieht um [param dy] in [param dauer_ms]; ohne Loslassen.
func _ziehen(von_y: float, dy: float, dauer_ms: int) -> void:
	_finger(von_y, true)
	await _bilder(1)
	for i: int in SCHRITTE:
		_ms += dauer_ms / SCHRITTE
		_bewegen(von_y + dy * (i + 1) / SCHRITTE)
		await _bilder(1)


func _wischen(von_y: float, dy: float, dauer_ms: int) -> void:
	await _ziehen(von_y, dy, dauer_ms)
	_finger(von_y + dy, false)
	await _bilder(1)


func test_logbuch_griff_nach_unten_wischen_schliesst() -> void:
	var b: LogbuchBlatt = await _logbuch()
	await _wischen(b.position.y + 8.0, 80.0, 80)
	assert_bool(b.visible).is_false()
	assert_array(_geschlossen).is_equal([true])


# Bei langen Bildern liefert die Engine die Ereignisse eines Wischens gebündelt je Bild; das Loslassen kommt ein Bild später.
func test_logbuch_wischen_bei_langen_bildern_schliesst() -> void:
	var b: LogbuchBlatt = await _logbuch()
	var y: float = b.position.y + 8.0
	_finger(y, true)
	_ms += LANGES_BILD_MS
	await _bilder(1)
	for i: int in SCHRITTE:
		_bewegen(y + 120.0 * (i + 1) / SCHRITTE)
	_ms += LANGES_BILD_MS
	await _bilder(1)
	_finger(y + 120.0, false)
	assert_bool(b.visible).is_false()


func test_logbuch_nach_dem_wischen_angehalten_federt_zurueck() -> void:
	var b: LogbuchBlatt = await _logbuch()
	var y: float = b.position.y + 8.0
	await _ziehen(y, 80.0, 80)
	for _i: int in 30:
		_ms += 16
		await _bilder(1)
	_finger(y + 80.0, false)
	assert_bool(b.visible).is_true()


func test_logbuch_langsam_weit_ziehen_schliesst() -> void:
	var b: LogbuchBlatt = await _logbuch()
	await _wischen(b.position.y + 8.0, 400.0, 4000)
	assert_bool(b.visible).is_false()


func test_logbuch_folgt_dem_finger_und_federt_zurueck() -> void:
	var b: LogbuchBlatt = await _logbuch()
	var oben: float = b.position.y
	await _ziehen(oben + 8.0, 60.0, 3000)
	assert_float(b.position.y).is_equal_approx(oben + 60.0, 1.0)
	_finger(oben + 68.0, false)
	await get_tree().create_timer(FEDER_WARTEN_S).timeout
	assert_bool(b.visible).is_true()
	assert_float(b.position.y).is_equal_approx(oben, 0.5)


func test_logbuch_tipp_und_wischen_nach_oben_ohne_wirkung() -> void:
	var b: LogbuchBlatt = await _logbuch()
	var oben: float = b.position.y
	await _wischen(oben + 8.0, 0.0, 80)
	await _wischen(oben + 60.0, -50.0, 80)
	assert_bool(b.visible).is_true()
	assert_float(b.position.y).is_equal_approx(oben, 0.5)


func test_logbuch_wischen_in_der_liste_schliesst_nicht() -> void:
	var b: LogbuchBlatt = await _logbuch()
	await _wischen(400.0, 200.0, 80)
	assert_bool(b.visible).is_true()


func test_logbuch_oeffnet_nach_dem_schliessen_wieder_an_seinem_platz() -> void:
	var b: LogbuchBlatt = await _logbuch()
	var oben: float = b.position.y
	await _wischen(oben + 8.0, 80.0, 80)
	b.oeffnen()
	await _bilder(2)
	assert_float(b.position.y).is_equal_approx(oben, 0.5)


func test_halbblatt_kopf_nach_unten_wischen_verlangt_schliessen_einmal() -> void:
	var b: RueckkehrHalbblatt = await _halbblatt()
	await _wischen(b.position.y + 20.0, 80.0, 80)
	assert_int(_verlangt).is_equal(1)
	assert_array(_hoch).is_empty()


func test_halbblatt_liste_am_anfang_nach_unten_wischen_verlangt_schliessen() -> void:
	var b: RueckkehrHalbblatt = await _halbblatt()
	await _wischen(b.position.y + 150.0, 80.0, 80)
	assert_int(_verlangt).is_equal(1)


func test_halbblatt_gescrollte_liste_nach_unten_wischen_schliesst_nicht() -> void:
	var b: RueckkehrHalbblatt = await _halbblatt()
	(b.get_node("Liste") as ScrollContainer).scroll_vertical = 300
	await _wischen(b.position.y + 150.0, 80.0, 80)
	assert_int(_verlangt).is_equal(0)


func test_halbblatt_hochziehen_ueber_der_schwelle_oeffnet_das_logbuch() -> void:
	var b: RueckkehrHalbblatt = await _halbblatt()
	var unten: float = b.position.y + b.size.y
	var oben: float = b.position.y
	await _ziehen(oben + 20.0, -150.0, 4000)
	assert_float(b.position.y).is_equal_approx(oben - 150.0, 1.0)
	assert_float(b.position.y + b.size.y).is_equal_approx(unten, 1.0)
	_finger(oben - 130.0, false)
	await _bilder(1)
	assert_array(_hoch).is_equal([true])
	assert_int(_verlangt).is_equal(0)


func test_halbblatt_nach_oben_wischen_oeffnet_das_logbuch() -> void:
	var b: RueckkehrHalbblatt = await _halbblatt()
	await _wischen(b.position.y + 20.0, -80.0, 80)
	assert_array(_hoch).is_equal([true])


func test_halbblatt_kurz_und_langsam_federt_zurueck() -> void:
	var b: RueckkehrHalbblatt = await _halbblatt()
	var oben: float = b.position.y
	await _wischen(oben + 20.0, -60.0, 3000)
	await get_tree().create_timer(FEDER_WARTEN_S).timeout
	assert_array(_hoch).is_empty()
	assert_int(_verlangt).is_equal(0)
	assert_float(b.position.y).is_equal_approx(oben, 0.5)


func test_halbblatt_mit_reduzierter_bewegung_springt_ohne_fahrt_zurueck() -> void:
	var b: RueckkehrHalbblatt = await _halbblatt()
	b.bewegung_reduziert_setzen(true)
	var oben: float = b.position.y
	await _wischen(oben + 20.0, -60.0, 3000)
	assert_float(b.position.y).is_equal_approx(oben, 0.5)


func test_logbuch_zug_auf_dem_filter_schaltet_nicht_um_ein_tipp_schon() -> void:
	var b: LogbuchBlatt = await _logbuch()
	var knopf: Button = b.get_node("Filter/Neu")
	var mitte: Vector2 = knopf.get_global_rect().get_center()
	_x = mitte.x
	await _wischen(mitte.y, 40.0, 3000)
	assert_int(b.filter()).is_equal(LogbuchBlatt.Filter.ALLE)
	assert_bool(b.visible).is_true()
	await get_tree().create_timer(FEDER_WARTEN_S).timeout
	await _wischen(mitte.y, 4.0, 80)
	assert_int(b.filter()).is_equal(LogbuchBlatt.Filter.NEU)


func test_logbuch_tipp_auf_den_filter_schaltet_um() -> void:
	var b: LogbuchBlatt = await _logbuch()
	var mitte: Vector2 = (b.get_node("Filter/Neu") as Button).get_global_rect().get_center()
	_x = mitte.x
	_finger(mitte.y, true)
	_finger(mitte.y, false)
	assert_int(b.filter()).is_equal(LogbuchBlatt.Filter.NEU)


func test_halbblatt_escape_verlangt_schliessen() -> void:
	await _halbblatt()
	var k: InputEventAction = InputEventAction.new()
	k.action = &"ui_cancel"
	k.pressed = true
	Input.parse_input_event(k)
	Input.flush_buffered_events()
	await _bilder(1)
	assert_int(_verlangt).is_equal(1)


# Befund 2026-12-23: Das Loslassen nach dem Scrollen zählte als Tipp, das Logbuch sprang auf halbe Höhe. Ohne Touchscreen
# (headless) scrollt der [ScrollContainer] nicht mit; das echte Scrollen prüft der Browserlauf.
func test_logbuch_scrollen_ab_einer_ergebniskarte_zeigt_keine_bahn() -> void:
	var b: LogbuchBlatt = await _logbuch(_fenster())
	await _wischen(_karte_mitte(b), 120.0, 200)
	assert_array(_bahnen).is_empty()


func test_logbuch_scrollen_und_zurueck_zum_aufsetzpunkt_zeigt_keine_bahn() -> void:
	var b: LogbuchBlatt = await _logbuch(_fenster())
	var y: float = _karte_mitte(b)
	await _ziehen(y, 60.0, 200)
	_bewegen(y)
	_finger(y, false)
	await _bilder(1)
	assert_array(_bahnen).is_empty()


func test_halbblatt_kurz_gezogen_und_gehalten_zeigt_keine_bahn_und_bleibt_offen() -> void:
	var b: RueckkehrHalbblatt = await _halbblatt(_fenster())
	var y: float = _karte_mitte(b)
	await _ziehen(y, 24.0, 200)
	_ms += 500
	await _bilder(2)
	_finger(y + 24.0, false)
	await _bilder(1)
	assert_int(_verlangt).is_equal(0)
	assert_array(_bahnen).is_empty()


# Unter der Schwelle `ab` (8 dp) wackelt der Finger nur; ab ihr zieht er.
func test_tipp_auf_eine_ergebniskarte_gilt_bis_zur_ziehschwelle() -> void:
	var lb: LogbuchBlatt = await _logbuch(_fenster())
	await _wischen(_karte_mitte(lb), 0.0, 80)
	await _wischen(_karte_mitte(lb), -7.0, 80)
	assert_array(_bahnen).is_equal([BEZUG, BEZUG])
	await _wischen(_karte_mitte(lb), -8.0, 80)
	assert_array(_bahnen).is_equal([BEZUG, BEZUG])
	lb.visible = false
	var hb: RueckkehrHalbblatt = await _halbblatt(_fenster())
	await _wischen(_karte_mitte(hb), 5.0, 80)
	assert_array(_bahnen).is_equal([BEZUG, BEZUG, BEZUG])
