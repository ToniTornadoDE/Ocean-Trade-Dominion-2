## Tests des Zeichenknotens [EoInvestierenBlattKnoten] (EO Story 023 Teil F; UX `design/ux/investieren.md`
## Wireframe „Investieren-Blatt“, Tabelle der Bauteile: Einträge 48 dp, Knopfzeile `knopf_h`). Zustände Liste,
## Hafenwahl und Streifen, gesperrte Knöpfe. Karte, Kern und Prognose sind Doubles; kein Datei-I/O.
extends GdUnitTestSuite

const Fx: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const StreifenTest: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/bestaetigungsstreifen_test.gd")

const SPIELER: int = 0
const HAMBURG: int = 1
const ROTTERDAM: int = 2
const DAKAR: int = 4
const REGION: int = 7
const KAUFEN: String = "Kaufen"
const TEXTE: Dictionary = {
	&"eo_inv_haefen_auffordern": "Tippe {min} bis {max} Häfen auf der Karte.", &"eo_inv_takt_stufe": "{h} h",
	&"eo_inv_takt_schiffe": "{n} Schiffe", &"eo_inv_takt_schiffe_eins": "1 Schiff",
	&"eo_inv_takt_frei": "Frei: {n} Schiffe", &"eo_inv_takt_frei_eins": "Frei: 1 Schiff",
	&"eo_inv_takt_fehlt": " · fehlt {n}", &"eo_inv_preis_fest": "Preis {preis}, unabhängig von der Länge",
}

var _kern: EoFakeKern
var _karte: EoFakeKarteHafenwahl
var _stapel: SheetStapel
var _wege: Dictionary = {}
var _masse: OberflaecheMasse
var _region: int = REGION
var _blatt: InvestierenBlatt


func before_test() -> void:
	_kern = EoFakeKern.new()
	_karte = auto_free(EoFakeKarteHafenwahl.new())
	_masse = Fx.masse()
	_stapel = SheetStapel.new(_masse, Fx.REF, Fx.kf_oben(Fx.REF))
	_wege = {}
	_region = REGION
	var hw: Hafenwahl = Hafenwahl.new(_karte.ruf(), func(s: StringName) -> String: return String(s),
		func(_b: int) -> int: return Hafenwahl.KEIN_HAFEN)
	_blatt = InvestierenBlatt.new(_wurzel(), _quellen(), hw, PrognoseSteuerung.new(EoFakePrognose.new(), 3))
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
	return w


func _weg_zu(s: Sheet) -> KommandoWeg:
	if not _wege.has(s):
		_wege[s] = KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(StreifenTest.WERTE_JSON), null,
			func(g: StringName) -> String: return String(g))
	return _wege[s]


func _quellen() -> InvestierenBlatt.Quellen:
	var q: InvestierenBlatt.Quellen = InvestierenBlatt.Quellen.new()
	q.vorpruefen = func(_k: Kommando) -> StringName: return InvestierenBlatt.VORPRUEFUNG_OK
	q.kai_kommando = func(h: int) -> Kommando:
		var k: Kommando = Kommando.new()
		k.besitzer = SPIELER
		k.art = Investitionen.ART_KAI_KAUFEN
		k.nutzdaten = {Investitionen.NUTZ_HAFEN: h}
		return k
	q.streifen_zu = func(_k: Kommando) -> Bestaetigungsstreifen:
		var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
		st.zeilen = PackedStringArray(["Kai in Dakar"])
		st.ausfuehren_text = KAUFEN
		return st
	q.grund_text = func(g: StringName) -> String: return String(g)
	q.linie_kommando = func(haefen: PackedInt64Array, stufe: int) -> Kommando:
		var k: Kommando = Kommando.new()
		k.besitzer = SPIELER
		k.art = Investitionen.ART_LINIE_KAUFEN
		k.nutzdaten = {Investitionen.NUTZ_HAEFEN: Array(haefen), Investitionen.NUTZ_STUFE: stufe}
		return k
	q.takt_stufen = func(_haefen: PackedInt64Array) -> Array[Dictionary]:
		return [{"h": 24, "bedarf": 1}, {"h": 12, "bedarf": 2}] as Array[Dictionary]
	q.freie_schiffe = func() -> int: return 1
	q.linie_preis = func() -> String: return "2000"
	q.hafen_name = func(h: int) -> String: return "H%d" % h
	q.eintraege = func() -> Dictionary:
		return {"waehlbar": PackedInt64Array([ROTTERDAM, DAKAR]), "nicht_erschlossen": PackedInt64Array(),
			"hohl": PackedInt64Array([HAMBURG]), "region": _region, "haefen_min": 2, "haefen_max": 4}
	return q


func _knoten(masse: OberflaecheMasse) -> EoInvestierenBlattKnoten:
	return auto_free(EoInvestierenBlattKnoten.new(_blatt, func() -> int: return 0,
		func(s: StringName) -> String: return TEXTE.get(s, String(s)), masse))


func test_investieren_knoten_liste_drei_eintraege_mit_eintrag_h() -> void:
	var k: EoInvestierenBlattKnoten = _knoten(_masse)
	for s: StringName in [EoInvestierenBlattKnoten.T_NEUE_LINIE, EoInvestierenBlattKnoten.T_KAI_KAUFEN,
			EoInvestierenBlattKnoten.T_NAECHSTE_REGION]:
		assert_object(k.knopf(s)).is_not_null()
		assert_float(k.knopf(s).custom_minimum_size.y).is_equal(_masse.eintrag_h)
		assert_bool(k.knopf(s).disabled).is_false()
	assert_object(k.knopf(EoInvestierenBlattKnoten.T_KAUFEN)).is_null()


func test_investieren_knoten_ohne_weitere_region_sperrt_naechste_region() -> void:
	_region = 0
	var k: EoInvestierenBlattKnoten = _knoten(_masse)
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_NAECHSTE_REGION).disabled).is_true()
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_NEUE_LINIE).disabled).is_false()


func test_investieren_knoten_hafenwahl_weiter_gesperrt_bis_hafen_gewaehlt() -> void:
	var k: EoInvestierenBlattKnoten = _knoten(_masse)
	k.knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN).pressed.emit()
	assert_object(k.knopf(EoInvestierenBlattKnoten.T_NEUE_LINIE)).is_null()
	var abbrechen: Button = k.knopf(EoInvestierenBlattKnoten.T_ABBRECHEN)
	var weiter: Button = k.knopf(EoInvestierenBlattKnoten.T_WEITER)
	assert_object(abbrechen).is_not_null()
	assert_float(abbrechen.custom_minimum_size.y).is_equal(_masse.knopf_h)
	assert_float(weiter.custom_minimum_size.y).is_equal(_masse.knopf_h)
	assert_bool(weiter.disabled).is_true()
	_blatt.treffer(Hafenwahl.TREFFER_HAFEN, PackedInt64Array([DAKAR]))
	k.zeichnen()
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_WEITER).disabled).is_false()


# E8 „Die gewählten Häfen stehen zusätzlich als Text im Kopf.“ Die Aufforderung der Form „ein Hafen“ hat noch keinen
# Wortlaut in GDD und UX-Spec.
func test_investieren_knoten_kai_kaufen_nennt_den_gewaehlten_hafen_im_kopf() -> void:
	var k: EoInvestierenBlattKnoten = _knoten(_masse)
	k.knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN).pressed.emit()
	assert_array(_zeilen(k)).is_empty()
	_hafen(DAKAR)
	k.zeichnen()
	assert_array(_zeilen(k)).is_equal(["H%d" % DAKAR])
	_hafen(ROTTERDAM)
	k.zeichnen()
	assert_array(_zeilen(k)).is_equal(["H%d" % ROTTERDAM])


func test_investieren_knoten_streifen_zeigt_abbrechen_und_kaufen_mit_knopf_h() -> void:
	var k: EoInvestierenBlattKnoten = _knoten(_masse)
	k.knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN).pressed.emit()
	_blatt.treffer(Hafenwahl.TREFFER_HAFEN, PackedInt64Array([DAKAR]))
	assert_bool(_blatt.weiter()).is_true()
	k.zeichnen()
	var kaufen: Button = k.knopf(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_object(kaufen).is_not_null()
	assert_str(kaufen.text).is_equal(KAUFEN)
	assert_float(kaufen.custom_minimum_size.y).is_equal(_masse.knopf_h)
	assert_float(k.knopf(EoInvestierenBlattKnoten.T_ABBRECHEN).custom_minimum_size.y).is_equal(_masse.knopf_h)
	assert_object(k.knopf(EoInvestierenBlattKnoten.T_WEITER)).is_null()
	assert_int(_kern.gesendet.size()).is_equal(0)


func _streifen_oeffnen() -> EoInvestierenBlattKnoten:
	var k: EoInvestierenBlattKnoten = _knoten(_masse)
	k.knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN).pressed.emit()
	_blatt.treffer(Hafenwahl.TREFFER_HAFEN, PackedInt64Array([DAKAR]))
	assert_bool(_blatt.weiter()).is_true()
	return k


# Review 2026-12-22: „Kaufen“ zeigt den Zustand des Streifens; nach einer Ablehnung steht der Grund als erste Zeile (IV2).
func test_investieren_knoten_kaufen_nach_ablehnung_gesperrt_mit_grund_als_erster_zeile() -> void:
	var k: EoInvestierenBlattKnoten = _streifen_oeffnen()
	_kern.antwort_senden = PruefErgebnis.new()
	_kern.antwort_senden.grund = &"kasse_reicht_nicht"
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).disabled).is_true()
	assert_str((k.get_child(0) as Label).text).is_equal("kasse_reicht_nicht")
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_ABBRECHEN).disabled).is_false()


func test_investieren_knoten_kaufen_ausserhalb_von_live_gesperrt_und_wieder_frei() -> void:
	var k: EoInvestierenBlattKnoten = _streifen_oeffnen()
	var kaufen: Button = k.knopf(EoInvestierenBlattKnoten.T_KAUFEN)
	_weg_zu(_blatt.sheet()).kern_zustand_setzen(KernZustand.NACHHOLEN)
	assert_bool(kaufen.disabled).is_true()
	assert_str(kaufen.text).is_equal(String(KommandoWeg.GRUND_NICHT_LIVE))
	_weg_zu(_blatt.sheet()).kern_zustand_setzen(KernZustand.LIVE)
	# Derselbe Knopf bleibt stehen, damit ein laufender Tipp ankommt.
	assert_object(k.knopf(EoInvestierenBlattKnoten.T_KAUFEN)).is_same(kaufen)
	assert_bool(kaufen.disabled).is_false()
	assert_str(kaufen.text).is_equal(KAUFEN)


# „Neue Linie“ (UX `investieren.md`, Linie anlegen, IV-8; Review 2026-12-22: ohne „Weiter“ und ohne `linie_kaufen`).


func _zeilen(k: EoInvestierenBlattKnoten) -> PackedStringArray:
	var aus: PackedStringArray = PackedStringArray()
	for kind: Node in k.get_children():
		if kind is Label and (kind as Label).visible:
			aus.append((kind as Label).text)
	return aus


func _hafen(h: int) -> void:
	_blatt.treffer(Hafenwahl.TREFFER_HAFEN, PackedInt64Array([h]))


func _bis_takt() -> EoInvestierenBlattKnoten:
	var k: EoInvestierenBlattKnoten = _knoten(_masse)
	k.knopf(EoInvestierenBlattKnoten.T_NEUE_LINIE).pressed.emit()
	_hafen(ROTTERDAM)
	_hafen(DAKAR)
	k.knopf(EoInvestierenBlattKnoten.T_WEITER_TAKT).pressed.emit()
	return k


func _bis_streifen() -> EoInvestierenBlattKnoten:
	var k: EoInvestierenBlattKnoten = _bis_takt()
	k.stufen_knopf(1).pressed.emit()
	k.knopf(EoInvestierenBlattKnoten.T_WEITER).pressed.emit()
	return k


func test_neue_linie_kopf_fordert_auf_und_zeigt_dann_die_folge() -> void:
	var k: EoInvestierenBlattKnoten = _knoten(_masse)
	k.knopf(EoInvestierenBlattKnoten.T_NEUE_LINIE).pressed.emit()
	assert_array(_zeilen(k)).contains(["Tippe 2 bis 4 Häfen auf der Karte."])
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_WEITER_TAKT).disabled).is_true()
	_hafen(ROTTERDAM)
	_hafen(DAKAR)
	assert_array(_zeilen(k)).contains(["1 H2 · 2 H4", String(Hafenwahl.S_NOCHMAL_TIPPEN)])
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_WEITER_TAKT).disabled).is_false()


func test_neue_linie_satz_nach_treffer_ohne_aenderung_der_folge() -> void:
	var k: EoInvestierenBlattKnoten = _knoten(_masse)
	_blatt.linie_anlegen(PackedInt64Array([ROTTERDAM]), PackedInt64Array([HAMBURG]), PackedInt64Array(), 2, 4)
	_hafen(HAMBURG)
	assert_array(_zeilen(k)).contains([String(Hafenwahl.S_NICHT_ERSCHLOSSEN)])


func test_neue_linie_takt_zeigt_stufen_mit_bedarf_und_sperrt_weiter_ohne_wahl() -> void:
	var k: EoInvestierenBlattKnoten = _bis_takt()
	assert_str(k.stufen_knopf(0).accessibility_name).is_equal("24 h 1 Schiff")
	assert_str(k.stufen_knopf(1).accessibility_name).is_equal("12 h 2 Schiffe")
	assert_int(k.stufen_knopf(0).ringe()).is_equal(1)
	assert_int(k.stufen_knopf(1).ringe()).is_equal(2)
	assert_array(_zeilen(k)).contains(["1 H2 · 2 H4", "Preis 2000, unabhängig von der Länge", "Frei: 1 Schiff"])
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_WEITER).disabled).is_true()
	k.stufen_knopf(1).pressed.emit()
	assert_bool(k.stufen_knopf(1).button_pressed).is_true()
	assert_array(_zeilen(k)).contains(["Frei: 1 Schiff · fehlt 1"])
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_WEITER).disabled).is_false()
	# Zweiter Tipp hebt die Wahl auf.
	k.stufen_knopf(1).pressed.emit()
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_WEITER).disabled).is_true()
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_neue_linie_takt_kartentreffer_aendert_die_folge_nicht_und_haefen_fuehrt_zurueck() -> void:
	var k: EoInvestierenBlattKnoten = _bis_takt()
	_hafen(ROTTERDAM)
	assert_array(Array(_blatt.hafenwahl().folge())).is_equal([ROTTERDAM, DAKAR])
	assert_bool(_blatt.nimmt_treffer()).is_true()
	k.knopf(EoInvestierenBlattKnoten.T_HAEFEN).pressed.emit()
	assert_array(_zeilen(k)).contains(["1 H2 · 2 H4"])
	_hafen(ROTTERDAM)
	assert_array(Array(_blatt.hafenwahl().folge())).is_equal([DAKAR])


func test_neue_linie_kaufen_sendet_haefen_und_stufe_und_beendet_die_hafenwahl() -> void:
	var k: EoInvestierenBlattKnoten = _bis_streifen()
	assert_int(_kern.gesendet.size()).is_equal(0)
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	assert_int(_kern.gesendet.size()).is_equal(1)
	assert_str(String(_kern.gesendet[0].art)).is_equal(String(Investitionen.ART_LINIE_KAUFEN))
	assert_dict(_kern.gesendet[0].nutzdaten).is_equal(
			{Investitionen.NUTZ_HAEFEN: [ROTTERDAM, DAKAR], Investitionen.NUTZ_STUFE: 1,
			KommandoDienst.NUTZ_EINGRIFF: 1})
	assert_bool(_blatt.nimmt_treffer()).is_false()
	assert_object(k.knopf(EoInvestierenBlattKnoten.T_NEUE_LINIE)).is_not_null()


func test_neue_linie_abbrechen_im_streifen_zeigt_den_takt_mit_wahl() -> void:
	var k: EoInvestierenBlattKnoten = _bis_streifen()
	k.knopf(EoInvestierenBlattKnoten.T_ABBRECHEN).pressed.emit()
	assert_bool(k.stufen_knopf(1).button_pressed).is_true()
	assert_str(String(_blatt.sheet().unterablauf)).is_equal(String(Sheet.UNTERABLAUF_HAFENWAHL))


func test_neue_linie_nach_ablehnung_fuehrt_der_linke_knopf_zu_den_haefen() -> void:
	var k: EoInvestierenBlattKnoten = _bis_streifen()
	_kern.antwort_senden = PruefErgebnis.new()
	_kern.antwort_senden.grund = &"linie_doppelt"
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	assert_str(_zeilen(k)[0]).is_equal("linie_doppelt")
	assert_bool(k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).disabled).is_true()
	var links: Button = k.knopf(EoInvestierenBlattKnoten.T_ABBRECHEN)
	assert_str(links.text).is_equal(String(EoInvestierenBlattKnoten.T_HAEFEN))
	links.pressed.emit()
	assert_bool(_blatt.takt_aktiv()).is_false()
	assert_array(Array(_blatt.hafenwahl().folge())).is_equal([ROTTERDAM, DAKAR])
	assert_object(k.knopf(EoInvestierenBlattKnoten.T_WEITER_TAKT)).is_not_null()


func test_investieren_knoten_ohne_masse_keine_mindesthoehe() -> void:
	var k: EoInvestierenBlattKnoten = _knoten(null)
	assert_float(k.knopf(EoInvestierenBlattKnoten.T_NEUE_LINIE).custom_minimum_size.y).is_equal(0.0)


func test_oberflaeche_masse_eintrag_h_fehlt_liefert_null() -> void:
	var d: Dictionary = Fx.STARTWERTE.duplicate()
	d.erase("eintrag_h")
	assert_object(OberflaecheMasse.aus_text(JSON.stringify(d))).is_null()
	assert_float(Fx.masse().eintrag_h).is_equal(48.0)
