## Story 018 Schiffs-Panel, Ablehnungen und Infokarte: Schiffe AC-56, AC-57 und KI-Reederei AC-47 (Texte, Knoten,
## Farben, keine Knöpfe auf der Infokarte). Screenshots `sr-ablehnung-[grund].png`, `sr-schiffs-panel-[fall].png`,
## `ki-reederei-infokarte-[datum].png` sind getrennter Beleg.
extends GdUnitTestSuite

## Kopie von `assets/data/darstellung/schiffs_panel.json` (kein Datei-I/O im Unit-Test).
const SP_JSON: String = '''{"masse": {"knopf_h": 48}, "texte": {"titel": "{klasse}", "faehrt": "Fährt auf Linie {linie}", "frei": "Frei auf Reede in Hafen {hafen}", "ausscheidend": "Scheidet aus der Linie {linie} aus", "danach_frei": "Danach frei auf Reede in Hafen {hafen}", "ladung_zurueck": "Ladung geht bei Ankunft zurück an den Hafen.", "ziel": "Ziel {hafen}", "ankunft": "Ankunft in {h} h", "ankunft_kurz": "Ankunft in unter 1 h", "ladung": "{teu} von {kap} TEU", "leer": "leer", "hin": "hin", "zurueck": "zurück", "aufteilung": "{name}: {wert}", "zur_linie": "Zur Linie", "vorschau_dazu": "{n} Schiffe kommen dazu. Erstes am Wendehafen in etwa {h} h.", "vorschau_dazu_kurz": "{n} Schiffe kommen dazu. Erstes am Wendehafen in unter 1 h.", "vorschau_dazu_ohne": "{n} Schiffe kommen dazu.", "vorschau_weg": "{n} Schiffe scheiden aus.", "vorschau_dazu_eins": "1 Schiff kommt dazu. Es ist in etwa {h} h am Wendehafen.", "vorschau_dazu_kurz_eins": "1 Schiff kommt dazu. Es ist in unter 1 h am Wendehafen.", "vorschau_dazu_ohne_eins": "1 Schiff kommt dazu.", "vorschau_weg_eins": "1 Schiff scheidet aus.", "zu_wenig_schiffe": "Nur {n} freie Schiffe.", "zu_wenig_schiffe_eins": "Nur 1 freies Schiff.", "soll_unveraendert": "Diese Schiffszahl gilt schon.", "flotte_max": "Mehr Schiffe gehen nicht.", "linie_weg": "Diese Linie gibt es nicht mehr.", "geht_nicht": "Das geht gerade nicht."}, "infokarte": {"titel": "{name}", "trenner": " – ", "takt": "Takt {h} h", "schiffe": "{n} Schiffe", "schiffe_eins": "1 Schiff", "satz": "Fremde Linie. Keine Maßnahmen, keine Prognose. Welt-Ladung lädt, wer zuerst kommt."}}'''
const WEG_JSON: String = """{"sichern_verzug_ms": 100, "sichern_verzug_min_ms": 50, "sichern_verzug_max_ms": 300,
	"texte": {"eo_sichern": "Wird gesichert", "eo_gesetzt": "Maßnahme gesetzt"}}"""
const LP: Dictionary = {
	"masse": {"tipp_min": 48, "bedarf_breite": 84, "eintrag_h": 60, "knopf_h": 48, "stufe_h": 52, "stufe_umriss": 3,
			"titel_h": 44, "takt_h": 96, "schiffszahl_h": 116, "feld_rand": 13, "feld_spalt": 4},
	"texte": {"titel_lage": "{linie} · {lage}", "lage_im_takt": "im Takt", "lage_hinkt": "hinkt",
		"lage_unterbesetzt": "unterbesetzt", "lage_wird_gemessen": "wird gemessen", "lage_ohne_schiffe": "ohne Schiffe",
		"takt": "Soll {soll} h, Ist {ist} h",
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
## Zinnober der Hausfarben (darf bei Ablehnungen nirgends erscheinen).
const ZINNOBER: Color = Color("#E2532D")
const SECHS_H_S: int = 21600
const KNAPP_UNTER_1H_S: int = 3599
const LINIE_NORD: int = 3
const TIPP_MIN_DP: float = 44.0

var _kern: EoFakeKern


func before_test() -> void:
	_kern = EoFakeKern.new()


func _werte() -> ErgebniskarteWerte:
	return ErgebniskarteWerte.aus_text(JSON.stringify({"grund": "#184C58", "schrift": "#ECE4D4",
			"schrift_leise": "#C8C0B0", "schrift_auf_pille": "#0C3440", "radius": 12, "rand": 16, "abstand": 8,
			"spalt": 8, "pille_umriss": 2, "pille_innen": 10, "pille_hoehe": 24, "pille_klein_hoehe": 20,
			"pille_breite": 128, "groesse_satz": 16, "groesse_pille": 14, "groesse_klein": 13, "rest_strich": 1.5,
			"rest_an": 3, "rest_aus": 3}))


func _texte() -> SchiffsPanel.Texte:
	return SchiffsPanel.Texte.aus_text(SP_JSON)


func _schiff(zustand: SchiffsPanel.Zustand) -> SchiffsPanel.Daten:
	var d: SchiffsPanel.Daten = SchiffsPanel.Daten.new()
	d.schiff_id = 20
	d.klasse = "Feeder"
	d.zustand = zustand
	d.linie_id = LINIE_NORD
	d.linie = "Nord"
	d.reede_hafen = "Santos"
	d.ziel_hafen = "Dakar"
	d.t_ankunft_s = SECHS_H_S
	d.ladung_teu = 180
	d.kapazitaet_teu = 300
	d.richtung = SchiffsPanel.RICHTUNG_HIN
	if zustand == SchiffsPanel.Zustand.UNZUGETEILT:
		d.linie_id = SchiffsPanel.LINIE_KEINE
		d.linie = ""
		d.ziel_hafen = ""
		d.t_ankunft_s = SchiffsPanel.ANKUNFT_KEINE
		d.ladung_teu = 0
		d.richtung = &""
	return d


func _panel(d: SchiffsPanel.Daten) -> SchiffsPanel:
	var p: SchiffsPanel = auto_free(SchiffsPanel.new(_werte(), _texte()))
	p.zeigen(d)
	return p


func _text(p: Node, pfad: String) -> String:
	var n: Node = p.get_node_or_null(pfad)
	if n is Label:
		return (n as Label).text
	if n is Button:
		return (n as Button).text
	return "<fehlt: %s>" % pfad


func _farben(wurzel: Node) -> Array[Color]:
	var aus: Array[Color] = []
	for n: Node in wurzel.find_children("*", "Control", true, false):
		var c: Control = n as Control
		if c.has_theme_color_override(&"font_color"):
			aus.append(c.get_theme_color(&"font_color"))
	return aus


# --- Schiffe AC-57 ---

func test_schiffs_panel_ac57_faehrt_zeigt_linie_und_richtung_hin_oder_zurueck() -> void:
	var d: SchiffsPanel.Daten = _schiff(SchiffsPanel.Zustand.FAEHRT)
	var p: SchiffsPanel = _panel(d)
	assert_str(_text(p, "Titel")).is_equal("Feeder")
	assert_str(_text(p, "Lage")).is_equal("Fährt auf Linie Nord")
	assert_str(_text(p, "Richtung")).is_equal("hin")
	d.richtung = SchiffsPanel.RICHTUNG_ZURUECK
	p.zeigen(d)
	assert_str(_text(p, "Richtung")).is_equal("zurück")


func test_schiffs_panel_ac57_unzugeteilt_frei_auf_reede_ohne_richtung_ohne_zur_linie() -> void:
	var p: SchiffsPanel = _panel(_schiff(SchiffsPanel.Zustand.UNZUGETEILT))
	assert_str(_text(p, "Lage")).is_equal("Frei auf Reede in Hafen Santos")
	assert_object(p.get_node_or_null("Richtung")).is_null()
	assert_object(p.get_node_or_null("ZurLinie")).is_null()


func test_schiffs_panel_ac57_ausscheidend_mit_ladung_drei_saetze() -> void:
	var p: SchiffsPanel = _panel(_schiff(SchiffsPanel.Zustand.AUSSCHEIDEND))
	assert_str(_text(p, "Lage")).is_equal("Scheidet aus der Linie Nord aus")
	assert_str(_text(p, "Danach")).is_equal("Danach frei auf Reede in Hafen Santos")
	assert_str(_text(p, "LadungZurueck")).is_equal("Ladung geht bei Ankunft zurück an den Hafen.")


func test_schiffs_panel_ac57_ausscheidend_ohne_ladung_kein_ladungssatz() -> void:
	var d: SchiffsPanel.Daten = _schiff(SchiffsPanel.Zustand.AUSSCHEIDEND)
	d.ladung_teu = 0
	assert_object(_panel(d).get_node_or_null("LadungZurueck")).is_null()


func test_schiffs_panel_ac57_ankunft_6h_und_unter_1h() -> void:
	var t: SchiffsPanel.Texte = _texte()
	assert_str(SchiffsPanel.ankunft_text(t, SECHS_H_S)).is_equal("Ankunft in 6 h")
	assert_str(SchiffsPanel.ankunft_text(t, KNAPP_UNTER_1H_S)).contains("unter 1 h")
	var p: SchiffsPanel = _panel(_schiff(SchiffsPanel.Zustand.FAEHRT))
	assert_str(_text(p, "Ziel")).is_equal("Ziel Dakar")
	assert_str(_text(p, "Ankunft")).is_equal("Ankunft in 6 h")


func test_schiffs_panel_ac57_ladung_180_von_300_und_ueberfuehrung_leer_ohne_richtung() -> void:
	var d: SchiffsPanel.Daten = _schiff(SchiffsPanel.Zustand.FAEHRT)
	var p: SchiffsPanel = _panel(d)
	assert_str(_text(p, "Ladung")).is_equal("180 von 300 TEU")
	d.ueberfuehrung = true
	d.ladung_teu = 0
	p.zeigen(d)
	assert_str(_text(p, "Ladung")).is_equal("leer")
	assert_object(p.get_node_or_null("Richtung")).is_null()


func test_schiffs_panel_ac57_hafenaufteilung_ohne_zeilen_mit_wert_0() -> void:
	var zeilen: Array[SchiffsPanel.AufteilungZeile] = []
	for paar: Array in [["Am Kai", 2], ["Wartet auf Kai", 0], ["Wartet auf Abfahrt", 1], ["Frei auf Reede", 0]]:
		var z: SchiffsPanel.AufteilungZeile = SchiffsPanel.AufteilungZeile.new()
		z.name = paar[0]
		z.wert = paar[1]
		zeilen.append(z)
	var aus: PackedStringArray = SchiffsPanel.aufteilung_zeilen(_texte(), zeilen)
	assert_array(Array(aus)).is_equal(["Am Kai: 2", "Wartet auf Abfahrt: 1"])


func test_schiffs_panel_ac57_vorschau_dazu_2_in_6h_und_senken_um_2() -> void:
	var t: SchiffsPanel.Texte = _texte()
	assert_str(SchiffsPanel.vorschau_text(t, 2, SECHS_H_S)).is_equal(
			"2 Schiffe kommen dazu. Erstes am Wendehafen in etwa 6 h.")
	assert_str(SchiffsPanel.vorschau_text(t, -2, SchiffsPanel.ANKUNFT_KEINE)).is_equal("2 Schiffe scheiden aus.")
	assert_str(SchiffsPanel.vorschau_text(t, 0, SchiffsPanel.ANKUNFT_KEINE)).is_empty()


func test_schiffs_panel_ac57_vorschau_einzahl_bei_einem_schiff() -> void:
	var t: SchiffsPanel.Texte = _texte()
	assert_str(SchiffsPanel.vorschau_text(t, 1, SECHS_H_S)).is_equal(
			"1 Schiff kommt dazu. Es ist in etwa 6 h am Wendehafen.")
	assert_str(SchiffsPanel.vorschau_text(t, 1, SECHS_H_S / 6 - 1)).is_equal(
			"1 Schiff kommt dazu. Es ist in unter 1 h am Wendehafen.")
	assert_str(SchiffsPanel.vorschau_text(t, 1, SchiffsPanel.ANKUNFT_KEINE)).is_equal("1 Schiff kommt dazu.")
	assert_str(SchiffsPanel.vorschau_text(t, -1, SchiffsPanel.ANKUNFT_KEINE)).is_equal("1 Schiff scheidet aus.")


func test_schiffs_panel_ac57_zur_linie_meldet_linie_und_misst_mindestens_44dp() -> void:
	var p: SchiffsPanel = _panel(_schiff(SchiffsPanel.Zustand.FAEHRT))
	var b: Button = p.get_node("ZurLinie") as Button
	assert_float(b.custom_minimum_size.x).is_greater_equal(TIPP_MIN_DP)
	assert_float(b.custom_minimum_size.y).is_greater_equal(TIPP_MIN_DP)
	var gemeldet: Array[int] = []
	p.zur_linie.connect(func(l: int) -> void: gemeldet.append(l))
	b.pressed.emit()
	assert_array(gemeldet).is_equal([LINIE_NORD])
	var knoepfe: int = p.find_children("*", "BaseButton", true, false).size()
	assert_int(knoepfe).is_equal(1)


func test_schiffs_panel_texte_fehlender_schluessel_liefert_null() -> void:
	var d: Dictionary = JSON.parse_string(SP_JSON)
	(d["texte"] as Dictionary).erase("leer")
	assert_object(SchiffsPanel.Texte.aus_dict(d)).is_null()


# --- Schiffe AC-56 ---

func test_schiffs_panel_ac56_ablehnungstexte_je_grund() -> void:
	var t: SchiffsPanel.Texte = _texte()
	assert_str(SchiffsPanel.ablehnung_text(t, &"zu_wenig_schiffe", 2)).is_equal("Nur 2 freie Schiffe.")
	assert_str(SchiffsPanel.ablehnung_text(t, &"zu_wenig_schiffe", 1)).is_equal("Nur 1 freies Schiff.")
	assert_str(SchiffsPanel.ablehnung_text(t, &"soll_unveraendert")).is_equal("Diese Schiffszahl gilt schon.")
	assert_str(SchiffsPanel.ablehnung_text(t, &"flotte_max")).is_equal("Mehr Schiffe gehen nicht.")
	for g: StringName in [&"linie_unbekannt", &"linie_aufgeloest"]:
		assert_str(SchiffsPanel.ablehnung_text(t, g)).is_equal("Diese Linie gibt es nicht mehr.")
	for g: StringName in SchiffsPanel.gruende_unerreichbar():
		assert_str(SchiffsPanel.ablehnung_text(t, g)).is_equal("Das geht gerade nicht.")
	assert_str(SchiffsPanel.ablehnung_text(t, &"fremder_grund")).is_empty()


func test_schiffs_panel_ac56_ablehnung_am_linien_panel_knochenweiss_kein_zinnober_kein_kartenruf() -> void:
	var t: SchiffsPanel.Texte = _texte()
	var faelle: Array[StringName] = [&"zu_wenig_schiffe", &"soll_unveraendert", &"flotte_max", &"linie_aufgeloest"]
	faelle.append_array(SchiffsPanel.gruende_unerreichbar())
	for grund: StringName in faelle:
		var kern: EoFakeKern = EoFakeKern.new()
		var abgelehnt: PruefErgebnis = PruefErgebnis.new()
		abgelehnt.grund = grund
		kern.antwort_senden = abgelehnt
		var weg: KommandoWeg = KommandoWeg.new(kern, KommandoWeg.Werte.aus_text(WEG_JSON), null,
				func(g: StringName) -> String: return SchiffsPanel.ablehnung_text(t, g, 2))
		var p: LinienPanel = auto_free(LinienPanel.new(_werte(), LinienPanel.Texte.aus_dict(LP), weg, null, 1))
		p.zeit_quelle_setzen(func() -> int: return 0)
		p.oeffnen(11, _linie())
		var karte: EoFakeKarte = auto_free(EoFakeKarte.new())
		p.plus()
		# Test-Hook: der Kern lehnt jeden Grund ab, auch die im Normalbetrieb unerreichbaren.
		var e: PruefErgebnis = p.setzen(0)
		assert_bool(e.angenommen).is_false()
		var erwartet: String = SchiffsPanel.ablehnung_text(t, grund, 2)
		assert_str(_text(p, "Setzen")).is_equal(erwartet)
		assert_int(p.ziel()).is_equal(5)
		assert_array(_farben(p)).not_contains([ZINNOBER])
		assert_array(karte.rufe).is_empty()
		assert_int(kern.gesendet.size()).is_equal(1)


func _linie() -> LinienPanel.Daten:
	var d: LinienPanel.Daten = LinienPanel.Daten.new()
	d.linie_id = LINIE_NORD
	d.linie = "Nord"
	d.lage = "hinkt"
	d.aktuell = 4
	d.frei = 2
	d.bedarf = 7
	d.flotte_max = 150
	return d


# --- KI-Reederei AC-47 ---

func _infokarte(schiffe: int = 3) -> InfokarteFremdeLinie:
	var d: InfokarteFremdeLinie.Daten = InfokarteFremdeLinie.Daten.new()
	d.ki_name = "Südkreuz"
	d.haefen = PackedStringArray(["Santos", "Dakar"])
	d.takt_h = 12
	d.schiffe = schiffe
	var k: InfokarteFremdeLinie = auto_free(InfokarteFremdeLinie.new(_werte(),
			InfokarteFremdeLinie.Texte.aus_text(SP_JSON)))
	k.zeigen(d)
	return k


func test_infokarte_ac47_zeigt_name_hafenfolge_takt_schiffe_und_satz() -> void:
	var k: InfokarteFremdeLinie = _infokarte()
	assert_str(_text(k, "Titel")).is_equal("Südkreuz")
	assert_str(_text(k, "Haefen")).is_equal("Santos – Dakar")
	assert_str(_text(k, "Takt")).is_equal("Takt 12 h")
	assert_str(_text(k, "Schiffe")).is_equal("3 Schiffe")
	assert_str(_text(k, "Satz")).is_equal(
			"Fremde Linie. Keine Maßnahmen, keine Prognose. Welt-Ladung lädt, wer zuerst kommt.")


func test_infokarte_ac47_einzahl_bei_einem_schiff() -> void:
	assert_str(_text(_infokarte(1), "Schiffe")).is_equal("1 Schiff")


func test_infokarte_ac47_traegt_keinen_knopf_und_nimmt_keinen_fokus() -> void:
	var k: InfokarteFremdeLinie = _infokarte()
	assert_int(k.find_children("*", "BaseButton", true, false).size()).is_equal(0)
	for n: Node in k.find_children("*", "Control", true, false):
		assert_int((n as Control).focus_mode).is_equal(Control.FOCUS_NONE)
