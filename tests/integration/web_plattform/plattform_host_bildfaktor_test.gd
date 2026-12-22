## 1 dp = 1 CSS-Pixel bei jedem Gerätefaktor (ADR-0009 §2): Das Canvas hat CSS-Größe mal Gerätefaktor. Der Host setzt den
## Faktor des Ports als Inhaltsskalierung des Fensters; ohne ihn wäre die Anzeige bei Faktor 3 nur ein Drittel so groß.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const CSS: Vector2i = Vector2i(390, 844)

var _groesse_vorher: Vector2i = Vector2i.ZERO
var _faktor_vorher: float = 1.0
var _port: PlattformPort = null
var _bruecke: FakePlattformBruecke = null


func before_test() -> void:
	_groesse_vorher = get_tree().root.size
	_faktor_vorher = get_tree().root.content_scale_factor


func after_test() -> void:
	get_tree().root.content_scale_factor = _faktor_vorher
	get_tree().root.size = _groesse_vorher


# Produktionsstart der Hauptszene mit dem Port `_port` oder, wenn er fehlt, der WebPlattform über `_bruecke`.
func _host() -> Host:
	var h: Host = load(HOST_SZENE).instantiate()
	h.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.adapter_fabrik = func() -> SpeicherAdapter: return FakeAdapter.ohne_datenbank()
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.plattform = _port
		e.web_bruecke = _bruecke
		if _bruecke != null:
			e.tag_quelle = func(n: StringName) -> bool: return n == &"web"
	add_child(h)
	return auto_free(h)


func _sichtbar() -> Vector2:
	return get_tree().root.get_visible_rect().size


func test_bild_hat_bei_jedem_faktor_die_css_groesse(faktor: float, _test_parameters := [[1.0], [2.0], [3.0], [2.625]]) -> void:
	var fake: FestePlattform = FestePlattform.new()
	fake.bildfaktor_setzen(faktor)
	_port = fake
	_bruecke = null
	get_tree().root.size = Vector2i(Vector2(CSS) * faktor)

	_host()

	assert_float(get_tree().root.content_scale_factor).is_equal_approx(faktor, 0.0001)
	assert_vector(_sichtbar()).is_equal_approx(Vector2(CSS), Vector2(1.0, 1.0))


func test_faktorwechsel_im_betrieb_skaliert_neu() -> void:
	var fake: FestePlattform = FestePlattform.new()
	_port = fake
	_bruecke = null
	get_tree().root.size = CSS
	_host()

	get_tree().root.size = CSS * 3
	fake.bildfaktor_setzen(3.0)
	assert_vector(_sichtbar()).is_equal(Vector2(CSS))

	# Browser-Zoom 200 %: gleiche Pixelzahl, halb so viele CSS-Pixel.
	fake.bildfaktor_setzen(6.0)
	assert_vector(_sichtbar()).is_equal(Vector2(CSS) / 2.0)


func test_drehen_bei_faktor_3_schaltet_querformat() -> void:
	_port = null
	_bruecke = FakePlattformBruecke.new()
	_bruecke.fensterbreite = 390.0
	get_tree().root.size = CSS * 3
	var h: Host = _host()
	_bruecke.einspeisen(WebPlattform.MELDUNG_BILDFAKTOR, 3.0, -1)
	assert_bool(h.plattform().lage().querformat).is_false()

	_bruecke.fensterbreite = 844.0
	get_tree().root.size = Vector2i(CSS.y, CSS.x) * 3

	assert_vector(_sichtbar()).is_equal(Vector2(844, 390))
	assert_bool(h.plattform().lage().querformat).is_true()


func test_safe_area_und_tastatur_folgen_dem_faktor() -> void:
	_port = null
	_bruecke = FakePlattformBruecke.new()
	_bruecke.fensterbreite = 390.0
	get_tree().root.size = CSS * 3
	var h: Host = _host()
	_bruecke.einspeisen(WebPlattform.MELDUNG_SAFE, {"o": 47.0, "r": 0.0, "u": 34.0, "l": 0.0}, -1)
	_bruecke.einspeisen(WebPlattform.MELDUNG_TASTATUR, 300.0, -1)

	_bruecke.einspeisen(WebPlattform.MELDUNG_BILDFAKTOR, 3.0, -1)

	assert_float(h.plattform().lage().safe_o).is_equal_approx(47.0, 0.001)
	assert_float(h.plattform().lage().safe_u).is_equal_approx(34.0, 0.001)
	assert_float(h.plattform().lage().tastatur_hoehe).is_equal_approx(300.0, 0.001)


func test_texteingabe_und_tippflaeche_liegen_bei_faktor_3_an_derselben_css_stelle() -> void:
	_port = null
	_bruecke = FakePlattformBruecke.new()
	_bruecke.fensterbreite = 390.0
	get_tree().root.size = CSS * 3
	var h: Host = _host()
	_bruecke.einspeisen(WebPlattform.MELDUNG_BILDFAKTOR, 3.0, -1)
	var platz: Rect2 = Rect2(20, 500, 200, 48)

	h.plattform().texteingabe_oeffnen(&"name", "", platz)
	h.plattform().tippflaeche_setzen(PlattformPort.TIPPFLAECHE_EXPORT_TEXT, PlattformPort.TIPP_TEXT_KOPIEREN, platz, "x",
			PackedByteArray([1]))

	assert_that(_bruecke.aufrufe().back()[&"rechteck"]).is_equal(platz)
	assert_that(_bruecke.tippflaechen()[PlattformPort.TIPPFLAECHE_EXPORT_TEXT][&"rechteck"]).is_equal(platz)


func test_ungueltiger_faktor_aendert_nichts() -> void:
	_bruecke = FakePlattformBruecke.new()
	var p: WebPlattform = WebPlattform.new(_bruecke, func() -> float: return 390.0)
	var gemeldet: Array[float] = []
	p.bildfaktor_geaendert.connect(func(f: float) -> void: gemeldet.append(f))
	for wert: Variant in [0.0, -2.0, NAN, INF, "3", null]:
		_bruecke.einspeisen(WebPlattform.MELDUNG_BILDFAKTOR, wert, -1)
	assert_float(p.bildfaktor()).is_equal(1.0)
	_bruecke.einspeisen(WebPlattform.MELDUNG_BILDFAKTOR, 3.0, -1)
	_bruecke.einspeisen(WebPlattform.MELDUNG_BILDFAKTOR, 3.0, -1)
	assert_array(gemeldet).is_equal([3.0])
