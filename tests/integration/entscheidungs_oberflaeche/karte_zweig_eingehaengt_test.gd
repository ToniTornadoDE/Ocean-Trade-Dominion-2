## EO Story 023 Teil B (Einhängen, Karte- und Leisten-Zweig): Treffer auf der Karte und die Leiste öffnen das richtige
## Panel im Stapel mit Inhaltsknoten — Brennpunktliste aus der Leiste, Linien-Panel bei `eigene_linie` (Schiffs-Panel als
## Ebene 2), Hafen-Panel bei `hafen`, Infokarte bei `fremde_linie`. Werte aus den Wertedateien, Leser als Fakes.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const T0_MS: int = 10000
const BESITZER: int = 0
const LINIE_ID: int = 7
const SCHIFF_ID: int = 31
const HAFEN_ID: int = 3

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _o: Oberflaeche
var _liste: BrennpunktListe
var _gelesen: Array[Array] = []


func before_test() -> void:
	_gelesen.clear()
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_liste = BrennpunktListe.new()
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, HostOberflaeche.schluessel_als_text,
			EoFakeLs.brennpunkte_lesen)
	_o.zeit_quelle_setzen(func() -> int: return T0_MS)
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.karte_zweig_quellen_setzen(func(_s: Snapshot) -> BrennpunktListe: return _liste, _linie_lesen, _schiff_lesen,
			_hafen_lesen, _fremde_lesen)


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _linie_lesen(_s: Snapshot, kennung: int) -> LinienPanel.Daten:
	_gelesen.append([&"linie", kennung])
	var d := LinienPanel.Daten.new()
	d.linie_id = kennung
	var e := LinienPanel.SchiffEintrag.new()
	e.id = SCHIFF_ID
	d.schiffe.append(e)
	return d


func _schiff_lesen(_s: Snapshot, kennung: int) -> SchiffsPanel.Daten:
	_gelesen.append([&"schiff", kennung])
	var d := SchiffsPanel.Daten.new()
	d.schiff_id = kennung
	return d


func _hafen_lesen(_s: Snapshot, kennung: int) -> HafenPanel.Daten:
	_gelesen.append([&"hafen", kennung])
	return HafenPanel.Daten.new()


func _fremde_lesen(_s: Snapshot, kennung: int) -> InfokarteFremdeLinie.Daten:
	_gelesen.append([&"fremde_linie", kennung])
	return InfokarteFremdeLinie.Daten.new()


func test_karte_zweig_eigene_linie_oeffnet_linien_panel_mit_leser_der_kennung() -> void:
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_ID)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.LINIE)
	assert_object(_o.inhalt_knoten()).is_instanceof(LinienPanel)
	assert_array(_gelesen).contains([[&"linie", LINIE_ID]])


func test_karte_zweig_schiff_aus_linien_panel_oeffnet_schiffs_panel_als_ebene_2() -> void:
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_ID)
	(_o.inhalt_knoten() as LinienPanel).schiff_gewaehlt.emit(SCHIFF_ID)
	assert_int(_o.stapel().ebenen().size()).is_equal(2)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.SCHIFF)
	assert_object(_o.inhalt_knoten()).is_instanceof(SchiffsPanel)
	assert_array(_gelesen).contains([[&"schiff", SCHIFF_ID]])


func test_karte_zweig_hafen_oeffnet_hafen_panel() -> void:
	_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_ID)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.HAFEN)
	assert_object(_o.inhalt_knoten()).is_instanceof(HafenPanel)
	assert_array(_gelesen).contains([[&"hafen", HAFEN_ID]])


func test_karte_zweig_fremde_linie_oeffnet_infokarte() -> void:
	_karte.melden(Oberflaeche.TREFFER_FREMDE_LINIE, LINIE_ID)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.INFOKARTE_FREMDE_LINIE)
	assert_object(_o.inhalt_knoten()).is_instanceof(InfokarteFremdeLinie)
	assert_array(_gelesen).contains([[&"fremde_linie", LINIE_ID]])


func test_karte_zweig_leiste_oeffnet_brennpunktliste_mit_eintraegen() -> void:
	var g: Array[StringName] = []
	_liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.ENGPASS, HAFEN_ID, 0, 1200, g))
	_liste.gesamt = 1
	_o.leiste().brennpunkte_getippt.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKTLISTE)
	assert_object(_o.brennpunktliste()).is_not_null()
	assert_int(_o.brennpunktliste().eintraege().size()).is_equal(1)
	assert_object(_o.inhalt_knoten().get_node_or_null(^"Eintrag0")).is_not_null()


func test_karte_zweig_schliessen_raeumt_brennpunktliste_ab() -> void:
	_o.leiste().brennpunkte_getippt.emit()
	_o.schliessen()
	assert_object(_o.brennpunktliste()).is_null()
	assert_object(_o.inhalt_knoten()).is_null()


func test_karte_zweig_leiste_h_geht_nur_mit_masse_an_die_karte() -> void:
	assert_bool(_karte.ruf_namen().has(EoFakeKarte.RUF_LEISTE_H)).is_false()
	var karte2: EoFakeKarte = auto_free(EoFakeKarte.new())
	var o2: Oberflaeche = load(SZENE).instantiate() as Oberflaeche
	add_child(o2)
	o2.set_process(false)
	o2.einrichten(_ls, _kern, EoFakePrognose.new(), karte2, HostOberflaeche.schluessel_als_text,
			EoFakeLs.brennpunkte_lesen, OberflaecheMasse.aus_text(_lesen(HostOberflaeche.PFAD_MASSE)))
	assert_array(karte2.ruf_namen()).contains([EoFakeKarte.RUF_LEISTE_H])
	o2.free()
