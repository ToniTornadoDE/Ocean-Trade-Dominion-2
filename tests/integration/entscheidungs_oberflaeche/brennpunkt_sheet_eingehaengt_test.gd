## EO Story 023 Teil C (Einhängen des Brennpunkt-Sheets): Treffer `brennpunkt` und der Tipp in der Brennpunktliste
## öffnen das Brennpunkt-Sheet mit Logik ([BrennpunktSheet]) und Zeichenknoten; Kandidaten kommen aus der injizierten
## Quelle, „Hafen ansehen“ setzt das Hafen-Panel als Ebene 2, Bestätigen sendet über den Kommandoweg.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const T0_MS: int = 10000
const SPIELER: int = 0
const HAFEN_ID: int = 3
const LINIE_ID: int = 7
const LINIE_OHNE_HAFEN: int = 9
const JE_BP: int = 3

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _prognose: EoFakePrognose
var _o: Oberflaeche
var _liste: BrennpunktListe
var _angefragt: Array[Brennpunkt] = []


func before_test() -> void:
	_angefragt.clear()
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_prognose = EoFakePrognose.new()
	_liste = BrennpunktListe.new()
	_liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, HAFEN_ID, LINIE_ID, 1200, []))
	_liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, LINIE_OHNE_HAFEN, 1100, []))
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, _kern, _prognose, _karte, EoFakeLs.schluessel_als_text, EoFakeLs.brennpunkte_lesen)
	_o.zeit_quelle_setzen(func() -> int: return T0_MS)
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.karte_zweig_quellen_setzen(func(_s: Snapshot) -> BrennpunktListe: return _liste, Callable(), Callable(),
			func(_s: Snapshot, _k: int) -> HafenPanel.Daten: return HafenPanel.Daten.new(), Callable())
	_o.brennpunkt_quellen_setzen(_kandidaten, JE_BP)


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _kandidaten(bp: Brennpunkt) -> Array[Kommando]:
	_angefragt.append(bp)
	var k: Kommando = Kommando.new()
	k.besitzer = SPIELER
	k.art = &"schiffszahl_setzen"
	k.nutzdaten = {"linie": bp.linie, "ziel": 2}
	return [k]


func _knoten() -> EoBrennpunktSheetKnoten:
	return _o.inhalt_knoten() as EoBrennpunktSheetKnoten


func test_brennpunkt_sheet_treffer_hafen_oeffnet_sheet_mit_frachtberg_des_hafens() -> void:
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_object(_knoten()).is_not_null()
	assert_object(_o.brennpunkt_sheet()).is_not_null()
	assert_int(_o.brennpunkt_sheet().brennpunkt().art).is_equal(Brennpunkt.Art.FRACHTBERG)
	assert_int(_angefragt.size()).is_equal(1)
	assert_int(_prognose.anforderungen.size()).is_equal(1)


func test_brennpunkt_sheet_treffer_linie_ohne_hafen_bildet_auf_linie_ab() -> void:
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, LINIE_OHNE_HAFEN)
	assert_int(_o.brennpunkt_sheet().brennpunkt().art).is_equal(Brennpunkt.Art.TAKT)
	assert_object(_knoten().find_child("HafenAnsehen", false, false)).is_null()


func test_brennpunkt_sheet_unbekannte_kennung_bleibt_ohne_inhalt() -> void:
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, 99)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_object(_o.brennpunkt_sheet()).is_null()


func test_brennpunkt_sheet_tipp_in_brennpunktliste_oeffnet_getippten_eintrag() -> void:
	_o.leiste().brennpunkte_getippt.emit()
	var eintrag: Button = _o.inhalt_knoten().find_child("Eintrag1", false, false) as Button
	eintrag.pressed.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_int(_o.brennpunkt_sheet().brennpunkt().linie).is_equal(LINIE_OHNE_HAFEN)


func test_brennpunkt_sheet_zeichnet_feld_hafen_ansehen_und_knopf() -> void:
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	var k: EoBrennpunktSheetKnoten = _knoten()
	assert_str((k.find_child("HafenAnsehen", false, false) as EoZweiZeilenEintrag).titel_text()).is_equal(
			EoFakeLs.schluessel_als_text(EoBrennpunktSheetKnoten.S_HAFEN_ANSEHEN))
	assert_object(k.find_child("Feld0", false, false)).is_not_null()
	var knopf: Button = k.find_child("Bestaetigen", false, false) as Button
	assert_bool(knopf.disabled).is_true()


func test_brennpunkt_sheet_hafen_ansehen_setzt_hafen_panel_als_ebene_2() -> void:
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	var sheet: BrennpunktSheet = _o.brennpunkt_sheet()
	(_knoten().find_child("HafenAnsehen", false, false) as Button).pressed.emit()
	assert_int(_o.stapel().ebenen().size()).is_equal(2)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.HAFEN)
	assert_object(_o.inhalt_knoten()).is_instanceof(HafenPanel)
	assert_bool(sheet.offen()).is_false()


func test_brennpunkt_sheet_waehlen_und_bestaetigen_sendet_kommando() -> void:
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	var k: EoBrennpunktSheetKnoten = _knoten()
	(k.find_child("Feld0", false, false) as Button).pressed.emit()
	var knopf: Button = k.find_child("Bestaetigen", false, false) as Button
	assert_bool(knopf.disabled).is_false()
	knopf.pressed.emit()
	assert_int(_kern.gesendet.size()).is_equal(1)


func test_brennpunkt_sheet_verschwundener_brennpunkt_zeigt_sonderlage() -> void:
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	_liste.eintraege.clear()
	_knoten().aktualisieren(_ls.snapshot())
	assert_bool(_o.brennpunkt_sheet().geloest()).is_true()
	assert_str((_knoten().find_child("Hinweis", true, false) as Label).text).is_equal(EoFakeLs.schluessel_als_text(BrennpunktSheet.S_GELOEST))


func test_brennpunkt_sheet_schliessen_verwirft_den_lauf() -> void:
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	var sheet: BrennpunktSheet = _o.brennpunkt_sheet()
	_o.schliessen()
	assert_bool(sheet.offen()).is_false()
	assert_object(_o.brennpunkt_sheet()).is_null()
	assert_int(_prognose.verworfen.size()).is_greater(0)


# Meldung [kennung, ort] der Karte (Hafen-Kennung gleich einer Linien-Kennung) ------------------------------------------

func _takt_auf_linie_gleich_hafen_id() -> void:
	_liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, HAFEN_ID, 1000, []))


func test_brennpunkt_sheet_treffer_mit_ort_linie_nimmt_linie_trotz_gleicher_hafen_kennung() -> void:
	_takt_auf_linie_gleich_hafen_id()
	_karte.melden_mehrere(Oberflaeche.TREFFER_BRENNPUNKT, PackedInt64Array([HAFEN_ID, Oberflaeche.BRENNPUNKT_ORT_LINIE]))
	assert_int(_o.brennpunkt_sheet().brennpunkt().art).is_equal(Brennpunkt.Art.TAKT)
	assert_int(_o.brennpunkt_sheet().brennpunkt().linie).is_equal(HAFEN_ID)


func test_brennpunkt_sheet_treffer_mit_ort_hafen_nimmt_hafen() -> void:
	_takt_auf_linie_gleich_hafen_id()
	_karte.melden_mehrere(Oberflaeche.TREFFER_BRENNPUNKT, PackedInt64Array([HAFEN_ID, Oberflaeche.BRENNPUNKT_ORT_HAFEN]))
	assert_int(_o.brennpunkt_sheet().brennpunkt().art).is_equal(Brennpunkt.Art.FRACHTBERG)


func test_brennpunkt_sheet_treffer_ohne_ort_erst_hafen_dann_linie() -> void:
	_takt_auf_linie_gleich_hafen_id()
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	assert_int(_o.brennpunkt_sheet().brennpunkt().art).is_equal(Brennpunkt.Art.FRACHTBERG)


func test_brennpunkt_sheet_treffer_mit_ort_hafen_findet_keine_linie() -> void:
	_karte.melden_mehrere(Oberflaeche.TREFFER_BRENNPUNKT,
			PackedInt64Array([LINIE_OHNE_HAFEN, Oberflaeche.BRENNPUNKT_ORT_HAFEN]))
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_object(_o.brennpunkt_sheet()).is_null()


# --- Verweis-Knopf (GDD Regel 8, Formel `bedien_h`; UX `brennpunkt.md`, Zustände 9 und 10) ---------------------------

# Verweise mit einem Investieren-Blatt, dessen Kauf-Kommandos nur Art und Hafen tragen.
func _verweise_anschliessen(arten: Array[StringName]) -> void:
	var q := InvestierenBlatt.Quellen.new()
	q.vorpruefen = func(_k: Kommando) -> StringName: return InvestierenBlatt.VORPRUEFUNG_OK
	q.kai_kommando = func(hafen: int) -> Kommando:
		var k := Kommando.new()
		k.art = Investitionen.ART_KAI_KAUFEN
		k.nutzdaten = {Investitionen.NUTZ_HAFEN: hafen}
		return k
	q.streifen_zu = func(_k: Kommando) -> Bestaetigungsstreifen: return Bestaetigungsstreifen.new()
	_o.investieren_quellen_setzen(q, EoFakeLs.schluessel_als_text, func(_b: int) -> int: return Hafenwahl.KEIN_HAFEN)
	_o.brennpunkt_verweise_setzen(func(_bp: Brennpunkt) -> Array[StringName]: return arten, null)


func _verweis() -> Button:
	return _knoten().find_child("Verweis", true, false) as Button


func test_verweis_knopf_steht_links_neben_dem_primaerknopf_und_oeffnet_investieren_als_ebene_2() -> void:
	_verweise_anschliessen([BrennpunktKatalog.VERWEIS_KAI_BAUEN])
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	assert_str(_verweis().text).is_equal("eo_vw_kai_bauen")
	assert_int(_verweis().get_index()).is_equal(0)
	assert_str(String(_verweis().get_parent().get_child(1).name)).is_equal("Bestaetigen")
	_verweis().pressed.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.INVESTIEREN)
	assert_int(_o.investieren_blatt().streifen().kommando.nutzdaten[Investitionen.NUTZ_HAFEN]).is_equal(HAFEN_ID)
	_o.zurueck()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)


func test_verweis_knopf_heisst_bei_mehreren_verweisen_investieren_und_fehlt_ohne() -> void:
	_verweise_anschliessen([BrennpunktKatalog.VERWEIS_DIREKTE_LINIE, BrennpunktKatalog.VERWEIS_GROESSERE_KLASSE])
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	assert_str(_verweis().text).is_equal("eo_vw_investieren")
	_o.schliessen()
	_verweise_anschliessen([])
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	assert_object(_verweis()).is_null()


func test_verweis_knopf_bleibt_ohne_massnahme_frei_und_ist_bei_geloestem_brennpunkt_gesperrt() -> void:
	_verweise_anschliessen([BrennpunktKatalog.VERWEIS_SCHIFF_KAUFEN])
	_o.brennpunkt_quellen_setzen(func(_bp: Brennpunkt) -> Array[Kommando]: return [], JE_BP)
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	var hinweis: Label = _knoten().find_child("Hinweis", true, false)
	assert_bool(hinweis.visible).is_true()
	assert_str(hinweis.text).is_equal("bm_keine_massnahme")
	assert_bool(_verweis().disabled).is_false()
	_liste.eintraege.clear()
	_knoten().aktualisieren(_ls.snapshot())
	assert_str(hinweis.text).is_equal("bm_geloest")
	assert_bool(_verweis().disabled).is_true()


# „Ohne eigenen Nachweis“ (Brennpunkte Regel 4; UX `brennpunkt.md` K5): direkt über Liste und Feldern, nur an der Grenze.
func test_hinweis_ohne_eigenen_nachweis_steht_nur_an_der_grenze_und_sperrt_nichts() -> void:
	var massnahmen: Array[int] = [0]
	_o.ohne_nachweis_quelle_setzen(func() -> int: return massnahmen[0])
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	var zeile: EoHinweisZeile = _knoten().nachweis_hinweis()
	assert_str(zeile.text()).is_empty()
	_o.schliessen()
	massnahmen[0] = 3
	_o.ohne_nachweis_quelle_setzen(func() -> int: return massnahmen[0])
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	zeile = _knoten().nachweis_hinweis()
	assert_str(zeile.text()).is_equal("bm_ohne_nachweis")
	assert_int(zeile.get_index()).is_equal(zeile.get_parent().get_child_count() - 1)
	assert_bool(_knoten().find_child("Rolle", false, false).is_ancestor_of(zeile)).is_true()
	assert_bool((_knoten().get_node("Feld0") as Button).disabled).is_false()
