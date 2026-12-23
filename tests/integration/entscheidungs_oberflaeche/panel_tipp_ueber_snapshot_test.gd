## Blocker aus dem Review vom 2026-12-22 (EO Stories 017, 018): Im Host trägt jedes Bild eine neue Snapshot-ID. Ein Tipp
## dauert mehrere Bilder; der Knopf muss zwischen Drücken und Loslassen derselbe bleiben, sonst kommt `pressed` nie an.
## Echte [Oberflaeche] mit Fake-Lesesicht; Drücken und Loslassen gehen als Eingabeereignisse durch den Viewport.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const BESITZER: int = 1
const LINIE_ID: int = 7
const SCHIFF_ID: int = 21
const HAFEN_ID: int = 3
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
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, EoFakeLs.schluessel_als_text,
			EoFakeLs.brennpunkte_lesen)
	_o.zeit_quelle_setzen(func() -> int: return 0)
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.kontor_quellen_setzen(Callable(), BESITZER, Callable(), Callable(), {})
	_o.karte_zweig_quellen_setzen(func(_s: Snapshot) -> BrennpunktListe: return BrennpunktListe.new(), _linie_lesen,
			_schiff_lesen, _hafen_lesen, Callable())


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


func _hafen_lesen(_s: Snapshot, _kennung: int) -> HafenPanel.Daten:
	var d := HafenPanel.Daten.new()
	d.hafen = "Rotterdam"
	var l := HafenPanel.LinienEintrag.new()
	l.id = LINIE_ID
	l.linie = "Nord"
	d.linien.append(l)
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
	await _tippen("Felder/Inhalt/Feld/Zaehler/Plus")
	assert_int(lp.ziel()).is_equal(2)


func test_linien_panel_tipp_auf_minus_ueber_neue_snapshots_waehlt() -> void:
	var lp: LinienPanel = _linien_panel_oeffnen()
	await _tippen("Felder/Inhalt/Feld/Zaehler/Minus")
	assert_int(lp.ziel()).is_equal(0)


func test_linien_panel_tipp_auf_bedarf_ueber_neue_snapshots_waehlt() -> void:
	var lp: LinienPanel = _linien_panel_oeffnen()
	await _tippen("Felder/Inhalt/Feld/Zaehler/Bedarf")
	assert_int(lp.ziel()).is_equal(3)


func test_linien_panel_tipp_auf_setzen_ueber_neue_snapshots_sendet_ein_kommando() -> void:
	var lp: LinienPanel = _linien_panel_oeffnen()
	lp.plus()
	await _tippen("Setzen")
	assert_int(_kern.gesendet.size()).is_equal(1)


func test_linien_panel_tipp_auf_schiff_oeffnet_schiffs_panel() -> void:
	_linien_panel_oeffnen()
	await _tippen("Liste/Inhalt/Schiff0")
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.SCHIFF))
	assert_int(_o.offene_kennung()).is_equal(SCHIFF_ID)


func test_schiffs_panel_tipp_auf_zur_linie_ueber_neue_snapshots_oeffnet_linie() -> void:
	_linien_panel_oeffnen()
	_o.ebene_aufsetzen(Sheet.new(Oberflaeche.SCHIFF, PackedInt64Array([SCHIFF_ID])))
	await _tippen("ZurLinie")
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.LINIE))
	assert_int(_o.offene_kennung()).is_equal(LINIE_ID)


# „Linie auflösen“ (UX `panels.md` PN-10, Liniennetz AC-73): Streifen im Panel, Kommando erst mit „Auflösen“.


func _streifen_oeffnen() -> LinienPanel:
	var lp: LinienPanel = _linien_panel_oeffnen()
	lp.plus()
	await _tippen("Liste/Inhalt/Aufloesen")
	return lp


func _texte_im_panel(lp: LinienPanel) -> String:
	var aus: PackedStringArray = PackedStringArray()
	for l: Node in lp.find_children("*", "Label", true, false):
		aus.append((l as Label).text)
	return "\n".join(aus)


func test_linien_panel_tipp_auf_aufloesen_oeffnet_streifen_ohne_kommando_und_ohne_wahl() -> void:
	var lp: LinienPanel = await _streifen_oeffnen()
	await _naechstes_bild()
	assert_bool(_o.stapel().oben().streifen_aktiv()).is_true()
	assert_bool(lp.gewaehlt()).is_false()
	assert_int(_kern.gesendet.size()).is_equal(0)
	# Z3: der Streifen ersetzt Liste und Felder; er nennt Linie, Zahl der Schiffe und „unzugeteilt“.
	for weg: String in ["Liste/Inhalt/Schiff0", "Liste/Inhalt/Aufloesen", "Felder/Inhalt/Feld", "Setzen"]:
		assert_object(lp.get_node_or_null(weg)).override_failure_message("%s steht noch" % weg).is_null()
	assert_str(_texte_im_panel(lp)).contains("Nord auflösen?")
	assert_str(_texte_im_panel(lp)).contains("1 Schiff ist danach unzugeteilt.")


func test_linien_panel_streifen_abbrechen_zeigt_das_panel_ohne_wahl() -> void:
	var lp: LinienPanel = await _streifen_oeffnen()
	await _tippen("Streifen/Abbrechen")
	await _naechstes_bild()
	assert_bool(_o.stapel().oben().streifen_aktiv()).is_false()
	assert_object(lp.get_node_or_null("Felder/Inhalt/Feld/Zaehler/Plus")).is_not_null()
	assert_object(lp.get_node_or_null("Streifen")).is_null()
	assert_bool(lp.gewaehlt()).is_false()
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_linien_panel_streifen_aufloesen_sendet_und_schliesst_den_stapel() -> void:
	await _streifen_oeffnen()
	await _tippen("Streifen/Ausfuehren")
	assert_int(_kern.gesendet.size()).is_equal(1)
	var k: Kommando = _kern.gesendet[0]
	assert_str(String(k.art)).is_equal(String(Liniennetz.ART_LINIE_AUFLOESEN))
	assert_int(k.besitzer).is_equal(BESITZER)
	assert_dict(k.nutzdaten).is_equal({Liniennetz.NUTZ_LINIE: LINIE_ID, KommandoDienst.NUTZ_EINGRIFF: 1})
	assert_bool(_o.stapel().leer()).is_true()


func test_linien_panel_streifen_nach_ablehnung_gesperrt_mit_grund() -> void:
	var lp: LinienPanel = await _streifen_oeffnen()
	_kern.antwort_senden = PruefErgebnis.new()
	_kern.antwort_senden.grund = &"linie_aufgeloest"
	await _tippen("Streifen/Ausfuehren")
	await _naechstes_bild()
	assert_bool((lp.get_node("Streifen/Ausfuehren") as Button).disabled).is_true()
	assert_str(_texte_im_panel(lp)).contains("linie_aufgeloest")
	assert_bool((lp.get_node("Streifen/Abbrechen") as Button).disabled).is_false()


# „Linien je Hafen“ (EO Regel 8, UX `panels.md`): der Weg zum Linien-Panel, wenn eine Kerbe die kurze Linie deckt.


func test_hafen_panel_tipp_auf_linie_ueber_neue_snapshots_oeffnet_linien_panel_als_ebene_2() -> void:
	_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_ID)
	await _tippen("Linien/Eintraege/Linie0")
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.LINIE))
	assert_int(_o.offene_kennung()).is_equal(LINIE_ID)
	assert_int(_o.stapel().tiefe()).is_equal(2)
	assert_array(_karte.rufe).contains([[EoFakeKarte.RUF_LINIENFILTER, LINIE_ID]])


func test_hafen_panel_zurueck_vom_linien_panel_waehlt_den_hafen_wieder() -> void:
	_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_ID)
	await _tippen("Linien/Eintraege/Linie0")
	_karte.rufe.clear()
	_o.zurueck()
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.HAFEN))
	assert_array(_karte.rufe).contains([[EoFakeKarte.RUF_HAFENAUSWAHL, HAFEN_ID]])
	_karte.rufe.clear()
	_o.schliessen()
	assert_array(_karte.rufe).contains([[EoFakeKarte.RUF_HAFENAUSWAHL, -1]])


func test_hafen_panel_schliessen_auf_ebene_2_beendet_den_linienfilter() -> void:
	_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_ID)
	await _tippen("Linien/Eintraege/Linie0")
	_karte.rufe.clear()
	_o.schliessen()
	assert_array(_karte.rufe).contains([[EoFakeKarte.RUF_LINIENFILTER, -1]])
