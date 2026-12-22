## Ziehen am Griff (GDD Regeln 1 und 6, Formel `zieh_zu`, AC-7, AC-16; EO Story 004). Echte [Oberflaeche] im Viewport.
## Jeder Finger schickt wie im Browser das Touch-Ereignis und die daraus nachgebildete Maus.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const FIX := preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const BILD: Vector2i = Vector2i(390, 844)
const X: float = 195.0
## Höhe des Testinhalts: Das Sheet ist damit höher als `zieh_zu_max / zieh_zu_anteil`, die Schwelle ist `zieh_zu_max`.
const INHALT_H: float = 400.0
const RUECKFAHRT_S: float = 0.15

var _kern: EoFakeKern
var _karte: EoFakeKarte
var _bild: SubViewport
var _o: Oberflaeche
var _sheet: Control
var _knopf: Button
var _getippt: Array[int]
var _masse: OberflaecheMasse


func before_test() -> void:
	_kern = EoFakeKern.new()
	var ls := EoFakeLs.new()
	ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_bild = auto_free(SubViewport.new())
	_bild.size = BILD
	add_child(_bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	_o.set_process(false)
	_masse = FIX.masse()
	_o.einrichten(ls, _kern, EoFakePrognose.new(), _karte, EoFakeLs.schluessel_als_text, EoFakeLs.brennpunkte_lesen,
			_masse)
	_sheet = _o.get_node("Sheet") as Control
	_getippt = [0]
	_o.leiste().kontor_getippt.emit()
	# Inhalt mit einem Knopf ganz oben, wie im Kontor und im Menü Spielstand.
	var kasten := VBoxContainer.new()
	kasten.custom_minimum_size.y = INHALT_H
	_knopf = Button.new()
	_knopf.custom_minimum_size.y = _masse.knopf_h
	var zaehler: Array[int] = _getippt
	_knopf.pressed.connect(func() -> void: zaehler[0] += 1)
	kasten.add_child(_knopf)
	_sheet.add_child(kasten)
	await get_tree().process_frame
	await get_tree().process_frame


func _finger(y: float, gedrueckt: bool, index: int = 0) -> void:
	var t := InputEventScreenTouch.new()
	t.index = index
	t.pressed = gedrueckt
	t.position = Vector2(X, y)
	_bild.push_input(t, true)
	var m := InputEventMouseButton.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.button_index = MOUSE_BUTTON_LEFT
	m.button_mask = MOUSE_BUTTON_MASK_LEFT if gedrueckt else 0
	m.pressed = gedrueckt
	m.position = t.position
	m.global_position = t.position
	_bild.push_input(m, true)


func _ziehen(y: float, index: int = 0) -> void:
	var z := InputEventScreenDrag.new()
	z.index = index
	z.position = Vector2(X, y)
	_bild.push_input(z, true)
	var m := InputEventMouseMotion.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.button_mask = MOUSE_BUTTON_MASK_LEFT
	m.position = z.position
	m.global_position = z.position
	_bild.push_input(m, true)


func _griff_y() -> float:
	return _sheet.position.y + _masse.griff_h / 2.0


func test_griff_sheet_folgt_dem_finger_eins_zu_eins_und_nie_nach_oben() -> void:
	var oben: float = _sheet.position.y
	var y: float = _griff_y()
	_finger(y, true)
	for zug: float in [1.0, 20.0, 60.0, 35.0]:
		_ziehen(y + zug)
		assert_float(_sheet.position.y).is_equal_approx(oben + zug, 0.01)
	_ziehen(y - 40.0)
	assert_float(_sheet.position.y).is_equal_approx(oben, 0.01)
	_finger(y - 40.0, false)
	assert_bool(_sheet.visible).is_true()


func test_griff_schliesst_ab_zieh_zu_und_meldet_die_oberkante() -> void:
	var y: float = _griff_y()
	_finger(y, true)
	_ziehen(y + _masse.zieh_zu_max)
	assert_bool(_sheet.visible).is_true()
	_finger(y + _masse.zieh_zu_max, false)
	assert_bool(_sheet.visible).is_false()
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.KEINE))
	assert_float(_o.sheet_versatz()).is_equal(0.0)


func test_griff_unter_der_schwelle_faehrt_in_150_ms_zurueck() -> void:
	var oben: float = _sheet.position.y
	var y: float = _griff_y()
	_finger(y, true)
	_ziehen(y + _masse.zieh_zu_max - 1.0)
	_finger(y + _masse.zieh_zu_max - 1.0, false)
	assert_bool(_sheet.visible).is_true()
	assert_float(_sheet.position.y).is_greater(oben)
	await get_tree().create_timer(RUECKFAHRT_S + 0.1).timeout
	assert_float(_sheet.position.y).is_equal_approx(oben, 0.01)


func test_griff_zug_ueber_einem_knopf_loest_ihn_nicht_aus() -> void:
	var y: float = _knopf.get_global_rect().get_center().y
	_finger(y, true)
	_ziehen(y + _masse.zug_ab + 10.0)
	_finger(y + _masse.zug_ab + 10.0, false)
	assert_int(_getippt[0]).is_equal(0)
	assert_bool(_knopf.disabled).is_false()


func test_griff_tipp_mit_kleinem_zittern_bleibt_ein_tipp() -> void:
	var oben: float = _sheet.position.y
	var y: float = _knopf.get_global_rect().get_center().y
	_finger(y, true)
	_ziehen(y + _masse.zug_ab - 1.0)
	assert_float(_sheet.position.y).is_equal_approx(oben, 0.01)
	_finger(y + _masse.zug_ab - 1.0, false)
	assert_int(_getippt[0]).is_equal(1)
	assert_bool(_sheet.visible).is_true()


func test_griff_nur_der_kopf_zieht() -> void:
	var oben: float = _sheet.position.y
	var y: float = oben + _masse.griff_h + _masse.titel_h + 1.0
	_finger(y, true)
	_ziehen(y + 200.0)
	assert_float(_sheet.position.y).is_equal_approx(oben, 0.01)
	_finger(y + 200.0, false)
	assert_bool(_sheet.visible).is_true()


func test_griff_zweiter_finger_stoert_den_zug_nicht() -> void:
	var oben: float = _sheet.position.y
	var y: float = _griff_y()
	_finger(y, true)
	_ziehen(y + 30.0)
	_finger(y, true, 1)
	_ziehen(y + 150.0, 1)
	_finger(y + 150.0, false, 1)
	assert_float(_sheet.position.y).is_equal_approx(oben + 30.0, 0.01)
	assert_bool(_sheet.visible).is_true()


func test_griff_wirkt_nicht_bei_gesperrter_oberflaeche() -> void:
	var oben: float = _sheet.position.y
	_o.querformat_setzen(true)
	var y: float = _griff_y()
	_finger(y, true)
	_ziehen(y + 200.0)
	_finger(y + 200.0, false)
	assert_float(_sheet.position.y).is_equal_approx(oben, 0.01)
	assert_bool(_sheet.visible).is_true()


func test_griff_sperre_waehrend_des_zugs_stellt_das_sheet_zurueck() -> void:
	var oben: float = _sheet.position.y
	var y: float = _griff_y()
	_finger(y, true)
	_ziehen(y + 50.0)
	_o.querformat_setzen(true)
	_ziehen(y + 200.0)
	_finger(y + 200.0, false)
	assert_float(_sheet.position.y).is_equal_approx(oben, 0.01)
	assert_bool(_sheet.visible).is_true()


func test_griff_unter_einer_deckenden_flaeche_wirkt_nicht() -> void:
	var blatt := ColorRect.new()
	blatt.size = Vector2(BILD)
	_bild.add_child(blatt)
	var y: float = _griff_y()
	_finger(y, true)
	_ziehen(y + 200.0)
	_finger(y + 200.0, false)
	assert_bool(_sheet.visible).is_true()


func test_griff_sheet_wechsel_im_zug_beginnt_ohne_versatz() -> void:
	var y: float = _griff_y()
	_finger(y, true)
	_ziehen(y + 50.0)
	_o.leiste().brennpunkte_getippt.emit()
	assert_float(_o.sheet_versatz()).is_equal(0.0)
