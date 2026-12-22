## Blocker aus dem Review vom 2026-12-22 (EO Stories 017, 018): Im Host trägt jedes Bild eine neue Snapshot-ID. Ein Tipp
## dauert mehrere Bilder; der Knopf muss zwischen Drücken und Loslassen derselbe bleiben, sonst kommt `pressed` nie an.
## Echte [Oberflaeche] mit Fake-Lesesicht; Drücken und Loslassen gehen als Eingabeereignisse durch den Viewport.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const BESITZER: int = 1
const LINIE_ID: int = 7
const SCHIFF_ID: int = 21
## Bilder zwischen Drücken und Loslassen (ein kurzer Tipp bei 60 Bildern je Sekunde).
const BILDER_GEDRUECKT: int = 5

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _bild: SubViewport
var _o: Oberflaeche


func before_test() -> void:
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_bild = auto_free(SubViewport.new())
	_bild.size = EO_REF_BILD
	add_child(_bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, HostOberflaeche.schluessel_als_text,
			EoFakeLs.brennpunkte_lesen)
	_o.zeit_quelle_setzen(func() -> int: return 0)
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.karte_zweig_quellen_setzen(func(_s: Snapshot) -> BrennpunktListe: return BrennpunktListe.new(), _linie_lesen,
			_schiff_lesen, Callable(), Callable())


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _linie_lesen(_s: Snapshot, kennung: int) -> LinienPanel.Daten:
	var d := LinienPanel.Daten.new()
	d.linie_id = kennung
	d.linie = "Nord"
	d.aktuell = 1
	d.frei = 2
	d.bedarf = 3
	d.flotte_max = 6
	var s := LinienPanel.SchiffEintrag.new()
	s.id = SCHIFF_ID
	s.text = "Feeder"
	d.schiffe.append(s)
	return d


func _schiff_lesen(_s: Snapshot, kennung: int) -> SchiffsPanel.Daten:
	var d := SchiffsPanel.Daten.new()
	d.schiff_id = kennung
	d.klasse = "Feeder"
	d.linie_id = LINIE_ID
	d.linie = "Nord"
	return d


# Ein Bild wie im Host: [EoFakeLs] vergibt je Aufruf eine neue Snapshot-ID, dann `_process` der Wurzel.
func _naechstes_bild() -> void:
	_o._process(0.0)
	await get_tree().process_frame


func _taste(ort: Vector2, gedrueckt: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if gedrueckt else 0
	e.pressed = gedrueckt
	e.position = ort
	e.global_position = ort
	_bild.push_input(e, true)


# Drückt den Knopf am Pfad [param pfad] des Inhaltsknotens, lässt mehrere Bilder laufen und lässt am selben Ort los.
func _tippen(pfad: String) -> void:
	await _naechstes_bild()
	await _naechstes_bild()
	var b: Button = _o.inhalt_knoten().get_node(pfad) as Button
	var ort: Vector2 = b.get_global_rect().get_center()
	_taste(ort, true)
	for _i: int in BILDER_GEDRUECKT:
		await _naechstes_bild()
	_taste(ort, false)


func _linien_panel_oeffnen() -> LinienPanel:
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_ID)
	return _o.inhalt_knoten() as LinienPanel


func test_linien_panel_tipp_auf_plus_ueber_neue_snapshots_waehlt() -> void:
	var lp: LinienPanel = _linien_panel_oeffnen()
	await _tippen("Feld/Zaehler/Plus")
	assert_int(lp.ziel()).is_equal(2)


func test_linien_panel_tipp_auf_minus_ueber_neue_snapshots_waehlt() -> void:
	var lp: LinienPanel = _linien_panel_oeffnen()
	await _tippen("Feld/Zaehler/Minus")
	assert_int(lp.ziel()).is_equal(0)


func test_linien_panel_tipp_auf_bedarf_ueber_neue_snapshots_waehlt() -> void:
	var lp: LinienPanel = _linien_panel_oeffnen()
	await _tippen("Feld/Zaehler/Bedarf")
	assert_int(lp.ziel()).is_equal(3)


func test_linien_panel_tipp_auf_setzen_ueber_neue_snapshots_sendet_ein_kommando() -> void:
	var lp: LinienPanel = _linien_panel_oeffnen()
	lp.plus()
	await _tippen("Setzen")
	assert_int(_kern.gesendet.size()).is_equal(1)


func test_linien_panel_tipp_auf_schiff_oeffnet_schiffs_panel() -> void:
	_linien_panel_oeffnen()
	await _tippen("Schiff0")
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.SCHIFF))
	assert_int(_o.offene_kennung()).is_equal(SCHIFF_ID)


func test_schiffs_panel_tipp_auf_zur_linie_ueber_neue_snapshots_oeffnet_linie() -> void:
	_linien_panel_oeffnen()
	_o.ebene_aufsetzen(Sheet.new(Oberflaeche.SCHIFF, PackedInt64Array([SCHIFF_ID])))
	await _tippen("ZurLinie")
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.LINIE))
	assert_int(_o.offene_kennung()).is_equal(LINIE_ID)
