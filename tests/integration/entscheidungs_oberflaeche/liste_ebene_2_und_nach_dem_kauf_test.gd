## EO Story 031: Brennpunkt-Sheet als Ebene 2 der Liste mit Fokus und neu gelesener Liste; im Investieren-Blatt „Gekauft“
## (IV-4), Linien-Vorschau im Takt-Schritt, Nachweis im Streifen (IV-4a) und „Preis geändert“ (IV-6). Echte [Oberflaeche] und
## echte Texte; Karte, Kern, Prognose und Quellen sind Doubles.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const BILD_320: Vector2i = Vector2i(320, 568)
const BESITZER: int = 1
const HAFEN_ID: int = 3
const LINIE_ID: int = 7
const LINIE_OHNE_HAFEN: int = 9
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const REGION: int = 4
const KAIS_MAX: int = 4
const WARNUNG: String = "Damit bleibt der Nachweis ab Do 06:00 ohne Ergebnis."
const NAMEN: Dictionary = {HAMBURG: "Hamburg", ROTTERDAM: "Rotterdam", 5: "New York", 6: "Schanghai"}

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _bild: SubViewport
var _o: Oberflaeche
var _texte: Dictionary
var _liste: BrennpunktListe
var _warnung: String = ""
var _preis: int = 30000
# Neue Zahl der Kais im Kaikauf.
var _zahl: int = 3


func before_test() -> void:
	_warnung = ""
	_preis = 30000
	_zahl = 3
	_texte = (JSON.parse_string(_lesen(HostOberflaeche.PFAD_TEXTE)) as Dictionary)["texte"]
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_liste = BrennpunktListe.new()
	_liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, HAFEN_ID, LINIE_ID, 1200, []))
	_liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, LINIE_OHNE_HAFEN, 1100, []))
	_liste.gesamt = 2
	_bild = auto_free(SubViewport.new())
	_bild.size = EO_REF_BILD
	add_child(_bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, _text, EoFakeLs.brennpunkte_lesen,
			OberflaecheMasse.aus_text(_lesen(HostOberflaeche.PFAD_MASSE)))
	_o.zeit_quelle_setzen(func() -> int: return 0)
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.karte_zweig_quellen_setzen(func(_s: Snapshot) -> BrennpunktListe: return _liste, Callable(), Callable(),
			func(_s: Snapshot, _k: int) -> HafenPanel.Daten: return HafenPanel.Daten.new(), Callable())
	_o.brennpunkt_quellen_setzen(_kandidaten, 3)
	_o.kontor_quellen_setzen(Callable(), BESITZER, Callable(), Callable(), {})
	_o.investieren_quellen_setzen(_quellen(), _text, func(_b: int) -> int: return Hafenwahl.KEIN_HAFEN)


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _text(schluessel: StringName) -> String:
	return String(_texte.get(String(schluessel), String(schluessel)))


func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = BESITZER
	k.art = art
	k.nutzdaten = nutzdaten
	return k


func _kandidaten(bp: Brennpunkt) -> Array[Kommando]:
	return [_kommando(SchiffeApi.ART_SCHIFFSZAHL_SETZEN, {SchiffeApi.NUTZ_LINIE: bp.linie, SchiffeApi.NUTZ_SOLL: 2})]


func _quellen() -> InvestierenBlatt.Quellen:
	var q: InvestierenBlatt.Quellen = InvestierenBlatt.Quellen.new()
	q.eintraege = func() -> Dictionary:
		return {"waehlbar": PackedInt64Array(NAMEN.keys()), "nicht_erschlossen": PackedInt64Array(),
				"hohl": PackedInt64Array(), "region": REGION, "haefen_min": 2, "haefen_max": 4}
	q.vorpruefen = func(_k: Kommando) -> StringName: return InvestierenBlatt.VORPRUEFUNG_OK
	q.grund_text = _text
	q.hafen_name = func(h: int) -> String: return NAMEN[h]
	q.kai_kommando = func(h: int) -> Kommando:
		return _kommando(Investitionen.ART_KAI_KAUFEN, Investitionen.kai_nutzdaten(h, _zahl, _preis))
	q.linie_kommando = func(haefen: PackedInt64Array, stufe: int) -> Kommando:
		return _kommando(Investitionen.ART_LINIE_KAUFEN, Investitionen.linie_nutzdaten(Array(haefen), stufe, _preis))
	q.region_kommando = func(r: int) -> Kommando:
		return _kommando(Investitionen.ART_REGION_ERSCHLIESSEN, {Investitionen.NUTZ_REGION: r})
	q.region_haefen = func(_r: int) -> PackedInt64Array: return PackedInt64Array()
	q.linie_preis = func() -> String: return str(_preis)
	q.streifen_zu = func(k: Kommando) -> Bestaetigungsstreifen:
		var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
		st.art = k.art
		st.zeilen = PackedStringArray(["Kauf?", "Preis %d" % _preis])
		st.schluss_zeile = "Nicht rückbaubar."
		st.ausfuehren_text = "Kaufen"
		st.abbrechen_text = "Abbrechen"
		return st
	q.takt_stufen = func(_h: PackedInt64Array) -> Array[Dictionary]:
		return [{"h": 24, "bedarf": 1}, {"h": 12, "bedarf": 2}, {"h": 8, "bedarf": 3}, {"h": 6, "bedarf": 4}] as Array[Dictionary]
	q.nachweis = func() -> Dictionary: return {"warnung": _warnung, "stand": _text(&"eo_inv_nachweis_ja")}
	q.gekauft = func(k: Kommando) -> Dictionary:
		return {"zeile": "Gekauft: %s." % k.art, "eintrag": "Linie Hamburg – Rotterdam", "unterzeile": "gekauft"}
	return q


# Brennpunktliste ----------------------------------------------------------------------------------------------------


func _liste_oeffnen_und_tippen(index: int) -> void:
	_o.leiste().brennpunkte_getippt.emit()
	(_o.inhalt_knoten().find_child("Eintrag%d" % index, false, false) as Button).pressed.emit()


func _fokusse() -> Array:
	return _karte.rufe.filter(func(r: Array) -> bool: return r[0] == EoFakeKarte.RUF_FOKUS).map(
			func(r: Array) -> Array: return r[1])


func test_liste_eintrag_oeffnet_sheet_als_ebene_2_mit_fokus() -> void:
	_liste_oeffnen_und_tippen(0)
	assert_int(_o.stapel().tiefe()).is_equal(2)
	assert_str(_o.stapel().ebenen()[0].art).is_equal(Oberflaeche.BRENNPUNKTLISTE)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_array(_fokusse()).is_equal([[[HAFEN_ID, Oberflaeche.BRENNPUNKT_ORT_HAFEN]]])


func test_liste_zurueck_zeigt_die_liste_neu_gelesen_und_loest_den_fokus() -> void:
	_liste_oeffnen_und_tippen(0)
	var liste: EoBrennpunktliste = _o.brennpunktliste()
	_liste.eintraege.remove_at(0)
	_o.zurueck()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKTLISTE)
	assert_object(_o.brennpunktliste()).is_same(liste)
	assert_int(_o.brennpunktliste().eintraege().size()).is_equal(1)
	assert_object(_o.inhalt_knoten().find_child("Eintrag0", false, false)).is_not_null()
	assert_object(_o.inhalt_knoten().find_child("Eintrag1", false, false)).is_null()
	assert_array(_fokusse().back()).is_empty()


func test_liste_zurueck_verwirft_die_wahl_im_sheet() -> void:
	_liste_oeffnen_und_tippen(0)
	assert_bool(_o.brennpunkt_sheet().tippen(0)).is_true()
	_o.zurueck()
	(_o.inhalt_knoten().find_child("Eintrag0", false, false) as Button).pressed.emit()
	assert_bool(_o.brennpunkt_sheet().gewaehlt(0)).is_false()
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_liste_liest_nach_angenommener_massnahme_unter_dem_sheet_neu() -> void:
	_liste_oeffnen_und_tippen(0)
	_o.brennpunkt_sheet().tippen(0)
	_liste.eintraege.remove_at(1)
	_o.brennpunkt_sheet().bestaetigen(0)
	assert_int(_o.brennpunktliste().eintraege().size()).is_equal(1)


func test_liste_schliesst_wenn_das_sheet_ein_hafen_panel_oeffnet() -> void:
	_liste_oeffnen_und_tippen(0)
	(_o.inhalt_knoten().find_child("HafenAnsehen", false, false) as Button).pressed.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.HAFEN)
	assert_str(_o.stapel().ebenen()[0].art).is_equal(Oberflaeche.BRENNPUNKT)
	assert_object(_o.brennpunktliste()).is_null()


func test_liste_schliessen_im_sheet_loest_den_fokus() -> void:
	_liste_oeffnen_und_tippen(1)
	_o.schliessen()
	assert_bool(_o.stapel().leer()).is_true()
	assert_array(_fokusse().back()).is_empty()
	assert_object(_o.brennpunktliste()).is_null()


# Investieren-Blatt --------------------------------------------------------------------------------------------------


func _k() -> EoInvestierenBlattKnoten:
	return _o.inhalt_knoten() as EoInvestierenBlattKnoten


func _tippen(schluessel: StringName) -> void:
	_k().knopf(schluessel).pressed.emit()


func _blatt_oeffnen() -> void:
	_o.leiste().kontor_getippt.emit()
	_o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)


func _kai_streifen() -> void:
	_blatt_oeffnen()
	_tippen(EoInvestierenBlattKnoten.T_KAI_KAUFEN)
	_karte.melden(Oberflaeche.TREFFER_HAFEN, ROTTERDAM)
	_tippen(EoInvestierenBlattKnoten.T_WEITER)


func _takt(haefen: Array = [HAMBURG, ROTTERDAM]) -> void:
	_blatt_oeffnen()
	_tippen(EoInvestierenBlattKnoten.T_NEUE_LINIE)
	for h: int in haefen:
		_karte.melden(Oberflaeche.TREFFER_HAFEN, h)
	_tippen(EoInvestierenBlattKnoten.T_WEITER_TAKT)


func _zeilen() -> PackedStringArray:
	var aus: PackedStringArray = PackedStringArray()
	for kind: Node in _k().get_children():
		if kind is Label and (kind as Label).visible:
			aus.append((kind as Label).text)
		elif kind is EoHinweisZeile:
			aus.append("! " + (kind as EoHinweisZeile).text())
	return aus


func test_gekauft_kai_steht_mit_kerbe_bis_zur_naechsten_wahl() -> void:
	_kai_streifen()
	_tippen(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_int(_kern.gesendet.size()).is_equal(1)
	assert_str(_zeilen()[0]).is_equal("Gekauft: kai_kaufen.")
	var kai := _k().knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN) as EoZweiZeilenEintrag
	assert_bool(kai.hat_kerbe()).is_true()
	assert_str(kai.unterzeile_text()).is_equal("gekauft")
	assert_object(_k().linien_eintrag()).is_null()
	kai.pressed.emit()
	_tippen(EoInvestierenBlattKnoten.T_ABBRECHEN)
	assert_array(_zeilen()).is_empty()


func test_gekauft_linie_kerbe_am_neuen_linien_eintrag() -> void:
	_takt()
	_k().stufen_knopf(1).pressed.emit()
	_tippen(EoInvestierenBlattKnoten.T_WEITER)
	_tippen(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_str(_zeilen()[0]).is_equal("Gekauft: linie_kaufen.")
	assert_bool(_k().linien_eintrag().hat_kerbe()).is_true()
	assert_str(_k().linien_eintrag().titel_text()).is_equal("Linie Hamburg – Rotterdam")
	assert_bool(_k().knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN) is EoZweiZeilenEintrag).is_false()


func test_gekauft_region_nur_kopfzeile_ohne_kerbe_und_ohne_nachweis_zeile() -> void:
	_warnung = WARNUNG
	_blatt_oeffnen()
	_tippen(EoInvestierenBlattKnoten.T_NAECHSTE_REGION)
	assert_array(_zeilen()).is_equal(["Kauf?", "Preis 30000", "Nicht rückbaubar."])
	_tippen(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_str(_zeilen()[0]).is_equal("Gekauft: region_erschliessen.")
	assert_object(_k().linien_eintrag()).is_null()
	assert_bool(_k().knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN) is EoZweiZeilenEintrag).is_false()


func test_nachweis_warnung_steht_ueber_der_nachweis_zeile_und_sperrt_nicht() -> void:
	_warnung = WARNUNG
	_kai_streifen()
	assert_array(_zeilen()).is_equal(["Kauf?", "Preis 30000", "! " + WARNUNG, "Nachweis: ja", "Nicht rückbaubar."])
	_tippen(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_int(_kern.gesendet.size()).is_equal(1)


func test_nachweis_ohne_verdraengung_nur_die_nachweis_zeile() -> void:
	_kai_streifen()
	assert_array(_zeilen()).is_equal(["Kauf?", "Preis 30000", "Nachweis: ja", "Nicht rückbaubar."])


func _ablehnen(grund: StringName) -> void:
	_kern.antwort_senden = PruefErgebnis.new()
	_kern.antwort_senden.grund = grund


func test_preis_geaendert_zeigt_den_neuen_preis_und_kaufen_sendet_ihn() -> void:
	_kai_streifen()
	_preis = 35000
	_ablehnen(Investitionen.GRUND_PREIS_ABWEICHEND)
	_tippen(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_array(_zeilen()).is_equal(["Der Preis hat sich geändert.", "Kauf?", "Preis 35000", "Nachweis: ja",
			"Nicht rückbaubar."])
	assert_bool(_k().knopf(EoInvestierenBlattKnoten.T_KAUFEN).disabled).is_false()
	_kern.antwort_senden = null
	_tippen(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_int(_kern.gesendet.size()).is_equal(2)
	assert_int(_kern.gesendet[1].nutzdaten[Investitionen.NUTZ_KAUFPREIS]).is_equal(35000)
	assert_str(_zeilen()[0]).is_equal("Gekauft: kai_kaufen.")


func test_preis_geaendert_bei_linie_laesst_abbrechen_zum_takt_fuehren() -> void:
	_takt()
	_k().stufen_knopf(1).pressed.emit()
	_tippen(EoInvestierenBlattKnoten.T_WEITER)
	_preis = 35000
	_ablehnen(Investitionen.GRUND_PREIS_ABWEICHEND)
	_tippen(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_str(_k().knopf(EoInvestierenBlattKnoten.T_ABBRECHEN).text).is_equal("Abbrechen")
	_tippen(EoInvestierenBlattKnoten.T_ABBRECHEN)
	assert_bool(_o.investieren_blatt().takt_aktiv()).is_true()


func test_andere_ablehnung_sperrt_kaufen_weiter() -> void:
	_kai_streifen()
	_ablehnen(&"kasse_reicht_nicht")
	_tippen(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_bool(_k().knopf(EoInvestierenBlattKnoten.T_KAUFEN).disabled).is_true()


# Engpass AC-42: Die Sätze der Tabelle Ablehnungstexte stehen am Kaikauf, mit der Zahl aus dem Kommando und `kais_max`.
func test_kai_ablehnung_nennt_den_satz_von_engpass_mit_zahl() -> void:
	for fall: Array in [[2, &"kais_unveraendert", "Der Hafen hat schon 2 Kais."],
			[1, &"kais_unveraendert", "Der Hafen hat schon 1 Kai."],
			[KAIS_MAX + 1, &"kais_ungueltig", "Ein Hafen hat 1 bis 4 Kais."],
			[2, &"hafen_unbekannt", "Diesen Hafen gibt es nicht."]]:
		before_test()
		_o.kontor_werte_setzen(null, GrundsaetzeBlatt.Werte.aus_text(_lesen(HostOberflaeche.PFAD_GRUNDSAETZE)), null, null,
				null, 0.0)
		_o.kontor_quellen_setzen(Callable(), BESITZER, Callable(), Callable(), {"kais_max": KAIS_MAX})
		_zahl = fall[0]
		_kai_streifen()
		_ablehnen(fall[1])
		_tippen(EoInvestierenBlattKnoten.T_KAUFEN)
		assert_str(_zeilen()[0]).is_equal(fall[2])
		assert_bool(_k().knopf(EoInvestierenBlattKnoten.T_KAUFEN).disabled).is_true()


func _vorschau_text(knoten: String) -> String:
	return (_k().vorschau().find_child(knoten, true, false) as Label).text


func _gelesen() -> String:
	return (_k().vorschau().find_child("Linie", true, false) as Label).accessibility_name


func test_vorschau_zeigt_folge_und_takt_der_wahl_mit_ringen() -> void:
	_takt()
	assert_str(_gelesen()).is_equal("Hamburg → Rotterdam · Takt wählen")
	assert_str(_vorschau_text("Bedarf")).is_empty()
	_k().stufen_knopf(1).pressed.emit()
	assert_str(_gelesen()).is_equal("Hamburg → Rotterdam · 12 h")
	assert_str(_vorschau_text("Bedarf")).is_equal("2 Schiffe nötig")
	for i: int in 4:
		assert_int(_k().stufen_knopf(i).ringe()).is_equal(i + 1)


func test_vorschau_liegt_auf_ref_ueber_den_chips_ohne_treffer() -> void:
	_takt()
	for _i: int in 4:
		_o._process(0.0)
		await get_tree().process_frame
	assert_bool(_k().vorschau().is_visible_in_tree()).is_true()
	assert_int(_k().vorschau().mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	assert_float(_k().vorschau().get_global_rect().end.y).is_less_equal(_k().stufen_knopf(0).get_global_rect().position.y)


func test_vorschau_entfaellt_auf_320_statt_das_blatt_zu_vergroessern() -> void:
	_bild.size = BILD_320
	_takt(NAMEN.keys())
	for _i: int in 6:
		_o._process(0.0)
		await get_tree().process_frame
	assert_float(_k().get_combined_minimum_size().y).is_less_equal(_k().platz)
	assert_float(_k().stufen_knopf(0).get_global_rect().end.y).is_less(float(BILD_320.y))
