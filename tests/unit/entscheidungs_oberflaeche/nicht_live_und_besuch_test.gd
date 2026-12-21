## EO Story 006: Kern nicht Live, neuer Besuch und Gründe der Fachsysteme (GDD Entscheidungs-Oberfläche Regel 12, Edge
## Cases „Kern nicht Live“ und „neuer Besuch“, AC-17, AC-28; Brennpunkte und Maßnahmen AC-26 und AC-8, Anzeige-Teile;
## TR-oberflaeche-004). Dazu der Nachzug aus Story 005 (Kommandoweg je Sheet, keine Eingabe an Griff und Karte während
## des Wartens, Regel 11) und das Einhängen des Bestätigungsstreifens aus Story 009 (Regel 5).
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
## Werte wie `assets/data/darstellung/kommando_weg.json` (kein Datei-I/O im Unit-Test).
const WERTE_JSON: String = """{"sichern_verzug_ms": 100, "sichern_verzug_min_ms": 50, "sichern_verzug_max_ms": 300,
	"texte": {"eo_sichern": "Wird gesichert", "eo_gesetzt": "Maßnahme gesetzt"}}"""
## Werte wie `assets/data/darstellung/prognose_zeile.json`.
const PROGNOSE_WERTE_JSON: String = """{"zeile_h": 60, "zeile_zuwachs": 20, "rechnet_ab_ms": 150, "texte": {"prognose.stufe.plus": "Plus", "prognose.stufe.minus": "Minus", "prognose.stufe.klein": "klein", "prognose.stufe.mittel": "mittel", "prognose.stufe.gross": "groß", "prognose.stufe.kaum": "kaum Wirkung", "prognose.trenner": " · ", "prognose.vorlaeufig": "vorläufig", "prognose.wird_gerechnet": "wird gerechnet", "prognose.keine": "keine Prognose", "prognose.lohnt.sofort": "lohnt sofort", "prognose.lohnt.bald": "lohnt bald", "prognose.lohnt.halber_tag": "lohnt ab einem halben Tag", "prognose.lohnt.morgen": "lohnt ab morgen", "prognose.lohnt.uebermorgen": "lohnt ab übermorgen"}}"""
## Ab hier steht vor dem ersten Messpunkt „wird gerechnet“ (rechnet_ab_ms 150).
const ZEIT_RECHNET_MS: int = 200
## Sprachschlüssel der Leiste und Sätze der besitzenden Systeme (Fixture).
const TEXTE: Dictionary = {
	&"eo_leiste_brennpunkte_n": "{n} Brennpunkte",
	&"eo_leiste_brennpunkte": "Brennpunkte",
	&"eo_leiste_kontor": "Kontor",
	&"eo_leiste_nah": "Nah",
	&"eo_leiste_welt": "Welt",
	&"bm_nicht_live": "Netz holt auf",
	&"zu_wenig_schiffe": "Zu wenig Schiffe auf der Linie.",
	&"takt_unveraendert": "Dieser Takt gilt schon.",
}
const BRENNPUNKT_ROTTERDAM: int = 7
const LINIE_NORD: int = 3
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const FELD_TAKT: int = 0
const FELD_SCHIFFE: int = 1
const TAKT_S: int = 43200
const SCHIFFE_ZIEL: int = 5
## Verzug des Journals im Fake (ms), länger als ein Bild.
const JOURNAL_VERZUG_MS: int = 500

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _o: Oberflaeche
var _uhr_ms: int = 0


func before_test() -> void:
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_uhr_ms = 0
	_o = _szene(_kern)


func _szene(port: KommandoPort) -> Oberflaeche:
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	var o: Oberflaeche = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(o)
	o.einrichten(_ls, port, EoFakePrognose.new(), _karte, _text, EoFakeLs.brennpunkte_lesen, null, null, null, null,
			KommandoWeg.Werte.aus_text(WERTE_JSON))
	o.zeit_quelle_setzen(func() -> int: return _uhr_ms)
	return o


func _text(schluessel: StringName) -> String:
	return TEXTE.get(schluessel, String(schluessel))


func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = 1
	k.art = art
	k.nutzdaten = nutzdaten
	return k


func _massnahmen() -> Array[Kommando]:
	return [
		_kommando(&"takt_setzen", {"linie": "Nord", "takt_s": TAKT_S}),
		_kommando(&"schiffszahl_setzen", {"linie": "Nord", "ziel": SCHIFFE_ZIEL}),
	]


## Öffnet per Kartentreffer [param art] und den Weg des obersten Sheets mit den Maßnahmen; wählt Feld [param feld].
func _sheet_mit_wahl(art: StringName, kennung: int, feld: int = FELD_TAKT) -> KommandoWeg:
	_o._process(0.0)
	_karte.melden(art, kennung)
	var weg: KommandoWeg = _o.kommando_weg(_o.stapel().oben())
	weg.oeffnen(_o.snapshot().snapshot_id, _massnahmen())
	weg.tippen(feld)
	return weg


# --- AC-17 (Regel 12): Primärknopf „Netz holt auf“, Wahl bleibt, neue Prüfung nach Live ---------------------------

func test_ac17_linien_panel_nicht_live_sperrt_knopf_mit_netz_holt_auf_und_wahl_bleibt() -> void:
	var weg: KommandoWeg = _sheet_mit_wahl(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	assert_int(weg.knopf()).is_equal(KommandoWeg.Knopf.FREI)

	_kern.live = false
	_o._process(0.0)

	assert_int(weg.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	assert_str(weg.knopf_text()).is_equal("Netz holt auf")
	assert_int(weg.wahl()).is_equal(FELD_TAKT)


func test_ac17_zurueck_auf_live_prueft_neu_und_gibt_knopf_frei() -> void:
	var weg: KommandoWeg = _sheet_mit_wahl(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	_kern.live = false
	_o._process(0.0)
	var pruefungen_vorher: int = _kern.geprueft.size()

	_kern.live = true
	_o._process(0.0)

	assert_int(_kern.geprueft.size()).is_equal(pruefungen_vorher + _massnahmen().size())
	assert_int(weg.knopf()).is_equal(KommandoWeg.Knopf.FREI)
	assert_str(weg.knopf_text()).is_empty()
	assert_int(weg.wahl()).is_equal(FELD_TAKT)


func test_ac17_neue_snapshots_ausserhalb_von_live_pruefen_nicht() -> void:
	_sheet_mit_wahl(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	_kern.live = false
	_o._process(0.0)
	var pruefungen: int = _kern.geprueft.size()

	_o._process(0.0)
	_o._process(0.0)

	assert_int(_kern.geprueft.size()).is_equal(pruefungen)


func test_ac17_prognose_zeile_ohne_lieferung_zeigt_wird_gerechnet() -> void:
	# Die Prognose wartet außerhalb von Live (Prognose, Edge Cases); ohne Lieferung steht ab 150 ms „wird gerechnet“.
	var zeile: PrognoseZeile = PrognoseZeile.new(PrognoseZeile.Werte.aus_text(PROGNOSE_WERTE_JSON))

	assert_str(zeile.inhalt(null, ZEIT_RECHNET_MS).text).is_equal("wird gerechnet")


func test_ac17_nicht_live_setzt_keine_eingabesperre_neue_welt_und_ersetzen_bleiben_frei() -> void:
	_o._process(0.0)
	_kern.live = false
	_o._process(0.0)

	assert_int(_o.eingabe_sperre().wirksam()).is_equal(EingabeSperre.Grund.KEINE)
	_o.spielstand_aus_kontor()
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	var sheet: Sheet = _o.stapel().oben()
	for art: StringName in [Bestaetigungsstreifen.ART_NEUE_WELT, Bestaetigungsstreifen.ART_ERSETZEN]:
		var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
		st.art = art
		_o.streifen_oeffnen(st)
		assert_int(st.knopf()).is_equal(KommandoWeg.Knopf.FREI)
		st.abbrechen()
	assert_object(_o.stapel().oben()).is_same(sheet)


# --- Brennpunkte AC-26 (Anzeige-Teil): lesbar, „Maßnahme bestätigen“ gesperrt, kein Kommando ------------------------

@warning_ignore("unused_parameter")
func test_bm_ac26_brennpunkt_sheet_lesbar_bestaetigen_gesperrt_ohne_kommando(zustand: String,
		test_parameters: Array = [["nachholen"], ["pausiert"], ["laden"]]) -> void:
	_kern.zustand = StringName(zustand)
	var weg: KommandoWeg = _sheet_mit_wahl(Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM)

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_int(weg.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	assert_str(weg.knopf_text()).is_equal("Netz holt auf")
	assert_object(weg.bestaetigen(0)).is_null()
	assert_str(weg.senden(weg.gewaehltes_kommando(), 0).grund).is_equal(KernZustand.GRUND_NICHT_LIVE)
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_bm_ac26_brennpunktliste_bleibt_im_nachholen_lesbar() -> void:
	_kern.zustand = KernZustand.NACHHOLEN
	_ls.brennpunkte_gesetzt = [false, false]
	_o._process(0.0)

	_o.leiste().brennpunkte_getippt.emit()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKTLISTE)
	assert_int(_o.eingabe_sperre().wirksam()).is_equal(EingabeSperre.Grund.KEINE)


func test_bm_ac26_zeitraffer_sperrt_bestaetigen_ohne_kommando() -> void:
	var weg: KommandoWeg = _sheet_mit_wahl(Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM)

	_o.eingabe_sperre().setzen(EingabeSperre.Grund.LAUF, true)

	assert_int(weg.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	assert_object(weg.bestaetigen(0)).is_null()
	assert_int(_kern.gesendet.size()).is_equal(0)


# --- Brennpunkte AC-8 (Anzeige-Teil): genau der Grund des besitzenden Systems -------------------------------------

func test_bm_ac8_pruefung_zeigt_genau_die_gruende_der_fachsysteme() -> void:
	var journal: EoFakeKernJournal = EoFakeKernJournal.new()
	journal.pruef_gruende[&"schiffszahl_setzen"] = &"zu_wenig_schiffe"
	journal.pruef_gruende[&"takt_setzen"] = &"takt_unveraendert"
	_o = _szene(journal)
	_o._process(0.0)
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM)
	var weg: KommandoWeg = _o.kommando_weg(_o.stapel().oben())

	weg.oeffnen(_o.snapshot().snapshot_id, _massnahmen())

	assert_str(weg.feld_text(FELD_TAKT)).is_equal(TEXTE[&"takt_unveraendert"])
	assert_str(weg.feld_text(FELD_SCHIFFE)).is_equal(TEXTE[&"zu_wenig_schiffe"])


@warning_ignore("unused_parameter")
func test_bm_ac8_ablehnung_beim_bestaetigen_zeigt_genau_den_grund(feld: int, grund: String,
		test_parameters: Array = [[1, "zu_wenig_schiffe"], [0, "takt_unveraendert"]]) -> void:
	var weg: KommandoWeg = _sheet_mit_wahl(Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM, feld)
	var ablehnung: PruefErgebnis = PruefErgebnis.new()
	ablehnung.grund = StringName(grund)
	_kern.antwort_senden = ablehnung

	weg.bestaetigen(0)

	assert_str(weg.knopf_text()).is_equal(TEXTE[StringName(grund)])


# --- AC-28: neuer Besuch schließt den Stapel und verwirft die Wahl ohne Kommando -----------------------------------

func test_ac28_neuer_besuch_schliesst_stapel_ohne_kommando_und_folge_oeffnet_ohne_wahl() -> void:
	var weg: KommandoWeg = _sheet_mit_wahl(Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM)
	_o.eingabe_sperre().setzen(EingabeSperre.Grund.LAUF, true)

	_o.neuer_besuch()

	assert_bool(_o.stapel().leer()).is_true()
	assert_int(weg.wahl()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_int(_kern.gesendet.size()).is_equal(0)
	_o.eingabe_sperre().setzen(EingabeSperre.Grund.LAUF, false)
	_o.brennpunkt_sheet_oeffnen(BRENNPUNKT_ROTTERDAM)
	assert_int(_o.kommando_weg(_o.stapel().oben()).wahl()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_int(_kern.gesendet.size()).is_equal(0)


# --- Nachzug Story 005 (Regel 11): während des Wartens wirken Griff, Zurück und Karte nicht ------------------------

func test_regel11_waehrend_des_wartens_wirken_griff_und_kartentreffer_nicht() -> void:
	var journal: EoFakeKernJournal = EoFakeKernJournal.new()
	journal.verzug_ms = JOURNAL_VERZUG_MS
	_o = _szene(journal)
	var weg: KommandoWeg = _sheet_mit_wahl(Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM)
	weg.bestaetigen(0)
	assert_bool(_o.eingabe_frei()).is_false()

	_o.schliessen()
	_o.systemgeste_zurueck()
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	journal.zeit(JOURNAL_VERZUG_MS)
	assert_bool(_o.eingabe_frei()).is_true()
	_o.schliessen()
	assert_bool(_o.stapel().leer()).is_true()


func test_regel11_oberflaeche_reicht_die_zeit_an_den_weg_fuer_wird_gesichert() -> void:
	var journal: EoFakeKernJournal = EoFakeKernJournal.new()
	journal.verzug_ms = JOURNAL_VERZUG_MS
	_o = _szene(journal)
	var weg: KommandoWeg = _sheet_mit_wahl(Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM)
	weg.bestaetigen(0)

	_uhr_ms = 150
	_o._process(0.0)

	assert_int(weg.knopf()).is_equal(KommandoWeg.Knopf.SICHERN)
	assert_str(weg.knopf_text()).is_equal("Wird gesichert")


func test_weg_wird_geloest_wenn_das_sheet_den_stapel_verlaesst() -> void:
	var weg: KommandoWeg = _sheet_mit_wahl(Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM)
	var sheet: Sheet = _o.stapel().oben()

	_o.schliessen()

	assert_object(_o.kommando_weg(sheet)).is_null()
	assert_int(weg.wahl()).is_equal(FELD_TAKT)


# --- Einhängen Story 009 (Regel 5): Streifen bricht ohne Kauf ab, meldet Höhe, Folge wirkt --------------------------

@warning_ignore("unused_parameter")
func test_regel5_griff_treffer_und_zurueck_brechen_den_streifen_ohne_kauf_ab(ausloeser: String,
		test_parameters: Array = [["griff"], ["treffer"], ["zurueck"]]) -> void:
	_o._process(0.0)
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	if ausloeser == "zurueck":
		_o.ebene_aufsetzen(Sheet.new(Oberflaeche.KREDIT))
	var sheet: Sheet = _o.stapel().oben()
	var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
	st.art = Bestaetigungsstreifen.ART_LINIE_AUFLOESEN
	st.kommando = _kommando(Bestaetigungsstreifen.ART_LINIE_AUFLOESEN, {"linie": "Nord"})
	_o.streifen_oeffnen(st)
	assert_bool(sheet.streifen_aktiv()).is_true()

	match ausloeser:
		"griff":
			_o.schliessen()
		"treffer":
			_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM)
		"zurueck":
			_o.zurueck()

	assert_object(sheet.streifen).is_null()
	assert_str(sheet.unterablauf).is_equal(Sheet.UNTERABLAUF_KEINER)
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_regel20_streifen_meldet_seine_hoehe_als_oberkante() -> void:
	_o._process(0.0)
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	var rufe_vorher: int = _karte.rufe.size()
	var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
	st.art = Bestaetigungsstreifen.ART_LINIE_AUFLOESEN

	_o.streifen_oeffnen(st)

	assert_int(_karte.rufe.size()).is_greater(rufe_vorher)
	assert_that(_karte.rufe.back()[0]).is_equal(EoFakeKarte.RUF_SHEET_OBERKANTE)


func test_z1_angenommenes_aufloesen_schliesst_stapel_und_beendet_linienfilter() -> void:
	_o._process(0.0)
	_karte.melden(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD)
	var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
	st.art = Bestaetigungsstreifen.ART_LINIE_AUFLOESEN
	st.kommando = _kommando(Bestaetigungsstreifen.ART_LINIE_AUFLOESEN, {"linie": "Nord"})
	_o.streifen_oeffnen(st)

	st.ausfuehren(0)

	assert_int(_kern.gesendet.size()).is_equal(1)
	assert_bool(_o.stapel().leer()).is_true()
	assert_bool(_karte.rufe.has([EoFakeKarte.RUF_LINIENFILTER, Bestaetigungsstreifen.LINIENFILTER_ENDE])).is_true()


# --- Wunsch Story 007/008: Katalog neu lesen, ohne die Wahl zu verlieren -----------------------------------------------

func test_snapshot_mit_neuen_kandidaten_prueft_neu_und_behaelt_die_wahl() -> void:
	var weg: KommandoWeg = _sheet_mit_wahl(Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD, FELD_SCHIFFE)
	var neu: Array[Kommando] = [_kommando(&"grundsatz_setzen", {"hafen": "R"})]
	neu.append_array(_massnahmen())
	var pruefungen: int = _kern.geprueft.size()

	weg.snapshot(_o.snapshot().snapshot_id, neu)

	assert_int(_kern.geprueft.size()).is_equal(pruefungen + neu.size())
	assert_int(weg.wahl()).is_equal(FELD_SCHIFFE + 1)
	assert_str(weg.gewaehltes_kommando().art).is_equal("schiffszahl_setzen")
