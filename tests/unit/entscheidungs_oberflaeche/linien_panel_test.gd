## Story 017 Linien-Panel: Schiffe AC-54, AC-55, AC-58 und Fracht AC-67 (Regeln des Zählers, Knoten, Tippflächen;
## Screenshots `sr-schiff-ansehen.png`, `sr-tippflaechen.png`, `fn-linien-panel.png` sind getrennter Beleg).
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
## Werte wie `assets/data/darstellung/kommando_weg.json` (kein Datei-I/O im Unit-Test).
const WEG_JSON: String = """{"sichern_verzug_ms": 100, "sichern_verzug_min_ms": 50, "sichern_verzug_max_ms": 300,
	"texte": {"eo_sichern": "Wird gesichert", "eo_gesetzt": "Maßnahme gesetzt"}}"""
## Kopie von `assets/data/darstellung/linien_panel.json`.
const PANEL: Dictionary = {
	"masse": {"tipp_min": 48, "bedarf_breite": 84, "eintrag_h": 60, "knopf_h": 48, "stufe_h": 52, "stufe_umriss": 3,
			"titel_h": 44, "takt_h": 96, "schiffszahl_h": 116, "feld_rand": 13, "feld_spalt": 4},
	"texte": {"titel_lage": "{linie} · {lage}", "lage_im_takt": "im Takt", "lage_hinkt": "hinkt", "lage_unterbesetzt": "unterbesetzt",
		"lage_wird_gemessen": "wird gemessen", "lage_ohne_schiffe": "ohne Schiffe", "takt": "Soll {soll} h, Ist {ist} h",
		"takt_ohne_ist": "Soll {soll} h, Ist wird gemessen",
		"wartend": "{richtung}: {teu} TEU an {hafen}", "schiffe_kopf": "Schiffe dieser Linie",
		"aufloesen": "Linie auflösen", "aufloesen_titel": "{linie} auflösen?", "aufloesen_titel_ohne": "Linie auflösen?",
		"aufloesen_schiffe": "{n} Schiffe sind danach unzugeteilt.",
		"aufloesen_schiffe_eins": "1 Schiff ist danach unzugeteilt.",
		"aufloesen_reise": "Sie beenden ihre laufende Reise und liegen dann frei auf Reede.",
		"aufloesen_reise_eins": "Es beendet seine laufende Reise und liegt dann frei auf Reede.",
		"aufloesen_abbrechen": "Abbrechen", "aufloesen_ausfuehren": "Auflösen", "minus": "−", "plus": "+", "auf_bedarf": "Auf Bedarf", "bedarf": "Bedarf {n}",
		"anzeige": "{aktuell} Schiffe", "anzeige_eins": "1 Schiff", "anzeige_wahl": "{aktuell}{pfeil}{ziel} Schiffe", "anzeige_wahl_eins": "{aktuell}{pfeil}1 Schiff", "setzen": "Schiffszahl setzen",
		"takt_stufe": "{h} h", "takt_schiffe": "{n} Sch.", "takt_gilt": "gilt", "takt_waehlen": "Takt wählen", "takt_setzen": "Takt setzen"},
}
## Tippfläche Mindestmaß (Schiffe AC-55), dp.
const TIPP_MIN_DP: float = 44.0
const LINIE_NORD: int = 3
const BESITZER: int = 1
const FLOTTE_MAX: int = 150
const SNAPSHOT: int = 11
const ZU_WENIG: String = "Nur 2 freie Schiffe."
const FLOTTE_VOLL: String = "Mehr Schiffe gehen nicht."
const EO_REF_BILD: Vector2i = Vector2i(390, 844)

var _kern: EoFakeKern
var _prognose: EoFakePrognose


func before_test() -> void:
	_kern = EoFakeKern.new()
	_prognose = EoFakePrognose.new()


## Lage von AC-58: 4 Schiffe, 2 frei, Bedarf 7; Fracht AC-67: hin 70, rueck 20 an Hafen 2.
func _daten(aktuell: int = 4, frei: int = 2, bedarf: int = 7) -> LinienPanel.Daten:
	var d: LinienPanel.Daten = LinienPanel.Daten.new()
	d.linie_id = LINIE_NORD
	d.linie = "Linie Nord"
	d.lage = "hinkt"
	d.takt_soll_h = 6
	d.takt_ist_h = 12
	d.aktuell = aktuell
	d.frei = frei
	d.bedarf = bedarf
	d.flotte_max = FLOTTE_MAX
	d.text_zu_wenig = ZU_WENIG
	d.text_flotte_max = FLOTTE_VOLL
	d.vorschau_zu = func(soll: int) -> String: return "Vorschau zu %d." % soll
	for paar: Array in [["hin", 70], ["rueck", 20]]:
		var r: LinienPanel.Richtung = LinienPanel.Richtung.new()
		r.richtung = paar[0]
		r.hafen = "Hafen 2"
		r.teu = paar[1]
		d.wartend.append(r)
	for i: int in 2:
		var s: LinienPanel.SchiffEintrag = LinienPanel.SchiffEintrag.new()
		s.id = 20 + i
		s.text = "Feeder %d · hin, 180 TEU" % i
		d.schiffe.append(s)
	return d


func _panel(d: LinienPanel.Daten = _daten()) -> LinienPanel:
	var weg: KommandoWeg = KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(WEG_JSON), null,
			func(g: StringName) -> String: return String(g))
	var steuerung: PrognoseSteuerung = PrognoseSteuerung.new(_prognose, 3)
	var p: LinienPanel = auto_free(LinienPanel.new(_werte(), LinienPanel.Texte.aus_dict(PANEL), weg, steuerung,
			BESITZER))
	p.zeit_quelle_setzen(func() -> int: return 0)
	p.oeffnen(SNAPSHOT, d)
	return p


func _werte() -> ErgebniskarteWerte:
	return ErgebniskarteWerte.aus_text(JSON.stringify({"grund": "#184C58", "schrift": "#ECE4D4",
			"schrift_leise": "#C8C0B0", "schrift_auf_pille": "#0C3440", "radius": 12, "rand": 16, "abstand": 8,
			"spalt": 8, "pille_umriss": 2, "pille_innen": 10, "pille_hoehe": 24, "pille_klein_hoehe": 20,
			"pille_breite": 128, "groesse_satz": 16, "groesse_pille": 14, "groesse_klein": 13, "rest_strich": 1.5,
			"rest_an": 3, "rest_aus": 3}))


func _text(p: LinienPanel, pfad: String) -> String:
	var n: Node = p.get_node_or_null(pfad)
	if n is Label:
		return (n as Label).text
	if n is Button:
		return (n as Button).text
	return "<fehlt: %s>" % pfad


# --- Schiffe AC-54 ---

func test_linien_panel_ac54_treffer_eigene_linie_oeffnet_linien_panel_kein_schiffs_panel() -> void:
	var ls: EoFakeLs = EoFakeLs.new()
	ls.kern = _kern
	var karte: EoFakeKarte = auto_free(EoFakeKarte.new())
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	var o: Oberflaeche = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(o)
	o.einrichten(ls, _kern, _prognose, karte, func(s: StringName) -> String: return String(s),
			EoFakeLs.brennpunkte_lesen, null, null, null, null, KommandoWeg.Werte.aus_text(WEG_JSON))
	o._process(0.0)
	karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	assert_int(o.stapel().ebenen().size()).is_equal(1)
	assert_str(String(o.stapel().oben().art)).is_equal(String(Oberflaeche.LINIE))


func test_linien_panel_ac54_schiff_der_liste_meldet_schiffs_id() -> void:
	var p: LinienPanel = _panel()
	var ids: Array[int] = []
	p.schiff_gewaehlt.connect(func(id: int) -> void: ids.append(id))
	assert_str(_text(p, "Rolle/Inhalt/SchiffeKopf")).is_equal("Schiffe dieser Linie")
	(p.get_node("Liste/Inhalt/Schiff1") as Button).pressed.emit()
	assert_array(ids).contains_exactly([21])


func test_linien_panel_ac54_linie_aufloesen_ist_letzter_listeneintrag_und_meldet_linie() -> void:
	var p: LinienPanel = _panel()
	var linien: Array[int] = []
	p.aufloesen_gewaehlt.connect(func(id: int) -> void: linien.append(id))
	assert_int(p.get_node("Liste/Inhalt/Aufloesen").get_index()).is_equal(p.get_node("Liste/Inhalt/Schiff1").get_index() + 1)
	(p.get_node("Liste/Inhalt/Aufloesen") as Button).pressed.emit()
	assert_array(linien).contains_exactly([LINIE_NORD])
	assert_array(_kern.gesendet).is_empty()


# --- Schiffe AC-55 ---

func test_linien_panel_ac55_plus_minus_bedarf_setzen_messen_mindestens_44_dp() -> void:
	var p: LinienPanel = _panel()
	for pfad: String in ["Felder/Inhalt/Feld/Zaehler/Minus", "Felder/Inhalt/Feld/Zaehler/Plus", "Felder/Inhalt/Feld/Zaehler/Bedarf", "Setzen"]:
		var b: Button = p.get_node(pfad) as Button
		assert_float(b.get_combined_minimum_size().y).is_greater_equal(TIPP_MIN_DP)
		if pfad != "Setzen":
			assert_float(b.get_combined_minimum_size().x).is_greater_equal(TIPP_MIN_DP)


# --- Schiffe AC-58 ---

func test_linien_panel_ac58_anzeige_einzahl_bei_einem_schiff() -> void:
	var p: LinienPanel = _panel(_daten(1, 2, 1))
	assert_str(_text(p, "Felder/Inhalt/Feld/Zaehler/Anzeige")).is_equal("1 Schiff")


func test_linien_panel_ac58_plus_waehlt_ziel_5_ohne_kommando() -> void:
	var p: LinienPanel = _panel()
	assert_bool(p.plus()).is_true()
	assert_int(p.ziel()).is_equal(5)
	assert_bool(p.gewaehlt()).is_true()
	assert_str(_text(p, "Felder/Inhalt/Feld/Vorschau")).is_equal("Vorschau zu 5.")
	assert_str(_text(p, "Felder/Inhalt/Feld/Zaehler/Anzeige")).is_equal("4%s5 Schiffe" % LinienPanel.PFEIL_PLATZ)
	assert_str((p.get_node("Felder/Inhalt/Feld/Zaehler/Anzeige") as Label).accessibility_name).is_equal("4 → 5 Schiffe")
	assert_array(_kern.gesendet).is_empty()


func test_linien_panel_ac58_wahl_eines_schiffs_steht_in_der_einzahl() -> void:
	var p: LinienPanel = _panel(_daten(0, 2, 1))
	assert_bool(p.plus()).is_true()
	assert_str(_text(p, "Felder/Inhalt/Feld/Zaehler/Anzeige")).is_equal("0%s1 Schiff" % LinienPanel.PFEIL_PLATZ)


func test_linien_panel_ac58_ziel_zurueck_auf_aktuell_hebt_wahl_auf() -> void:
	var p: LinienPanel = _panel()
	p.plus()
	p.minus()
	assert_int(p.ziel()).is_equal(4)
	assert_bool(p.gewaehlt()).is_false()
	assert_bool((p.get_node("Setzen") as Button).disabled).is_true()


func test_linien_panel_ac58_plus_sperrt_bei_aktuell_plus_frei_mit_zu_wenig_schiffe() -> void:
	var p: LinienPanel = _panel()
	p.plus()
	p.plus()
	assert_bool(p.plus()).is_false()
	assert_int(p.ziel()).is_equal(6)
	assert_bool(p.plus_gesperrt()).is_true()
	assert_bool((p.get_node("Felder/Inhalt/Feld/Zaehler/Plus") as Button).disabled).is_true()
	assert_str(_text(p, "Felder/Inhalt/Feld/Grund")).starts_with(ZU_WENIG)


func test_linien_panel_ac58_minus_sperrt_bei_0() -> void:
	var p: LinienPanel = _panel()
	for i: int in 4:
		assert_bool(p.minus()).is_true()
	assert_bool(p.minus()).is_false()
	assert_int(p.ziel()).is_equal(0)
	assert_bool(p.minus_gesperrt()).is_true()


func test_linien_panel_ac58_plus_sperrt_bei_flotte_max_150_mit_eigenem_grund() -> void:
	var p: LinienPanel = _panel(_daten(149, 5, 149))
	assert_bool(p.plus()).is_true()
	assert_bool(p.plus()).is_false()
	assert_int(p.ziel()).is_equal(FLOTTE_MAX)
	assert_str(p.grund_text()).is_equal(FLOTTE_VOLL)


func test_linien_panel_ac58_auf_bedarf_4_2_7_setzt_ziel_6_mit_zu_wenig_schiffe() -> void:
	var p: LinienPanel = _panel()
	assert_bool(p.auf_bedarf()).is_true()
	assert_int(p.ziel()).is_equal(6)
	assert_str(_text(p, "Felder/Inhalt/Feld/Grund")).starts_with(ZU_WENIG)
	assert_array(_kern.gesendet).is_empty()


func test_linien_panel_ac58_auf_bedarf_gesperrt_bei_bedarf_gleich_aktuell() -> void:
	var p: LinienPanel = _panel(_daten(4, 2, 4))
	assert_bool(p.auf_bedarf_gesperrt()).is_true()
	assert_bool(p.auf_bedarf()).is_false()
	assert_bool((p.get_node("Felder/Inhalt/Feld/Zaehler/Bedarf") as Button).disabled).is_true()


func test_linien_panel_ac58_jede_wahl_ist_genau_ein_prognose_kandidat() -> void:
	var p: LinienPanel = _panel()
	p.plus()
	var letzte: Array = _prognose.anforderungen.back()
	var kandidaten: Array = letzte[1]
	assert_int(kandidaten.size()).is_equal(1)
	assert_dict((kandidaten[0] as Kommando).nutzdaten).is_equal(
			{SchiffeApi.NUTZ_LINIE: LINIE_NORD, SchiffeApi.NUTZ_SOLL: 5})


func test_linien_panel_ac58_erst_setzen_sendet_schiffszahl_setzen() -> void:
	var p: LinienPanel = _panel()
	p.plus()
	p.plus()
	assert_array(_kern.gesendet).is_empty()
	var e: PruefErgebnis = p.setzen(0)
	assert_bool(e.angenommen).is_true()
	assert_int(_kern.gesendet.size()).is_equal(1)
	assert_str(String(_kern.gesendet[0].art)).is_equal(String(SchiffeApi.ART_SCHIFFSZAHL_SETZEN))
	assert_int(int(_kern.gesendet[0].nutzdaten[SchiffeApi.NUTZ_SOLL])).is_equal(6)


func test_linien_panel_ac58_nach_bestaetigung_neue_zahl_erst_mit_neuem_snapshot() -> void:
	var p: LinienPanel = _panel()
	p.plus()
	p.setzen(0)
	assert_str(_text(p, "Felder/Inhalt/Feld/Zaehler/Anzeige")).is_not_equal("5 Schiffe")
	p.daten_setzen(SNAPSHOT + 1, _daten(5, 1, 7))
	assert_int(p.ziel()).is_equal(5)
	assert_bool(p.gewaehlt()).is_false()


# --- Fracht AC-67 ---

func test_linien_panel_ac67_nennt_wartende_teu_je_richtung() -> void:
	var p: LinienPanel = _panel()
	assert_str(_text(p, "Rolle/Inhalt/Wartend0")).is_equal("hin: 70 TEU an Hafen 2")
	assert_str(_text(p, "Rolle/Inhalt/Wartend1")).is_equal("rueck: 20 TEU an Hafen 2")


func test_linien_panel_wertedatei_ist_vollstaendig() -> void:
	assert_object(LinienPanel.Texte.aus_dict(PANEL)).is_not_null()
	var kaputt: Dictionary = PANEL.duplicate(true)
	kaputt["texte"].erase("setzen")
	assert_object(LinienPanel.Texte.aus_dict(kaputt)).is_null()


func test_linien_panel_titel_ohne_lage_steht_ohne_trenner() -> void:
	var d: LinienPanel.Daten = _daten()
	d.lage = ""
	var p: LinienPanel = _panel(d)
	assert_str((p.get_node("Titel") as Label).text).is_equal("Linie Nord")


func test_linien_panel_ist_ohne_messwert_wird_gemessen() -> void:
	var d: LinienPanel.Daten = _daten()
	assert_str((_panel(d).get_node("Rolle/Inhalt/TaktZeile") as Label).text).is_equal("Soll 6 h, Ist 12 h")
	d.takt_ist_h = LinienPanel.OHNE_MESSWERT
	assert_str((_panel(d).get_node("Rolle/Inhalt/TaktZeile") as Label).text).is_equal("Soll 6 h, Ist wird gemessen")


# --- Feld Takt (Liniennetz AC-69, AC-72; UX `panels.md` PN-5, PN-7, PN-8) ---

const STUFE_8_H: int = 2
const STUFE_6_H: int = 3


func _daten_mit_takt() -> LinienPanel.Daten:
	var d: LinienPanel.Daten = _daten()
	d.takt_stufen.assign([{"h": 24, "bedarf": 1}, {"h": 12, "bedarf": 2}, {"h": 8, "bedarf": 3}, {"h": 6, "bedarf": 4}])
	d.takt_stufe = STUFE_6_H
	return d


func _chip(p: LinienPanel, index: int) -> EoTaktChip:
	return p.get_node("Felder/Inhalt/Takt/Stufen/Stufe%d" % index) as EoTaktChip


func test_linien_panel_ac69_vier_chips_nennen_abstand_ringe_und_bedarf() -> void:
	var p: LinienPanel = _panel(_daten_mit_takt())
	for fall: Array in [[0, "24 h", 1, "1 Sch."], [1, "12 h", 2, "2 Sch."], [2, "8 h", 3, "3 Sch."], [3, "6 h", 0, "gilt"]]:
		var c: EoTaktChip = _chip(p, fall[0])
		assert_str((c.get_node("Spalte/Stunden") as Label).text).is_equal(fall[1])
		assert_int(c.ringe()).is_equal(fall[2])
		assert_str(c.bedarf_text()).is_equal(fall[3])
		assert_float(c.get_combined_minimum_size().y).is_greater_equal(TIPP_MIN_DP)
	assert_bool(_chip(p, STUFE_6_H).disabled).is_true()
	assert_str(_text(p, "Felder/Inhalt/Takt/TaktText")).is_equal("Takt wählen")
	assert_str(_text(p, "Setzen")).is_equal("Takt setzen")
	assert_bool((p.get_node("Setzen") as Button).disabled).is_true()


func test_linien_panel_ac72_stufe_waehlen_sendet_nichts_und_zweiter_tipp_hebt_auf() -> void:
	var p: LinienPanel = _panel(_daten_mit_takt())
	_chip(p, STUFE_8_H).pressed.emit()
	assert_int(p.takt_gewaehlt()).is_equal(STUFE_8_H)
	assert_bool(_chip(p, STUFE_8_H).button_pressed).is_true()
	assert_bool((p.get_node("Setzen") as Button).disabled).is_false()
	_chip(p, STUFE_8_H).pressed.emit()
	assert_int(p.takt_gewaehlt()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_bool((p.get_node("Setzen") as Button).disabled).is_true()
	assert_array(_kern.gesendet).is_empty()


func test_linien_panel_geltende_stufe_waehlt_nichts() -> void:
	var p: LinienPanel = _panel(_daten_mit_takt())
	assert_bool(p.takt_tippen(STUFE_6_H)).is_false()
	assert_int(p.takt_gewaehlt()).is_equal(KommandoWeg.KEINE_WAHL)


func test_linien_panel_takt_und_schiffszahl_verwerfen_einander() -> void:
	var p: LinienPanel = _panel(_daten_mit_takt())
	p.plus()
	assert_str(_text(p, "Setzen")).is_equal("Schiffszahl setzen")
	p.takt_tippen(STUFE_8_H)
	assert_bool(p.gewaehlt()).is_false()
	assert_int(p.ziel()).is_equal(4)
	assert_str(_text(p, "Setzen")).is_equal("Takt setzen")
	p.plus()
	assert_int(p.takt_gewaehlt()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_int(p.ziel()).is_equal(5)


func test_linien_panel_takt_setzen_sendet_takt_und_neue_stufe_gilt() -> void:
	var p: LinienPanel = _panel(_daten_mit_takt())
	p.takt_tippen(STUFE_8_H)
	var kandidaten: Array = _prognose.anforderungen.back()[1]
	assert_int(kandidaten.size()).is_equal(1)
	(p.get_node("Setzen") as Button).pressed.emit()
	assert_int(_kern.gesendet.size()).is_equal(1)
	assert_str(String(_kern.gesendet[0].art)).is_equal(String(LiniennetzApi.ART_TAKT_SETZEN))
	assert_int(int(_kern.gesendet[0].nutzdaten[LiniennetzApi.NUTZ_LINIE])).is_equal(LINIE_NORD)
	assert_int(int(_kern.gesendet[0].nutzdaten[LiniennetzApi.NUTZ_STUFE])).is_equal(STUFE_8_H)
	assert_str(_chip(p, STUFE_8_H).bedarf_text()).is_equal("gilt")
	assert_str(_text(p, "Felder/Inhalt/Takt/TaktText")).is_equal("Maßnahme gesetzt")
