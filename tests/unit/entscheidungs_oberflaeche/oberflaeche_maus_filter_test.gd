## Story 023 Teil E: Die Karte fängt Tipps selbst (MOUSE_FILTER_STOP). Die volle Wurzel der Oberfläche lässt sie durch,
## nur sichtbare Flächen (Sheet, Leiste, Band), der abdeckende Querformat-Hinweis und die Sperre des Spielstands fangen sie.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"


func _oberflaeche() -> Oberflaeche:
	var o: Oberflaeche = auto_free((load(SZENE) as PackedScene).instantiate())
	add_child(o)
	return o


func test_oberflaeche_maus_filter_wurzel_laesst_tipps_zur_karte() -> void:
	var o: Oberflaeche = _oberflaeche()
	assert_int(o.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)


func test_oberflaeche_maus_filter_volle_container_lassen_tipps_durch() -> void:
	var o: Oberflaeche = _oberflaeche()
	var wurzel_rect: Rect2 = Rect2(Vector2.ZERO, o.size)
	for kind: Node in o.get_children():
		var c: Control = kind as Control
		if c == null or c is QuerformatHinweis or c is SpielstandSperre:
			continue
		# Ein Container über die volle Fläche darf keine Tipps fangen.
		if c.get_rect().encloses(wurzel_rect) and o.size != Vector2.ZERO:
			assert_int(c.mouse_filter).override_failure_message(String(c.name)).is_equal(Control.MOUSE_FILTER_IGNORE)


func test_oberflaeche_maus_filter_sheet_leiste_und_band_fangen_tipps() -> void:
	var o: Oberflaeche = _oberflaeche()
	assert_int(o.sheet().mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)
	assert_int(o.leiste().mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)
	assert_int(o.hinweisband().mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)


func test_oberflaeche_maus_filter_querformat_hinweis_deckt_ab() -> void:
	var o: Oberflaeche = _oberflaeche()
	assert_int(o.querformat_ebene().mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)


func test_oberflaeche_maus_filter_sperre_deckt_nur_sichtbar_ab() -> void:
	var o: Oberflaeche = _oberflaeche()
	assert_int(o.sperre_ueber_der_karte().mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)
	assert_bool(o.sperre_ueber_der_karte().visible).is_false()
