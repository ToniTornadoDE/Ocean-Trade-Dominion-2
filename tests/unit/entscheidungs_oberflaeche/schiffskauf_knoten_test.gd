## Schiffskauf im Investieren-Blatt und Sheet „Nach dem Schiffskauf“ (UX `design/ux/investieren.md` IV-2, IV-5, IV-10,
## IZ2 A, IZ3 A; GDD Entscheidungs-Oberfläche AC-34). Karte, Kern und Prognose sind Doubles; kein Datei-I/O.
extends GdUnitTestSuite

const Fx: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const StreifenTest: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/bestaetigungsstreifen_test.gd")

const DAKAR: int = 4
const KUESTE: int = 1
const HOCHSEE: int = 2
const NORD: int = 11
const WEST: int = 12
const ZEILE_H: float = 60.0
const ZU_TEUER: String = "Die Kasse reicht dafür nicht."
const TEXTE: Dictionary = {
	&"eo_inv_schiff_preis": "Schiffe · {preis}", &"eo_inv_fehlen": " · fehlen {n}",
	&"eo_inv_verweis_kai": "Kai in {hafen}", &"eo_inv_verweis_linie": "Direkte Linie planen",
	&"eo_inv_verweis_preis": "Verweis · {preis}",
	&"eo_nsk_titel": "Neuer {klasse}", &"eo_nsk_ort": "Frei in {hafen}", &"eo_nsk_linie": "{n} Schiffe",
	&"eo_nsk_linie_eins": "1 Schiff", &"eo_nsk_bedarf": " · Bedarf {n}",
	&"eo_nsk_feld": "{linie} · {aktuell}{pfeil}{ziel} Schiffe", &"eo_nsk_feld_eins": "{linie} · {aktuell}{pfeil}1 Schiff",
}

var _kern: EoFakeKern
var _karte: EoFakeKarteHafenwahl
var _prognose: EoFakePrognose
var _stapel: SheetStapel
var _wege: Dictionary = {}
var _filter: Array[int] = []
var _linien: Array[Dictionary] = []
var _fehlt: String = "120"
var _blatt: InvestierenBlatt


func before_test() -> void:
	_kern = EoFakeKern.new()
	_karte = auto_free(EoFakeKarteHafenwahl.new())
	_prognose = EoFakePrognose.new()
	_stapel = SheetStapel.new(Fx.masse(), Fx.REF, Fx.kf_oben(Fx.REF))
	_wege = {}
	_filter = []
	_fehlt = "120"
	_linien = [{"linie": NORD, "name": "Nord", "schiffe": 4, "bedarf": 6},
			{"linie": WEST, "name": "West", "schiffe": 0, "bedarf": -1}]
	var hw: Hafenwahl = Hafenwahl.new(_karte.ruf(), func(s: StringName) -> String: return String(s),
		func(_b: int) -> int: return Hafenwahl.KEIN_HAFEN)
	_blatt = InvestierenBlatt.new(_wurzel(), _quellen(), hw, PrognoseSteuerung.new(_prognose, 1))
	_stapel.oeffnen(Sheet.new(&"kontor"))
	_blatt.oeffnen()


func _wurzel() -> InvestierenBlatt.Wurzel:
	var w: InvestierenBlatt.Wurzel = InvestierenBlatt.Wurzel.new()
	w.ebene_aufsetzen = func(s: Sheet) -> void: _stapel.aufsetzen(s)
	w.ersetzen = func(s: Sheet) -> void: _stapel.ersetzen(s)
	w.zurueck = func() -> void: _stapel.zurueck()
	w.kommando_weg = _weg_zu
	w.eingabe_frei = func() -> bool: return true
	w.streifen_oeffnen = func(st: Bestaetigungsstreifen) -> void: st.oeffnen(_stapel.oben(), _weg_zu(_stapel.oben()))
	w.linienfilter = func(linie: int) -> void: _filter.append(linie)
	return w


func _weg_zu(s: Sheet) -> KommandoWeg:
	if not _wege.has(s):
		_wege[s] = KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(StreifenTest.WERTE_JSON), null,
			func(g: StringName) -> String: return String(g))
	return _wege[s]


func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.nutzdaten = nutzdaten
	return k


func _quellen() -> InvestierenBlatt.Quellen:
	var q: InvestierenBlatt.Quellen = InvestierenBlatt.Quellen.new()
	q.vorpruefen = func(_k: Kommando) -> StringName: return InvestierenBlatt.VORPRUEFUNG_OK
	q.kai_kommando = func(h: int) -> Kommando: return _kommando(Investitionen.ART_KAI_KAUFEN, {Investitionen.NUTZ_HAFEN: h})
	q.kai_preis = func() -> String: return "30"
	q.linie_preis = func() -> String: return "20"
	q.schiffe = func() -> Array[Dictionary]:
		return [{"klasse": KUESTE, "name": "Küste", "preis": "72", "fehlt": ""},
				{"klasse": HOCHSEE, "name": "Hochsee", "preis": "240", "fehlt": _fehlt}] as Array[Dictionary]
	q.schiff_kommando = func(h: int, klasse: int) -> Kommando:
		return _kommando(InvestitionenKauf.ART_SCHIFF_KAUFEN, InvestitionenKauf.schiff_nutzdaten(h, klasse))
	q.streifen_zu = func(k: Kommando) -> Bestaetigungsstreifen:
		var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
		st.art = k.art
		st.ausfuehren_text = "Kaufen"
		st.eintrag_text = "Hafen"
		st.sperre_satz = func() -> String:
			return ZU_TEUER if k.nutzdaten.get(InvestitionenKauf.NUTZ_KLASSE) == HOCHSEE and _fehlt != "" else ""
		return st
	q.linien = func(_h: int) -> Array[Dictionary]: return _linien
	q.schiffszahl_zu = func(kauf: Kommando) -> Dictionary:
		var linie: int = kauf.nutzdaten[SchiffeApi.NUTZ_LINIE]
		var aktuell: int = _linien[0 if linie == NORD else 1]["schiffe"]
		return {"aktuell": aktuell, "min": 0, "max": aktuell + 1, "kommando_zu": func(z: int) -> Kommando:
			return _kommando(SchiffeApi.ART_SCHIFFSZAHL_SETZEN, {SchiffeApi.NUTZ_LINIE: linie, SchiffeApi.NUTZ_SOLL: z})}
	q.hafen_name = func(h: int) -> String: return "H%d" % h
	q.eintraege = func() -> Dictionary:
		return {"waehlbar": PackedInt64Array([DAKAR]), "nicht_erschlossen": PackedInt64Array(),
			"hohl": PackedInt64Array([DAKAR]), "region": 0, "haefen_min": 2, "haefen_max": 4}
	return q


func _text(s: StringName) -> String:
	return TEXTE.get(s, String(s))


func _knoten() -> EoInvestierenBlattKnoten:
	return auto_free(EoInvestierenBlattKnoten.new(_blatt, func() -> int: return 0, _text, Fx.masse()))


func _bis_streifen(k: EoInvestierenBlattKnoten, klasse: int) -> void:
	k.schiff_eintrag(klasse).pressed.emit()
	_blatt.treffer(Hafenwahl.TREFFER_HAFEN, PackedInt64Array([DAKAR]))
	k.knopf(EoInvestierenBlattKnoten.T_WEITER).pressed.emit()


func _gekauft() -> EoNachSchiffskaufKnoten:
	var k: EoInvestierenBlattKnoten = _knoten()
	_bis_streifen(k, KUESTE)
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	return auto_free(EoNachSchiffskaufKnoten.new(_blatt, func() -> int: return 0, _text, 48.0, ZEILE_H))


func _eintrag(k: EoNachSchiffskaufKnoten, linie: int) -> EoZweiZeilenEintrag:
	return k.get_node("Rolle/Inhalt/Linie%d" % linie)


func _wahl_text(k: EoNachSchiffskaufKnoten) -> String:
	return (k.get_node("Feld/Wahl") as Label).text.replace(LinienPanel.PFEIL_PLATZ, " > ")


func test_schiffskauf_liste_zeigt_je_klasse_preis_und_fehlbetrag_vor_neue_linie() -> void:
	var k: EoInvestierenBlattKnoten = _knoten()
	assert_str(k.schiff_eintrag(KUESTE).titel_text()).is_equal("Küste")
	assert_str(k.schiff_eintrag(KUESTE).unterzeile_text()).is_equal("Schiffe · 72")
	assert_bool(k.schiff_eintrag(KUESTE).ist_gedimmt()).is_false()
	assert_str(k.schiff_eintrag(HOCHSEE).unterzeile_text()).is_equal("Schiffe · 240 · fehlen 120")
	assert_bool(k.schiff_eintrag(HOCHSEE).ist_gedimmt()).is_true()
	assert_bool(k.schiff_eintrag(HOCHSEE).disabled).is_false()
	assert_int(k.schiff_eintrag(HOCHSEE).get_index()).is_less(k.knopf(EoInvestierenBlattKnoten.T_NEUE_LINIE).get_index())


func test_schiffskauf_liste_folgt_der_kasse_ohne_neue_knoten() -> void:
	var k: EoInvestierenBlattKnoten = _knoten()
	var eintrag: EoZweiZeilenEintrag = k.schiff_eintrag(HOCHSEE)
	_fehlt = ""
	k.aktualisieren(null)
	assert_object(k.schiff_eintrag(HOCHSEE)).is_same(eintrag)
	assert_str(eintrag.unterzeile_text()).is_equal("Schiffe · 240")
	assert_bool(eintrag.ist_gedimmt()).is_false()


func test_schiffskauf_hafenwahl_ein_hafen_ohne_hohle_haefen_dann_streifen_der_klasse() -> void:
	var k: EoInvestierenBlattKnoten = _knoten()
	_bis_streifen(k, KUESTE)
	var kauf: Kommando = _blatt.streifen().kommando
	assert_str(String(kauf.art)).is_equal(String(InvestitionenKauf.ART_SCHIFF_KAUFEN))
	assert_dict(kauf.nutzdaten).is_equal(InvestitionenKauf.schiff_nutzdaten(DAKAR, KUESTE))
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_schiffskauf_kai_kaufen_nach_abgebrochenem_schiff_kauft_einen_kai() -> void:
	var k: EoInvestierenBlattKnoten = _knoten()
	k.schiff_eintrag(KUESTE).pressed.emit()
	k.knopf(EoInvestierenBlattKnoten.T_ABBRECHEN).pressed.emit()
	_blatt.kai_kaufen_tippen(PackedInt64Array([DAKAR]), PackedInt64Array())
	_blatt.treffer(Hafenwahl.TREFFER_HAFEN, PackedInt64Array([DAKAR]))
	assert_bool(_blatt.weiter()).is_true()
	assert_str(String(_blatt.streifen().kommando.art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))


# IV-2


func test_schiffskauf_nicht_gedeckt_oeffnet_streifen_mit_gesperrtem_kaufen_bis_die_kasse_reicht() -> void:
	var k: EoInvestierenBlattKnoten = _knoten()
	_bis_streifen(k, HOCHSEE)
	var kaufen: Button = k.knopf(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_bool(kaufen.disabled).is_true()
	assert_str(_blatt.streifen().grund()).is_equal(ZU_TEUER)
	assert_object(_blatt.streifen().ausfuehren(0)).is_null()
	assert_int(_kern.gesendet.size()).is_equal(0)
	_fehlt = ""
	k.aktualisieren(null)
	assert_bool(kaufen.disabled).is_false()


func test_schiffskauf_hafen_aendern_oeffnet_die_hafenwahl_derselben_klasse() -> void:
	var k: EoInvestierenBlattKnoten = _knoten()
	_bis_streifen(k, KUESTE)
	k.hafen_eintrag().pressed.emit()
	assert_object(_blatt.streifen()).is_null()
	assert_str(String(_blatt.hafenwahl().form())).is_equal(String(Hafenwahl.FORM_EIN_HAFEN))
	_blatt.treffer(Hafenwahl.TREFFER_HAFEN, PackedInt64Array([DAKAR]))
	assert_bool(_blatt.weiter()).is_true()
	assert_int(_blatt.streifen().kommando.nutzdaten[InvestitionenKauf.NUTZ_KLASSE]).is_equal(KUESTE)


# IV-10


func test_nach_schiffskauf_zeigt_linien_und_leeres_feld_bis_zur_wahl() -> void:
	var k: EoNachSchiffskaufKnoten = _gekauft()
	assert_str((k.get_node("Titel") as Label).text).is_equal("Neuer Küste")
	assert_str((k.get_node("Ort") as Label).text).is_equal("Frei in H%d" % DAKAR)
	assert_str(_eintrag(k, NORD).unterzeile_text()).is_equal("4 Schiffe · Bedarf 6")
	assert_str(_eintrag(k, WEST).unterzeile_text()).is_equal("0 Schiffe")
	assert_str(_wahl_text(k)).is_empty()
	assert_bool((k.get_node("Knopfzeile/Setzen") as Button).disabled).is_true()
	assert_array(_prognose.anforderungen).is_empty()


func test_nach_schiffskauf_linie_waehlen_wechseln_und_abwaehlen() -> void:
	var k: EoNachSchiffskaufKnoten = _gekauft()
	_eintrag(k, NORD).pressed.emit()
	assert_str(_wahl_text(k)).is_equal("Nord · 4 > 5 Schiffe")
	_eintrag(k, WEST).pressed.emit()
	assert_str(_wahl_text(k)).is_equal("West · 0 > 1 Schiff")
	var kandidaten: Array = _prognose.anforderungen[-1][1]
	assert_int(kandidaten.size()).is_equal(1)
	assert_dict((kandidaten[0] as Kommando).nutzdaten).is_equal({SchiffeApi.NUTZ_LINIE: WEST, SchiffeApi.NUTZ_SOLL: 1})
	assert_bool(_eintrag(k, WEST).button_pressed).is_true()
	assert_bool(_eintrag(k, NORD).button_pressed).is_false()
	_eintrag(k, WEST).pressed.emit()
	assert_str(_wahl_text(k)).is_empty()
	assert_bool((k.get_node("Knopfzeile/Setzen") as Button).disabled).is_true()
	assert_array(_filter).is_equal([NORD, WEST, -1])


func test_nach_schiffskauf_setzen_sendet_einmal_und_endet_mit_fertig() -> void:
	var k: EoNachSchiffskaufKnoten = _gekauft()
	_eintrag(k, NORD).pressed.emit()
	(k.get_node("Knopfzeile/Setzen") as Button).pressed.emit()
	assert_int(_kern.gesendet.size()).is_equal(2)
	assert_int(_kern.gesendet[1].nutzdaten[SchiffeApi.NUTZ_LINIE]).is_equal(NORD)
	assert_int(_kern.gesendet[1].nutzdaten[SchiffeApi.NUTZ_SOLL]).is_equal(5)
	assert_str(_wahl_text(k)).is_equal("bm_gesetzt")
	assert_str((k.get_node("Ort") as Label).text).is_equal("Nord")
	assert_str((k.get_node("Knopfzeile/Spaeter") as Button).text).is_equal("eo_nsk_fertig")
	assert_bool((k.get_node("Knopfzeile/Setzen") as Button).disabled).is_true()
	assert_bool(_blatt.linie_tippen(WEST, 0)).is_false()
	(k.get_node("Knopfzeile/Spaeter") as Button).pressed.emit()
	assert_int(_stapel.tiefe()).is_equal(1)
	assert_int(_filter[-1]).is_equal(-1)


func test_nach_schiffskauf_ablehnung_steht_am_feld_und_sperrt_bis_zur_naechsten_wahl() -> void:
	var k: EoNachSchiffskaufKnoten = _gekauft()
	_eintrag(k, NORD).pressed.emit()
	_kern.antwort_senden = PruefErgebnis.new()
	_kern.antwort_senden.grund = &"flotte_max"
	(k.get_node("Knopfzeile/Setzen") as Button).pressed.emit()
	assert_str((k.get_node("Feld/Prognose") as Label).text).is_equal("flotte_max")
	assert_bool((k.get_node("Knopfzeile/Setzen") as Button).disabled).is_true()
	_eintrag(k, WEST).pressed.emit()
	assert_bool((k.get_node("Knopfzeile/Setzen") as Button).disabled).is_false()


func test_nach_schiffskauf_verlassener_stapel_beendet_wahl_und_filter() -> void:
	var k: EoNachSchiffskaufKnoten = _gekauft()
	_eintrag(k, NORD).pressed.emit()
	var ebenen: Array[Sheet] = []
	_blatt.stapel_geaendert(ebenen)
	assert_object(_blatt.nach_schiffskauf()).is_null()
	assert_int(_filter[-1]).is_equal(-1)
	assert_int(_prognose.verworfen.size()).is_greater(0)


# IZ3 A


func test_nach_schiffskauf_ohne_linie_fuehrt_zu_linie_anlegen() -> void:
	_linien = []
	var k: EoNachSchiffskaufKnoten = _gekauft()
	assert_str((k.get_node("Leer") as Label).text).is_equal("eo_nsk_keine_linie")
	assert_object(k.get_node_or_null("Knopfzeile")).is_null()
	(k.get_node("NeueLinie") as Button).pressed.emit()
	assert_object(_stapel.oben()).is_same(_blatt.sheet())
	assert_int(_stapel.tiefe()).is_equal(2)
	assert_str(String(_blatt.hafenwahl().form())).is_equal(String(Hafenwahl.FORM_WAEHLEN))


# --- Verweise der Brennpunkte (GDD Regel 8, Formel `bedien_h`; UX „Mit Verweisen“) -----------------------------------

func _aus_brennpunkt(arten: Array[StringName], hafen: int = DAKAR) -> EoInvestierenBlattKnoten:
	_stapel.schliessen()
	_stapel.oeffnen(Sheet.new(Oberflaeche.BRENNPUNKT))
	_blatt.verweise_oeffnen(arten, hafen)
	return _knoten()


func test_verweis_kai_bauen_oeffnet_den_streifen_des_hafens() -> void:
	_aus_brennpunkt([BrennpunktKatalog.VERWEIS_KAI_BAUEN])
	assert_int(_stapel.tiefe()).is_equal(2)
	assert_str(String(_blatt.streifen().kommando.art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))
	assert_int(_blatt.streifen().kommando.nutzdaten[Investitionen.NUTZ_HAFEN]).is_equal(DAKAR)


func test_mehrere_verweise_stehen_mit_preis_ueber_der_liste() -> void:
	var k: EoInvestierenBlattKnoten = _aus_brennpunkt(
			[BrennpunktKatalog.VERWEIS_DIREKTE_LINIE, BrennpunktKatalog.VERWEIS_GROESSERE_KLASSE])
	var linie: EoZweiZeilenEintrag = k.verweis_eintrag(BrennpunktKatalog.VERWEIS_DIREKTE_LINIE)
	var klasse: EoZweiZeilenEintrag = k.verweis_eintrag(BrennpunktKatalog.VERWEIS_GROESSERE_KLASSE)
	assert_object(_blatt.streifen()).is_null()
	assert_str(linie.titel_text() + "|" + linie.unterzeile_text()).is_equal("Direkte Linie planen|Verweis · 20")
	assert_str(klasse.titel_text() + "|" + klasse.unterzeile_text()).is_equal("Hochsee|Verweis · 240 · fehlen 120")
	assert_int(linie.get_index()).is_equal(0)
	assert_int(klasse.get_index()).is_less(k.schiff_eintrag(KUESTE).get_index())


func test_verweis_groessere_klasse_oeffnet_den_streifen_der_groessten_klasse_im_hafen() -> void:
	var k: EoInvestierenBlattKnoten = _aus_brennpunkt(
			[BrennpunktKatalog.VERWEIS_DIREKTE_LINIE, BrennpunktKatalog.VERWEIS_GROESSERE_KLASSE])
	k.verweis_eintrag(BrennpunktKatalog.VERWEIS_GROESSERE_KLASSE).pressed.emit()
	assert_dict(_blatt.streifen().kommando.nutzdaten).is_equal(InvestitionenKauf.schiff_nutzdaten(DAKAR, HOCHSEE))


func test_verweis_direkte_linie_beginnt_linie_anlegen_mit_dem_hafen() -> void:
	var k: EoInvestierenBlattKnoten = _aus_brennpunkt(
			[BrennpunktKatalog.VERWEIS_DIREKTE_LINIE, BrennpunktKatalog.VERWEIS_GROESSERE_KLASSE])
	k.verweis_eintrag(BrennpunktKatalog.VERWEIS_DIREKTE_LINIE).pressed.emit()
	assert_array(Array(_blatt.hafenwahl().folge())).is_equal([DAKAR])
	assert_str(String(_blatt.hafenwahl().form())).is_equal(String(Hafenwahl.FORM_WAEHLEN))


func test_verweis_schiff_kaufen_mit_hafen_laesst_die_hafenwahl_aus_bis_aendern() -> void:
	var k: EoInvestierenBlattKnoten = _aus_brennpunkt([BrennpunktKatalog.VERWEIS_SCHIFF_KAUFEN])
	assert_object(_blatt.streifen()).is_null()
	k.schiff_eintrag(KUESTE).pressed.emit()
	assert_dict(_blatt.streifen().kommando.nutzdaten).is_equal(InvestitionenKauf.schiff_nutzdaten(DAKAR, KUESTE))
	_blatt.hafen_aendern()
	assert_bool(_blatt.nimmt_treffer()).is_true()


func test_verweis_schiff_kaufen_ohne_hafen_fragt_nach_dem_hafen() -> void:
	var k: EoInvestierenBlattKnoten = _aus_brennpunkt([BrennpunktKatalog.VERWEIS_SCHIFF_KAUFEN], 0)
	k.schiff_eintrag(KUESTE).pressed.emit()
	assert_object(_blatt.streifen()).is_null()
	assert_bool(_blatt.nimmt_treffer()).is_true()


func test_blatt_aus_dem_kontor_vergisst_verweise_und_hafen() -> void:
	_aus_brennpunkt([BrennpunktKatalog.VERWEIS_KAI_BAUEN, BrennpunktKatalog.VERWEIS_SCHIFF_KAUFEN])
	assert_int(_blatt.verweise().size()).is_equal(1)
	_stapel.schliessen()
	_stapel.oeffnen(Sheet.new(&"kontor"))
	_blatt.oeffnen()
	var k: EoInvestierenBlattKnoten = _knoten()
	assert_array(_blatt.verweise()).is_empty()
	k.schiff_eintrag(KUESTE).pressed.emit()
	assert_bool(_blatt.nimmt_treffer()).is_true()
