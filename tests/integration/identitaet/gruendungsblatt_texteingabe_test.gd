## Prüft die Texteingabe des Gründungsblatts gegen den Fake-Port (Reederei-Identität Story 014, AC-1 bis AC-3, ADR-0009 §9
## mit Nachtrag 2026-12-20): HTML-Feld öffnen, `name_live` und Rückschreiben, Blatt über der Tastatur, Schließen bei
## `bestaetigt`, `verlassen` und Abbrechen. Lädt die Testszene aus Dateien, deshalb unter `tests/integration/`.
extends GdUnitTestSuite

const SZENE: String = "res://tests/web/gruendungsblatt_test.tscn"


# Baut die Testszene mit Fake-Port; [param fall] steuert „Abbrechen“.
func _oeffnen(port: FestePlattform, fall: GruendungsblattZustand.Fall = GruendungsblattZustand.Fall.LEER,
		groesse: Vector2i = Vector2i(390, 844), reduziert: bool = true) -> Node:
	var fenster: SubViewport = SubViewport.new()
	fenster.size = groesse
	add_child(fenster)
	auto_free(fenster)
	var szene: Node = (load(SZENE) as PackedScene).instantiate()
	szene.fall = fall
	szene.bewegung_reduziert = reduziert
	szene.plattform = port
	fenster.add_child(szene)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	return szene


func _namen(port: FestePlattform, name: StringName) -> int:
	var n: int = 0
	for a: Dictionary in port.aufrufe():
		if a[&"name"] == name:
			n += 1
	return n


func test_ac1_fokus_oeffnet_das_feld_ueber_dem_namensfeld() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	var feld: LineEdit = szene.blatt().namensfeld()
	szene.blatt().feld_tippen()
	var a: Array[Dictionary] = port.aufrufe()
	assert_int(a.size()).is_equal(1)
	assert_str(String(a[0][&"name"])).is_equal(String(FestePlattform.OEFFNEN))
	assert_str(String(a[0][&"art"])).is_equal("name")
	assert_that(a[0][&"rechteck"]).is_equal(feld.get_global_rect())


func test_ac1_name_live_filtert_und_schreibt_zurueck() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	szene.blatt().feld_tippen()
	port.eingabe_einspeisen("Süd<wind")
	var z: GruendungsblattZustand = szene.zustand()
	assert_str(z.feld_text()).is_equal("Südwind")
	assert_str(szene.blatt().namensfeld().text).is_equal("Südwind")
	var a: Array[Dictionary] = port.aufrufe()
	assert_str(String(a[a.size() - 1][&"name"])).is_equal(String(FestePlattform.SETZEN))
	assert_str(a[a.size() - 1][&"text"]).is_equal("Südwind")
	assert_str(szene.blatt().zeilen()["zaehler"]).is_equal("7 / 24")


func test_ac1_erlaubter_text_wird_nicht_zurueckgeschrieben() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	szene.blatt().feld_tippen()
	port.eingabe_einspeisen("Nordstern")
	assert_int(_namen(port, FestePlattform.SETZEN)).is_equal(0)


func test_ac2_blatt_folgt_der_tastaturhoehe_ohne_verzoegerung() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	var blatt: Gruendungsblatt = szene.blatt()
	var vorher: float = (blatt.lage()["knopf"] as Rect2).position.y
	port.lage_setzen(port.lage().mit({&"tastatur_hoehe": 300.0}))
	await get_tree().process_frame
	assert_float((blatt.lage()["knopf"] as Rect2).end.y).is_less_equal(844.0 - 300.0 + 0.5)
	assert_float((blatt.lage()["knopf"] as Rect2).position.y).is_equal_approx(vorher - 300.0, 1.0)
	port.lage_setzen(port.lage().mit({&"tastatur_hoehe": 0.0}))
	await get_tree().process_frame
	assert_float((blatt.lage()["knopf"] as Rect2).position.y).is_equal_approx(vorher, 1.0)


func test_ac2_offenes_feld_wird_an_die_neue_stelle_gesetzt() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	var feld: LineEdit = szene.blatt().namensfeld()
	szene.blatt().feld_tippen()
	port.lage_setzen(port.lage().mit({&"tastatur_hoehe": 300.0}))
	await get_tree().process_frame
	await get_tree().process_frame
	var a: Array[Dictionary] = port.aufrufe()
	assert_int(_namen(port, FestePlattform.OEFFNEN)).is_equal(2)
	assert_that(a[a.size() - 1][&"rechteck"]).is_equal(feld.get_global_rect())


func test_ac3_bestaetigt_schliesst_genau_einmal_und_loest_fokus() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	var blatt: Gruendungsblatt = szene.blatt()
	blatt.feld_tippen()
	port.eingabe_einspeisen("Südwind")
	port.beendet_einspeisen(&"bestaetigt")
	assert_int(_namen(port, FestePlattform.SCHLIESSEN)).is_equal(1)
	assert_bool(blatt.namensfeld().has_focus()).is_false()
	assert_str(szene.zustand().feld_text()).is_equal("Südwind")
	assert_bool(blatt.gruenden_knopf().disabled).is_false()


func test_ac3_verlassen_schliesst_genau_einmal() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	szene.blatt().feld_tippen()
	port.beendet_einspeisen(&"verlassen")
	port.beendet_einspeisen(&"verlassen")
	assert_int(_namen(port, FestePlattform.SCHLIESSEN)).is_equal(1)


func test_ac3_abbrechen_schliesst_das_feld() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port, GruendungsblattZustand.Fall.BESTEHENDE_WELT)
	szene.blatt().feld_tippen()
	szene.blatt().abbrechen_tippen()
	assert_int(_namen(port, FestePlattform.SCHLIESSEN)).is_equal(1)


func test_ac3_nach_dem_schliessen_oeffnet_ein_neuer_tipp_wieder() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	var feld: LineEdit = szene.blatt().namensfeld()
	szene.blatt().feld_tippen()
	port.beendet_einspeisen(&"bestaetigt")
	szene.blatt().feld_tippen()
	assert_int(_namen(port, FestePlattform.OEFFNEN)).is_equal(2)


func test_ohne_port_bleibt_die_eingabe_und_die_position_der_szene() -> void:
	var szene: Node = await _oeffnen(null)
	var blatt: Gruendungsblatt = szene.blatt()
	var vorher: Rect2 = blatt.lage()["blatt"]
	blatt.feld_tippen()
	await get_tree().process_frame
	assert_bool(blatt.namensfeld().virtual_keyboard_enabled).is_true()
	assert_that(blatt.lage()["blatt"]).is_equal(vorher)


func test_ac2_hebung_aendert_die_hoehe_des_blatts_nicht() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	var blatt: Gruendungsblatt = szene.blatt()
	var vorher: Rect2 = blatt.lage()["blatt"]
	port.lage_setzen(port.lage().mit({&"tastatur_hoehe": 300.0}))
	await get_tree().process_frame
	var nachher: Rect2 = blatt.lage()["blatt"]
	assert_float(nachher.size.y).is_equal_approx(vorher.size.y, 0.5)
	assert_float(nachher.position.y).is_equal_approx(vorher.position.y - 300.0, 0.5)


func test_ac2_scrollt_bei_320x568_mit_tastatur() -> void:
	var port: FestePlattform = FestePlattform.new()
	# Mit Bewegung: Der Einflug friert sonst die Offsets ein (Fehler im Chromium-Lauf 2), erst danach kommt die Tastatur.
	var szene: Node = await _oeffnen(port, GruendungsblattZustand.Fall.LEER, Vector2i(320, 568), false)
	await get_tree().create_timer(0.5).timeout
	var blatt: Gruendungsblatt = szene.blatt()
	var feld: LineEdit = blatt.namensfeld()
	szene.blatt().feld_tippen()
	var tastatur: float = 230.0
	port.lage_setzen(port.lage().mit({&"tastatur_hoehe": tastatur}))
	for i: int in 4:
		await get_tree().process_frame
	var scroll: ScrollContainer = blatt.find_child("Scroll", true, false) as ScrollContainer
	var sicht: Rect2 = scroll.get_global_rect()
	# Das Blatt ragt nicht über den oberen Rand und endet über der Tastatur.
	assert_float((blatt.lage()["blatt"] as Rect2).position.y).is_greater_equal(-0.5)
	assert_float((blatt.lage()["blatt"] as Rect2).size.y).is_less_equal(568.0 - tastatur + 0.5)
	assert_float(sicht.end.y).is_less_equal(568.0 - tastatur + 0.5)
	# Feld und Knopf liegen im sichtbaren Bereich des Scrollbereichs, der Knopf über der Tastatur.
	var knopf: Rect2 = blatt.gruenden_knopf().get_global_rect()
	assert_float(knopf.end.y).is_less_equal(568.0 - tastatur + 0.5)
	assert_float(knopf.end.y).is_less_equal(sicht.end.y + 0.5)
	assert_float(knopf.position.y).is_greater_equal(sicht.position.y - 0.5)
	assert_float(feld.get_global_rect().position.y).is_greater_equal(sicht.position.y - 0.5)
	assert_float(feld.get_global_rect().end.y).is_less_equal(sicht.end.y + 0.5)
	# Das HTML-Feld sitzt am sichtbaren Namensfeld.
	var a: Array[Dictionary] = port.aufrufe()
	assert_that(a[a.size() - 1][&"rechteck"]).is_equal(feld.get_global_rect())


func test_nachfuehren_oeffnet_nur_bei_geaendertem_rechteck_und_einmal_je_bild() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	szene.blatt().feld_tippen()
	for h: float in [100.0, 200.0, 300.0]:
		port.lage_setzen(port.lage().mit({&"tastatur_hoehe": h}))
	for i: int in 4:
		await get_tree().process_frame
	assert_int(_namen(port, FestePlattform.OEFFNEN)).is_equal(2)
	port.lage_setzen(port.lage().mit({&"tastatur_hoehe": 300.0, &"safe_u": 0.0}))
	for i: int in 4:
		await get_tree().process_frame
	assert_int(_namen(port, FestePlattform.OEFFNEN)).is_equal(2)


func test_hebung_beendet_den_laufenden_einflug() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port, GruendungsblattZustand.Fall.LEER, Vector2i(390, 844), false)
	var blatt: Gruendungsblatt = szene.blatt()
	var gezaehlt: Array[int] = [0]
	blatt.eingeglitten.connect(func() -> void: gezaehlt[0] += 1)
	await get_tree().process_frame
	await get_tree().process_frame
	port.lage_setzen(port.lage().mit({&"tastatur_hoehe": 300.0}))
	await get_tree().process_frame
	assert_int(gezaehlt[0]).is_equal(1)
	var ruhe: Rect2 = blatt.lage()["blatt"]
	await get_tree().create_timer(0.4).timeout
	assert_that(blatt.lage()["blatt"]).is_equal(ruhe)
	assert_float(ruhe.end.y).is_equal_approx(844.0 - 300.0, 0.5)


func test_abbrechen_bei_offenem_feld_schliesst_und_verwirft_den_namen() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port, GruendungsblattZustand.Fall.BESTEHENDE_WELT)
	var blatt: Gruendungsblatt = szene.blatt()
	blatt.feld_tippen()
	port.eingabe_einspeisen("Südwind")
	blatt.abbrechen_tippen()
	# GDD „Abbrechen verwirft die Eingabe“ geht dem Wortlaut „übernimmt den Namen“ von AC-3 vor.
	assert_str(szene.zustand().feld_text()).is_equal("")
	assert_int(_namen(port, FestePlattform.SCHLIESSEN)).is_equal(1)
	port.eingabe_einspeisen("Spät")
	assert_str(szene.zustand().feld_text()).is_equal("")


# Anzahl der Verbindungen von [param signal_] zu Methoden von [param ziel] (die Testszene hängt eigene Protokollzeilen an).
func _verbindungen_zu(signal_: Signal, ziel: Object) -> int:
	var n: int = 0
	for v: Dictionary in signal_.get_connections():
		if (v["callable"] as Callable).get_object() == ziel:
			n += 1
	return n


func test_nach_exit_tree_kommt_keine_wirkung_vom_port() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	var zustand: GruendungsblattZustand = szene.zustand()
	var blatt: Gruendungsblatt = szene.blatt()
	blatt.feld_tippen()
	szene.get_parent().remove_child(szene)
	assert_int(_namen(port, FestePlattform.SCHLIESSEN)).is_equal(1)
	assert_int(_verbindungen_zu(port.texteingabe_geaendert, blatt)).is_equal(0)
	assert_int(_verbindungen_zu(port.texteingabe_beendet, blatt)).is_equal(0)
	assert_int(_verbindungen_zu(port.lage_geaendert, blatt)).is_equal(0)
	port.eingabe_einspeisen("Nordstern")
	assert_str(zustand.feld_text()).is_equal("")
	szene.free()


func test_mit_port_bekommt_das_godot_feld_nie_den_fokus() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	var feld: LineEdit = szene.blatt().namensfeld()
	assert_int(feld.focus_mode).is_equal(Control.FOCUS_NONE)
	assert_bool(feld.virtual_keyboard_enabled).is_false()
	szene.blatt().feld_tippen()
	assert_bool(feld.has_focus()).is_false()
	assert_int(_namen(port, FestePlattform.OEFFNEN)).is_equal(1)


func test_tipp_ereignis_auf_dem_feld_oeffnet_das_html_feld() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port)
	var tipp: Control = szene.blatt().namensfeld().get_node("Tipp") as Control
	var e: InputEventMouseButton = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.device = InputEvent.DEVICE_ID_EMULATION
	tipp.gui_input.emit(e)
	assert_int(_namen(port, FestePlattform.OEFFNEN)).is_equal(1)


func test_blatt_bleibt_bei_320_schmaler_als_das_fenster_mit_4_plus_3() -> void:
	var port: FestePlattform = FestePlattform.new()
	var szene: Node = await _oeffnen(port, GruendungsblattZustand.Fall.LEER, Vector2i(320, 568))
	for h: float in [0.0, 230.0]:
		port.lage_setzen(port.lage().mit({&"tastatur_hoehe": h}))
		for i: int in 4:
			await get_tree().process_frame
		var l: Dictionary = szene.blatt().lage()
		assert_float((l["blatt"] as Rect2).size.x).is_less_equal(320.0 + 0.5)
		assert_int(l["spalten"]).is_equal(4)
		assert_float((l["zaehler"] as Rect2).end.x).is_less_equal(320.0 + 0.5)


# --- Safe Area (UX-Spec einstieg.md, Layout Zones: Knopfzeile endet `rand_unten` über H − `safe_u`) ------------------

# Unterkante von „Reederei gründen“ in dp.
func _knopf_unten(szene: Node) -> float:
	return (szene.blatt().lage()["knopf"] as Rect2).end.y


func test_safe_area_knoepfe_enden_ueber_der_unteren_safe_area() -> void:
	for fall: Array in [[GruendungsblattZustand.Fall.BESTEHENDE_WELT, 16.0], [GruendungsblattZustand.Fall.LEER, 52.0]]:
		var port: FestePlattform = FestePlattform.new()
		port.lage_setzen(port.lage().mit({&"safe_o": 47.0, &"safe_u": 34.0}))
		var szene: Node = await _oeffnen(port, fall[0])
		assert_float(_knopf_unten(szene)).is_equal_approx(844.0 - 34.0 - fall[1], 0.5)
		assert_float((szene.blatt().lage()["blatt"] as Rect2).end.y).is_equal_approx(844.0, 0.5)


func test_safe_area_zaehlt_nicht_zusaetzlich_zur_tastatur() -> void:
	var port: FestePlattform = FestePlattform.new()
	port.lage_setzen(port.lage().mit({&"safe_u": 34.0}))
	var szene: Node = await _oeffnen(port, GruendungsblattZustand.Fall.BESTEHENDE_WELT)
	port.lage_setzen(port.lage().mit({&"tastatur_hoehe": 300.0}))
	await get_tree().process_frame
	await get_tree().process_frame
	assert_float(_knopf_unten(szene)).is_equal_approx(844.0 - 300.0 - 16.0, 0.5)
	port.lage_setzen(port.lage().mit({&"tastatur_hoehe": 0.0}))
	await get_tree().process_frame
	await get_tree().process_frame
	assert_float(_knopf_unten(szene)).is_equal_approx(844.0 - 34.0 - 16.0, 0.5)
