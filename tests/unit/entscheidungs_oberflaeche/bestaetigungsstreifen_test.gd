## EO Story 009: Bestätigungsstreifen, Nachweis-Hinweis und Folgen nach der Annahme ([Bestaetigungsstreifen], [Sheet];
## GDD Entscheidungs-Oberfläche Regeln 5, 7, 10, 11, AC-13, AC-45; TR-oberflaeche-006, TR-nachweis-017).
extends GdUnitTestSuite

const MasseFixture = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")

## Werte wie `assets/data/darstellung/kommando_weg.json` (kein Datei-I/O im Unit-Test).
const WERTE_JSON: String = """{"sichern_verzug_ms": 100, "sichern_verzug_min_ms": 50, "sichern_verzug_max_ms": 300,
	"texte": {"eo_sichern": "Wird gesichert", "eo_gesetzt": "Maßnahme gesetzt"}}"""
const TOL: float = 0.5
## Eintragshöhe über dem Streifen und Listeneinträge (Regel 7, 48 dp).
const EINTRAG_H: float = 48.0
## Höhe einer Lesezeile (Fixture).
const LESEZEILE_H: float = 20.0
const KOPF_LESEZEILEN: float = 36.0
const ZEILE_H: float = 60.0
## Beginn des verdrängten Fensters: Dienstag 06:00 in Spielsekunden ab Montag 00:00 (Fixture).
const DIENSTAG_0600_S: int = 108000
const S_JE_TAG: int = 86400
const S_JE_STUNDE: int = 3600
const WOCHENTAGE: Array[String] = ["Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag", "Sonntag"]
## Satz des Nachweises (Wortlaut `nachweis.hinweis_verdraengt`).
const HINWEIS_MUSTER: String = "Damit bleibt der Nachweis ab %s ohne Ergebnis."
const HINWEIS_DIENSTAG: String = "Damit bleibt der Nachweis ab Dienstag 06:00 ohne Ergebnis."
const HAFEN_ROTTERDAM: int = 2
const LINIE_NORD: int = 3
const SCHIFFE: int = 4
const SCHIFFE_MIN: int = 1
const SCHIFFE_MAX: int = 12
const GRUND_KASSE: StringName = &"kasse_reicht_nicht"
const GRUND_RAHMEN: StringName = &"kein_kreditrahmen"
const GRUND_TEXTE: Dictionary = {
	&"kasse_reicht_nicht": "Die Kasse reicht dafür nicht.",
	&"kein_kreditrahmen": "Kein freier Kreditrahmen.",
}
const JETZT_MS: int = 1000

var _masse: OberflaecheMasse
var _bild: Dictionary
var _kf_oben: float
var _kern: EoFakeKern
var _ls: EoFakeLs
var _karte: EoFakeKarte
var _weg: KommandoWeg
var _stapel: SheetStapel


func before_test() -> void:
	_masse = MasseFixture.masse()
	_bild = MasseFixture.REF
	_kf_oben = MasseFixture.kf_oben(_bild)
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_weg = KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(WERTE_JSON), null, _grund_text)
	_stapel = SheetStapel.new(_masse, _bild, _kf_oben)


func _grund_text(grund: StringName) -> String:
	return GRUND_TEXTE.get(grund, String(grund))


func _zeit_text(beginn_s: int) -> String:
	var tag: int = (beginn_s / S_JE_TAG) % WOCHENTAGE.size()
	var stunde: int = (beginn_s % S_JE_TAG) / S_JE_STUNDE
	var minute: int = (beginn_s % S_JE_STUNDE) / 60
	return "%s %02d:%02d" % [WOCHENTAGE[tag], stunde, minute]


func _hinweis_zu(beginn_s: int) -> String:
	return HINWEIS_MUSTER % _zeit_text(beginn_s)


func _kommando(art: StringName, nutzdaten: Dictionary = {}) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = 1
	k.art = art
	k.nutzdaten = nutzdaten
	return k


func _abgelehnt(grund: StringName) -> PruefErgebnis:
	var e: PruefErgebnis = PruefErgebnis.new()
	e.angenommen = false
	e.grund = grund
	return e


func _huelle(art: StringName, eintraege: int, felder: int = 0, knoepfe: int = 0, reiter: int = 0) -> Sheet:
	var s: Sheet = Sheet.new(art, PackedInt64Array([HAFEN_ROTTERDAM]))
	s.kopf_lesezeilen = PackedFloat64Array([KOPF_LESEZEILEN])
	s.n_felder = felder
	s.zeile_h = ZEILE_H
	s.mit_knopfzeile = knoepfe > 0
	s.knoepfe = knoepfe
	for i: int in eintraege:
		s.liste_eintraege.append(EINTRAG_H)
	s.reiter = reiter
	s.reiter_h = EINTRAG_H if reiter > 0 else 0.0
	return s


func _kaikauf_streifen() -> Bestaetigungsstreifen:
	var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
	st.art = &"kai_kaufen"
	st.kommando = _kommando(&"kai_kaufen", {"hafen": HAFEN_ROTTERDAM})
	st.zeilen = PackedStringArray(["Preis 2,0 Mio.", "Kasse danach 3,1 Mio."])
	st.schluss_zeile = "nicht rückbaubar"
	st.nachweis_hinweis = Bestaetigungsstreifen.nachweis_zeile(_ls, _hinweis_zu)
	st.lesezeile_h = LESEZEILE_H
	st.eintrag_text = "Hafen: Rotterdam · ändern ›"
	st.eintrag_h = EINTRAG_H
	st.ausfuehren_text = "Kaufen"
	st.abbrechen_text = "Abbrechen"
	st.hoehe_gemeldet = _oberkante_melden
	return st


func _aufloesen_streifen() -> Bestaetigungsstreifen:
	var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
	st.art = Bestaetigungsstreifen.ART_LINIE_AUFLOESEN
	st.kommando = _kommando(Bestaetigungsstreifen.ART_LINIE_AUFLOESEN, {"linie": LINIE_NORD})
	st.zeilen = PackedStringArray(["Linie Nord auflösen"])
	st.schluss_zeile = "nicht rückbaubar"
	st.lesezeile_h = LESEZEILE_H
	st.ausfuehren_text = "Auflösen"
	st.hoehe_gemeldet = _oberkante_melden
	return st


# Wie die Wurzel: Oberkante an die Karte (Regel 20).
func _oberkante_melden() -> void:
	_karte.sheet_oberkante(_stapel.oberkante())


func _schliessen() -> void:
	_stapel.schliessen()
	_oberkante_melden()


func _zurueck() -> void:
	_stapel.zurueck()
	_oberkante_melden()


func _oberkanten() -> Array[float]:
	var aus: Array[float] = []
	for r: Array in _karte.rufe:
		if r[0] == EoFakeKarte.RUF_SHEET_OBERKANTE:
			aus.append(float(r[1]))
	return aus


func _elemente(s: Sheet, name: StringName) -> Array[Dictionary]:
	var aus: Array[Dictionary] = []
	for e: Dictionary in s.bedienelemente(_masse, _bild, _kf_oben):
		if e["name"] == name:
			aus.append(e)
	return aus


# --- AC-13 -----------------------------------------------------------------------------------------------------------

func test_ac13_kaikauf_streifen_ersetzt_liste_mit_eintrag_unter_daumen_oben_und_stapel_bleibt_2() -> void:
	_ls.verdraengt_s = DIENSTAG_0600_S
	var hafen: Sheet = _huelle(Oberflaeche.HAFEN, 5)
	var investieren: Sheet = _huelle(Oberflaeche.INVESTIEREN, 6)
	_stapel.oeffnen(hafen)
	_stapel.aufsetzen(investieren)
	var st: Bestaetigungsstreifen = _kaikauf_streifen()

	st.oeffnen(investieren, _weg)

	assert_int(_stapel.tiefe()).is_equal(2)
	assert_object(_stapel.oben()).is_same(investieren)
	assert_bool(investieren.streifen_aktiv()).is_true()
	assert_str(investieren.unterablauf).is_equal(Sheet.UNTERABLAUF_BESTAETIGUNG)
	assert_array(Array(st.text_zeilen())).contains_exactly(
			["Preis 2,0 Mio.", "Kasse danach 3,1 Mio.", HINWEIS_DIENSTAG, "nicht rückbaubar"])
	var eintraege: Array[Dictionary] = _elemente(investieren, Sheet.ELEMENT_EINTRAG)
	assert_int(eintraege.size()).is_equal(1)
	var r: Rect2 = eintraege[0]["rect"]
	assert_float(r.position.y).is_equal_approx(investieren.daumen_oben(_masse, _bild), TOL)
	assert_float(r.size.y).is_equal_approx(EINTRAG_H, TOL)
	assert_float(investieren.liste_min()).is_equal_approx(EINTRAG_H, TOL)
	assert_int(_elemente(investieren, Sheet.ELEMENT_KNOPF).size()).is_equal(2)
	assert_int(_elemente(investieren, Sheet.ELEMENT_FELD).size()).is_equal(0)


func test_ac13_abbrechen_schliesst_nur_den_streifen() -> void:
	var hafen: Sheet = _huelle(Oberflaeche.HAFEN, 5)
	var investieren: Sheet = _huelle(Oberflaeche.INVESTIEREN, 6)
	_stapel.oeffnen(hafen)
	_stapel.aufsetzen(investieren)
	var st: Bestaetigungsstreifen = _kaikauf_streifen()
	st.oeffnen(investieren, _weg)

	assert_bool(st.abbrechen()).is_true()

	assert_bool(investieren.streifen_aktiv()).is_false()
	assert_str(investieren.unterablauf).is_equal(Sheet.UNTERABLAUF_KEINER)
	assert_int(investieren.liste_eintraege.size()).is_equal(6)
	assert_int(_stapel.tiefe()).is_equal(2)
	assert_object(_stapel.oben()).is_same(investieren)
	assert_array(_kern.gesendet).is_empty()


func test_ac13_aufloesen_ersetzt_felder_und_liste_und_verwirft_schiffszahl() -> void:
	var linie: Sheet = _huelle(Oberflaeche.LINIE, 3, 2, 1)
	_stapel.oeffnen(linie)
	_weg.oeffnen(1, [_kommando(&"takt_setzen")])
	_weg.zaehler_einrichten(SCHIFFE, SCHIFFE_MIN, SCHIFFE_MAX,
			func(ziel: int) -> Kommando: return _kommando(&"schiffszahl_setzen", {"ziel": ziel}))
	_weg.zaehler_tippen(1)
	_weg.zaehler_tippen(1)
	assert_int(_weg.wahl()).is_equal(KommandoWeg.WAHL_ZAEHLER)
	var st: Bestaetigungsstreifen = _aufloesen_streifen()

	st.oeffnen(linie, _weg)

	assert_int(_weg.wahl()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_int(_weg.zaehler_ziel()).is_equal(SCHIFFE)
	assert_int(_elemente(linie, Sheet.ELEMENT_FELD).size()).is_equal(0)
	assert_int(_elemente(linie, Sheet.ELEMENT_EINTRAG).size()).is_equal(0)
	st.abbrechen()
	assert_int(linie.n_felder).is_equal(2)
	assert_int(_weg.wahl()).is_equal(KommandoWeg.KEINE_WAHL)


func test_ac13_aufloesen_ausfuehren_ist_umriss_ohne_zinnober_kauf_ist_primaer() -> void:
	assert_int(_aufloesen_streifen().stil()).is_equal(Bestaetigungsstreifen.Stil.UMRISS)
	assert_int(_kaikauf_streifen().stil()).is_equal(Bestaetigungsstreifen.Stil.PRIMAER)


func test_ac13_feldwahl_wird_beim_oeffnen_verworfen() -> void:
	var linie: Sheet = _huelle(Oberflaeche.LINIE, 3, 2, 1)
	_weg.oeffnen(1, [_kommando(&"takt_setzen"), _kommando(&"takt_setzen")])
	_weg.tippen(1)

	_aufloesen_streifen().oeffnen(linie, _weg)

	assert_int(_weg.wahl()).is_equal(KommandoWeg.KEINE_WAHL)


func test_ac13_kauf_abgelehnt_streifen_bleibt_offen_knopf_gesperrt_mit_grund() -> void:
	var investieren: Sheet = _huelle(Oberflaeche.INVESTIEREN, 6)
	_stapel.oeffnen(investieren)
	var st: Bestaetigungsstreifen = _kaikauf_streifen()
	st.oeffnen(investieren, _weg)
	_kern.antwort_senden = _abgelehnt(GRUND_KASSE)

	st.ausfuehren(JETZT_MS)

	assert_bool(investieren.streifen_aktiv()).is_true()
	assert_int(st.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	assert_str(st.grund()).is_equal("Die Kasse reicht dafür nicht.")


func test_ac13_kauf_angenommen_schliesst_streifen_sheet_bleibt() -> void:
	var hafen: Sheet = _huelle(Oberflaeche.HAFEN, 5)
	var investieren: Sheet = _huelle(Oberflaeche.INVESTIEREN, 6)
	_stapel.oeffnen(hafen)
	_stapel.aufsetzen(investieren)
	var st: Bestaetigungsstreifen = _kaikauf_streifen()
	var folgen: Array[int] = []
	st.beendet.connect(func(f: Bestaetigungsstreifen.Folge) -> void: folgen.append(f))
	st.oeffnen(investieren, _weg)

	st.ausfuehren(JETZT_MS)

	assert_array(folgen).contains_exactly([Bestaetigungsstreifen.Folge.STREIFEN_ZU])
	assert_bool(investieren.streifen_aktiv()).is_false()
	assert_int(_stapel.tiefe()).is_equal(2)


# --- AC-45 -----------------------------------------------------------------------------------------------------------

func test_ac45_z1_aufloesen_angenommen_schliesst_stapel_und_beendet_linienfilter() -> void:
	var linie: Sheet = _huelle(Oberflaeche.LINIE, 3, 2, 1)
	_stapel.oeffnen(linie)
	var st: Bestaetigungsstreifen = _aufloesen_streifen()
	st.beendet.connect(func(f: Bestaetigungsstreifen.Folge) -> void:
		Bestaetigungsstreifen.folge_anwenden(f, _schliessen, _zurueck, _karte))
	st.oeffnen(linie, _weg)

	st.ausfuehren(JETZT_MS)

	assert_int(_kern.gesendet.size()).is_equal(1)
	assert_bool(_stapel.leer()).is_true()
	assert_array(_karte.rufe).contains([[EoFakeKarte.RUF_LINIENFILTER, Bestaetigungsstreifen.LINIENFILTER_ENDE]])
	var oberkanten: Array[float] = _oberkanten()
	assert_float(oberkanten[oberkanten.size() - 1]).is_equal_approx(float(_bild["h"]), TOL)


func test_ac45_kz1_kredit_aus_kontor_angenommen_kontor_offen() -> void:
	var kontor: Sheet = _huelle(Oberflaeche.KONTOR, 9)
	var kredit: Sheet = _huelle(Oberflaeche.KREDIT, 0, 1, 1)
	_stapel.oeffnen(kontor)
	_stapel.aufsetzen(kredit)
	_weg.oeffnen(1, [_kommando(Bestaetigungsstreifen.ART_KREDIT_AUFNEHMEN)])
	_weg.angenommen.connect(func(k: Kommando, _e: PruefErgebnis) -> void:
		Bestaetigungsstreifen.folge_anwenden(Bestaetigungsstreifen.folge_zu(k.art, false), _schliessen, _zurueck, _karte))
	_weg.tippen(0)

	_weg.bestaetigen(JETZT_MS)

	assert_int(_stapel.tiefe()).is_equal(1)
	assert_object(_stapel.oben()).is_same(kontor)


func test_ac45_kz2_ohne_kreditrahmen_alle_chips_gesperrt_grund_und_kontor_eintrag_bedienbar() -> void:
	var kontor: Sheet = _huelle(Oberflaeche.KONTOR, 9)
	_stapel.oeffnen(kontor)
	assert_bool(_elemente(kontor, Sheet.ELEMENT_EINTRAG).is_empty()).is_false()
	_kern.antwort_pruefen = _abgelehnt(GRUND_RAHMEN)
	var kredit: Sheet = _huelle(Oberflaeche.KREDIT, 0, 1, 1)
	_stapel.aufsetzen(kredit)

	var chips: Array[Kommando] = []
	for i: int in 4:
		chips.append(_kommando(Bestaetigungsstreifen.ART_KREDIT_AUFNEHMEN, {"stufe": i}))
	_weg.oeffnen(1, chips)

	for i: int in 4:
		assert_bool(_weg.feld_gesperrt(i)).is_true()
		assert_str(_weg.feld_text(i)).is_equal("Kein freier Kreditrahmen.")
	assert_bool(_weg.tippen(0)).is_false()
	assert_int(_stapel.tiefe()).is_equal(2)


func test_ac45_kz3_reiterwechsel_verwirft_wahl_und_daumen_oben_bleibt() -> void:
	var grundsaetze: Sheet = _huelle(Oberflaeche.GRUNDSAETZE, 0, 1, 1, 2)
	_weg.oeffnen(1, [_kommando(&"grundsatz_setzen")])
	_weg.tippen(0)
	var vorher: float = grundsaetze.daumen_oben(_masse, _bild)

	Bestaetigungsstreifen.reiter_wechseln(grundsaetze, _weg, 1)

	assert_int(_weg.wahl()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_int(grundsaetze.reiter_aktiv).is_equal(1)
	assert_float(grundsaetze.daumen_oben(_masse, _bild)).is_equal_approx(vorher, TOL)


func test_ac45_kz4_bogen_der_folge_am_griff_wie_weiter() -> void:
	assert_str(Bestaetigungsstreifen.nach_bogen(2)).is_equal(Oberflaeche.BRENNPUNKTLISTE)
	assert_str(Bestaetigungsstreifen.nach_bogen(0)).is_equal(Oberflaeche.KEINE)


# --- TR-nachweis-017 -------------------------------------------------------------------------------------------------

func test_tr_nachweis_017_hinweis_im_kopf_bei_wahl_und_im_streifen_ohne_extra_tipp() -> void:
	_ls.verdraengt_s = DIENSTAG_0600_S
	var zeile: String = Bestaetigungsstreifen.nachweis_zeile(_ls, _hinweis_zu)
	var bp: Sheet = _huelle(Oberflaeche.BRENNPUNKT, 1, 3, 1)
	_weg.oeffnen(1, [_kommando(&"takt_setzen"), _kommando(&"takt_setzen"), _kommando(&"takt_setzen")])
	assert_str(Bestaetigungsstreifen.kopf_hinweis(_weg, zeile)).is_empty()
	_weg.tippen(0)

	bp.kopf_hinweis_setzen(Bestaetigungsstreifen.kopf_hinweis(_weg, zeile), LESEZEILE_H)

	assert_str(bp.kopf_hinweis).is_equal(HINWEIS_DIENSTAG)
	var zeilen: PackedFloat64Array = bp.kopf_zeilen()
	assert_int(zeilen.size()).is_equal(2)
	assert_float(zeilen[zeilen.size() - 1]).is_equal_approx(LESEZEILE_H, TOL)
	assert_int(_weg.knopf()).is_equal(KommandoWeg.Knopf.FREI)

	var investieren: Sheet = _huelle(Oberflaeche.INVESTIEREN, 6)
	var weg_kauf: KommandoWeg = KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(WERTE_JSON), null, _grund_text)
	var st: Bestaetigungsstreifen = _kaikauf_streifen()
	st.oeffnen(investieren, weg_kauf)
	assert_bool(Array(st.text_zeilen()).has(HINWEIS_DIENSTAG)).is_true()
	assert_str(st.text_zeilen()[st.text_zeilen().size() - 1]).is_equal("nicht rückbaubar")
	assert_int(investieren.kopf_zeilen().size()).is_equal(1 + st.text_zeilen().size())
	assert_int(st.knopf()).is_equal(KommandoWeg.Knopf.FREI)
	st.ausfuehren(JETZT_MS)
	assert_int(_kern.gesendet.size()).is_equal(1)


func test_tr_nachweis_017_ohne_eintrag_in_lesesicht_fehlt_die_zeile() -> void:
	_ls.verdraengt_s = -1
	var zeile: String = Bestaetigungsstreifen.nachweis_zeile(_ls, _hinweis_zu)
	_weg.oeffnen(1, [_kommando(&"takt_setzen")])
	_weg.tippen(0)
	var bp: Sheet = _huelle(Oberflaeche.BRENNPUNKT, 1, 1, 1)

	bp.kopf_hinweis_setzen(Bestaetigungsstreifen.kopf_hinweis(_weg, zeile), LESEZEILE_H)

	assert_str(zeile).is_empty()
	assert_int(bp.kopf_zeilen().size()).is_equal(1)
	var st: Bestaetigungsstreifen = _kaikauf_streifen()
	assert_array(Array(st.text_zeilen())).not_contains([HINWEIS_DIENSTAG])
	assert_int(st.text_zeilen().size()).is_equal(3)


# --- TR-oberflaeche-006 ----------------------------------------------------------------------------------------------

func test_tr_oberflaeche_006_streifen_auf_und_zu_meldet_sheet_oben_an_die_karte() -> void:
	var hafen: Sheet = _huelle(Oberflaeche.HAFEN, 5)
	var investieren: Sheet = _huelle(Oberflaeche.INVESTIEREN, 1)
	_stapel.oeffnen(hafen)
	_stapel.aufsetzen(investieren)
	var vorher: float = _stapel.oberkante()
	var st: Bestaetigungsstreifen = _kaikauf_streifen()

	st.oeffnen(investieren, _weg)
	var mit_streifen: float = _stapel.oberkante()
	st.abbrechen()

	assert_bool(absf(mit_streifen - vorher) > TOL).is_true()
	assert_array(_oberkanten()).contains_exactly([mit_streifen, vorher])
	assert_int(_stapel.tiefe()).is_equal(2)


# Review 2026-12-22: „Ausführen“ folgt Kernzustand und Eingabesperre wie jeder Primärknopf (Regeln 11 und 12)


func _streifen_offen(kommando: Kommando, sperre: EingabeSperre = null) -> Bestaetigungsstreifen:
	_weg = KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(WERTE_JSON), sperre, _grund_text)
	var sheet: Sheet = _huelle(&"investieren", 1)
	_stapel.oeffnen(sheet)
	var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
	st.kommando = kommando
	st.ausfuehren_text = "Kaufen"
	st.oeffnen(sheet, _weg)
	return st


func test_streifen_ausserhalb_von_live_gesperrt_mit_text_und_sendet_nicht() -> void:
	var st: Bestaetigungsstreifen = _streifen_offen(_kommando(&"kai_kaufen"))
	var gemeldet: Array[int] = [0]
	st.geaendert.connect(func() -> void: gemeldet[0] += 1)
	# Investitionen AC-36 nennt beide Zustände.
	for zustand: StringName in [KernZustand.NACHHOLEN, KernZustand.PAUSIERT]:
		gemeldet[0] = 0
		_weg.kern_zustand_setzen(zustand)
		assert_int(st.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
		assert_str(st.knopf_text()).is_equal(String(KommandoWeg.GRUND_NICHT_LIVE))
		assert_int(gemeldet[0]).is_equal(1)
		assert_object(st.ausfuehren(JETZT_MS)).is_null()
		assert_int(_kern.gesendet.size()).is_equal(0)
		_weg.kern_zustand_setzen(KernZustand.LIVE)
		assert_int(st.knopf()).is_equal(KommandoWeg.Knopf.FREI)
		assert_str(st.knopf_text()).is_equal("Kaufen")


func test_streifen_unter_eingabesperre_gesperrt_und_sendet_nicht() -> void:
	var sperre: EingabeSperre = auto_free(EingabeSperre.new())
	var st: Bestaetigungsstreifen = _streifen_offen(_kommando(&"kai_kaufen"), sperre)
	sperre.setzen(EingabeSperre.Grund.JOURNAL, true)
	assert_int(st.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	assert_object(st.ausfuehren(JETZT_MS)).is_null()
	assert_int(_kern.gesendet.size()).is_equal(0)
	sperre.setzen(EingabeSperre.Grund.JOURNAL, false)
	assert_int(st.knopf()).is_equal(KommandoWeg.Knopf.FREI)


func test_streifen_ohne_kernkommando_bleibt_ausserhalb_von_live_frei() -> void:
	var st: Bestaetigungsstreifen = _streifen_offen(null)
	_weg.kern_zustand_setzen(KernZustand.NACHHOLEN)
	assert_int(st.knopf()).is_equal(KommandoWeg.Knopf.FREI)
	assert_str(st.knopf_text()).is_equal("Kaufen")


func test_streifen_text_wechselt_beim_warten_zu_wird_gesichert() -> void:
	_kern.antwort_senden = PruefErgebnis.new()
	_kern.antwort_senden.offen = true
	var st: Bestaetigungsstreifen = _streifen_offen(_kommando(&"kai_kaufen"))
	st.ausfuehren(JETZT_MS)
	assert_str(st.knopf_text()).is_equal("Kaufen")
	_weg.aktualisieren(JETZT_MS + 100)
	assert_str(st.knopf_text()).is_equal("Wird gesichert")
