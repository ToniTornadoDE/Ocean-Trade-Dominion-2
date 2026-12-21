## EO Story 019: Querformat-Hinweis (AC-26, Regel 23, TR-oberflaeche-011) und Systemgeste Zurück (AC-30, Edge Cases,
## TR-oberflaeche-008). Lage und Geste kommen über [FestePlattform] wie im Host über `Host.plattform()` (ADR-0009 §5,
## §12). Tipps laufen als echte Maus-Ereignisse über den Viewport. Der Web-Beleg von AC-30 (Playwright) liegt außerhalb.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
## Wortlaute aus GDD Regel 2 und Regel 23 als Fixture der Sprachschlüssel.
const TEXTE: Dictionary = {
	&"eo_leiste_brennpunkte_n": "{n} Brennpunkte",
	&"eo_leiste_brennpunkte": "Brennpunkte",
	&"eo_leiste_kontor": "Kontor",
	&"eo_leiste_nah": "Nah",
	&"eo_leiste_welt": "Welt",
	&"eo_querformat_hinweis": "Ocean Trade Dominion läuft im Hochformat. Bitte das Gerät drehen.",
}
## Kennungen der Fixtures (eigene Linie Nord, Hafen Hamburg, Brennpunkt Rotterdam).
const LINIE_NORD: int = 3
const HAFEN_HAMBURG: int = 1
const BRENNPUNKT_ROTTERDAM: int = 7
## Bild von `EO_REF` (GDD Fixtures) und das gedrehte Bild aus AC-26.
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const QUER_BILD: Vector2i = Vector2i(844, 390)

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _plattform: FestePlattform
var _bild: SubViewport
var _o: Oberflaeche


func before_test() -> void:
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_plattform = FestePlattform.new()
	_bild = auto_free(SubViewport.new())
	_bild.size = EO_REF_BILD
	add_child(_bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	var texte: Callable = func(k: StringName) -> String: return TEXTE[k]
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, texte, EoFakeLs.brennpunkte_lesen)
	_o.plattform_verbinden(_plattform, texte)


# AC-26: Linien-Panel mit Wahl offen; das Bild dreht auf 844 × 390. Dazwischen nur der Hinweis über allem, kein Tipp und
# kein Kartentreffer wirkt; danach ist dasselbe Panel (dasselbe Sheet-Objekt, Träger der Wahl) offen, kein Kommando.
func test_querformat_zeigt_nur_den_hinweis_und_danach_ist_das_panel_mit_derselben_wahl_offen() -> void:
	await _layout()
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	var panel: Sheet = _o.stapel().oben()

	_drehen(true)
	await _layout()
	assert_bool(_o.querformat_ebene().visible).is_true()
	assert_int(_o.eingabe_sperre().wirksam()).is_equal(EingabeSperre.Grund.QUERFORMAT)
	assert_str(_o.querformat_ebene().text()).is_equal(TEXTE[&"eo_querformat_hinweis"])
	assert_vector(_o.querformat_ebene().size).is_equal(Vector2(QUER_BILD))
	assert_int(_o.querformat_ebene().get_index()).is_equal(_letzter_control_index())
	_tippen(Vector2(QUER_BILD) / 2.0)
	_tippen(_o.leiste().pillen()[0].get_global_rect().get_center())
	_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_HAMBURG)
	assert_bool(is_same(_o.stapel().oben(), panel)).is_true()
	_drehen(false)

	assert_bool(_o.querformat_ebene().visible).is_false()
	assert_int(_o.eingabe_sperre().wirksam()).is_equal(EingabeSperre.Grund.KEINE)
	assert_int(_o.stapel().tiefe()).is_equal(1)
	assert_bool(is_same(_o.stapel().oben(), panel)).is_true()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.LINIE)
	assert_int(_o.offene_kennung()).is_equal(LINIE_NORD)
	assert_array(_kern.gesendet).is_empty()
	assert_array(_kern.geprueft).is_empty()


# AC-26 Gegenprobe: Die Ebene fängt Tipps selbst ab und ist nicht bei der Sperre angemeldet; im Hochformat ist sie aus.
func test_querformat_ebene_faengt_tipps_ab_und_folgt_der_lage_schon_beim_verbinden() -> void:
	assert_int(_o.querformat_ebene().mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)
	assert_bool(_o.querformat_ebene().visible).is_false()
	var quer: FestePlattform = FestePlattform.new(PlattformLage.new({&"querformat": true}))

	_o.plattform_verbinden(quer, func(k: StringName) -> String: return TEXTE[k])

	assert_bool(_o.querformat_ebene().visible).is_true()
	_plattform.lage_setzen(PlattformLage.new())
	assert_bool(_o.querformat_ebene().visible).is_true()


# AC-30 Ebene 2: Die Geste wirkt wie „‹ Zurück“; Ebene 1 bleibt offen.
func test_systemgeste_in_ebene_2_wirkt_wie_zurueck() -> void:
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	_o.ebene_aufsetzen(Sheet.new(Oberflaeche.HAFEN, PackedInt64Array([HAFEN_HAMBURG])))
	assert_int(_o.stapel().tiefe()).is_equal(2)

	_plattform.zurueck_einspeisen()

	assert_int(_o.stapel().tiefe()).is_equal(1)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.LINIE)


# AC-30 Ebene 1: Die Geste wirkt wie Schließen; der Karten-Ruf der Ebene 1 endet, die Oberkante wird neu gemeldet.
func test_systemgeste_in_ebene_1_wirkt_wie_schliessen() -> void:
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	var rufe_vorher: int = _karte.ruf_namen().size()

	_plattform.zurueck_einspeisen()

	assert_bool(_o.stapel().leer()).is_true()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_array(_karte.ruf_namen().slice(rufe_vorher)).contains_exactly([EoFakeKarte.RUF_LINIENFILTER, EoFakeKarte.RUF_SHEET_OBERKANTE])


# AC-30 Ruhe: Die Geste wirkt gar nicht.
func test_systemgeste_in_ruhe_wirkt_nicht() -> void:
	var gewechselt: Array[StringName] = []
	_o.oberflaeche_gewechselt.connect(func(art: StringName, _k: int) -> void: gewechselt.append(art))

	_plattform.zurueck_einspeisen()

	assert_bool(_o.stapel().leer()).is_true()
	assert_array(gewechselt).is_empty()
	assert_array(_karte.ruf_namen()).is_empty()


# AC-30 mit Regel 23 und States: Im Querformat und bei stehendem Einstieg-Schritt wirkt die Geste nicht.
func test_systemgeste_bei_gesperrter_eingabe_wirkt_nicht() -> void:
	_o.brennpunkt_sheet_oeffnen(BRENNPUNKT_ROTTERDAM)
	_drehen(true)
	_plattform.zurueck_einspeisen()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	_drehen(false)
	EoFake19.new(_o).schritt_melden(true)

	_plattform.zurueck_einspeisen()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)


# Control-Manifest: Der Code der Oberfläche nennt `JavaScriptBridge` nie (ADR-0009, Forbidden); Kommentare zählen nicht.
func test_oberflaeche_nennt_javascript_bridge_nicht() -> void:
	var treffer: Array[String] = []

	for datei: String in DirAccess.get_files_at("res://src/anzeige/oberflaeche"):
		if datei.ends_with(".gd"):
			treffer.append_array(_bridge_im_code(datei, FileAccess.get_file_as_string("res://src/anzeige/oberflaeche/" + datei)))

	assert_array(treffer).is_empty()
	assert_array(_bridge_im_code("kopie.gd", "JavaScriptBridge.eval(\"x\")\n")).is_not_empty()
	assert_array(_bridge_im_code("kopie.gd", "## JavaScriptBridge nie selbst\n")).is_empty()


# Zeilen von [param name], die `JavaScriptBridge` außerhalb eines Kommentars nennen.
func _bridge_im_code(name: String, text: String) -> Array[String]:
	var treffer: Array[String] = []
	for zeile: String in text.split("\n"):
		var code: String = zeile.get_slice("#", 0)
		if code.contains("JavaScriptBridge"):
			treffer.append(name + ": " + zeile.strip_edges())
	return treffer


# Dreht das Gerät: Bildgröße und Lage wie vom Host gemeldet.
func _drehen(quer: bool) -> void:
	_bild.size = QUER_BILD if quer else EO_REF_BILD
	_plattform.lage_setzen(PlattformLage.new({&"querformat": quer}))


func _layout() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


# Echter Tipp an [param punkt]: Maustaste drücken und lösen.
func _tippen(punkt: Vector2) -> void:
	for gedrueckt: bool in [true, false]:
		var e: InputEventMouseButton = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = gedrueckt
		e.position = punkt
		e.global_position = punkt
		_o.get_viewport().push_input(e)


func _letzter_control_index() -> int:
	var letzter: int = -1
	for kind: Node in _o.get_children():
		if kind is Control:
			letzter = kind.get_index()
	return letzter
