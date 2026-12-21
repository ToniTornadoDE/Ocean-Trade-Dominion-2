## EO Story 008: Brennpunktliste und Sonderlagen im Brennpunkt-Sheet ([EoBrennpunktliste], [BrennpunktSheet]; GDD
## Entscheidungs-Oberfläche Regel 8, Edge Cases, AC-27, AC-43; Brennpunkte und Maßnahmen AC-34, AC-36;
## TR-oberflaeche-002, TR-brennpunkte-009).
extends GdUnitTestSuite

## `FAKE_LS` mit der Liste von Brennpunkte und Maßnahmen: jeder Snapshot kopiert den gesetzten Stand.
class FakeLsListe extends EoFakeLs:
	## Snapshot mit Kopie der Liste.
	class ListenSnapshot extends EoFakeLs.FakeSnapshot:
		var liste: BrennpunktListe = null

	## Gemeldete Brennpunkte in der Reihenfolge der Lesesicht.
	var eintraege: Array[Brennpunkt] = []
	## Zahl aller erkannten Brennpunkte.
	var gesamt: int = 0

	## Quelle für Liste und Sheet: liest nur aus [param s].
	static func liste_lesen(s: Snapshot) -> BrennpunktListe:
		return (s as ListenSnapshot).liste

	func snapshot() -> Snapshot:
		aufrufe += 1
		var s: ListenSnapshot = ListenSnapshot.new()
		s.snapshot_id = aufrufe
		var l: BrennpunktListe = BrennpunktListe.new()
		l.eintraege.assign(eintraege)
		l.gesamt = gesamt
		s.liste = l
		return s


## Werte wie `assets/data/darstellung/kommando_weg.json` (kein Datei-I/O im Unit-Test).
const WEG_JSON: String = """{"sichern_verzug_ms": 100, "sichern_verzug_min_ms": 50, "sichern_verzug_max_ms": 300,
	"texte": {"eo_sichern": "Wird gesichert", "eo_gesetzt": "Maßnahme gesetzt"}}"""
## Werte wie `assets/data/darstellung/prognose_zeile.json` (Auszug).
const ZEILE_JSON: String = """{"zeile_h": 60, "zeile_zuwachs": 20, "rechnet_ab_ms": 150, "texte": {"prognose.stufe.plus": "Plus", "prognose.stufe.minus": "Minus", "prognose.stufe.klein": "klein", "prognose.stufe.mittel": "mittel", "prognose.stufe.gross": "groß", "prognose.stufe.kaum": "kaum Wirkung", "prognose.trenner": " · ", "prognose.vorlaeufig": "vorläufig", "prognose.wird_gerechnet": "wird gerechnet", "prognose.keine": "keine Prognose"}}"""
## Texte von Brennpunkte und Maßnahmen und Sätze des Kerns (Fixture).
const TEXTE: Dictionary = {
	&"bm_geloest": "Hier klemmt nichts mehr.",
	&"bm_alles_bearbeitet": "Alles bearbeitet. Das Netz läuft.",
	&"bm_weitere": "und {n} weitere",
	&"nicht_gesichert": "Nicht gesichert. Versuch es noch einmal.",
}
## N der Maßnahmen-Felder (`massnahmen_je_brennpunkt`).
const N: int = 3
## Hafen R und Linien der Fixtures.
const HAFEN_R: int = 7
const HAFEN_S: int = 9
const LINIE_SUED: int = 2
const SCHWERE: int = 1000
## Feldindizes der Maßnahmen von `BM_R`.
const FELD_TAKT: int = 0
const FELD_SCHIFFE: int = 1
## Zeitpunkte in ms (AC-36): Sicherung schnell und langsam, Antwort der Prognose, Schwelle „wird gerechnet“.
const SICHERN_SCHNELL_MS: int = 50
const SICHERN_LANGSAM_MS: int = 300
const SICHERN_VERZUG_MS: int = 100
const PROGNOSE_MS: int = 200
const RECHNET_AB_MS: int = 150

var _ls: FakeLsListe
var _kern: EoFakeKernJournal
var _stufen: EoFakePrognose
var _karte: EoFakeKarte
var _sheet: BrennpunktSheet
var _liste: EoBrennpunktliste


func before_test() -> void:
	_ls = FakeLsListe.new()
	_kern = EoFakeKernJournal.new()
	_stufen = EoFakePrognose.new()
	_karte = auto_free(EoFakeKarte.new())
	var weg: KommandoWeg = KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(WEG_JSON), null, _text)
	var steuerung: PrognoseSteuerung = PrognoseSteuerung.new(_stufen, N)
	var zeile: PrognoseZeile = PrognoseZeile.new(PrognoseZeile.Werte.aus_text(ZEILE_JSON))
	_sheet = BrennpunktSheet.new(weg, steuerung, zeile, FakeLsListe.liste_lesen, _text)
	_liste = EoBrennpunktliste.new(FakeLsListe.liste_lesen, _text)


func _text(schluessel: StringName) -> String:
	return TEXTE.get(schluessel, String(schluessel))


func _bm_r() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.ENGPASS, HAFEN_R, 0, SCHWERE, [] as Array[StringName])


func _bm_s() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, HAFEN_S, LINIE_SUED, SCHWERE, [] as Array[StringName])


func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = 1
	k.art = art
	k.nutzdaten = nutzdaten
	return k


## Die drei Maßnahmen von `BM_R` (Fixture).
func _massnahmen() -> Array[Kommando]:
	return [
		_kommando(&"takt_setzen", {"linie": "Süd", "takt_s": 43200}),
		_kommando(&"schiffszahl_setzen", {"linie": "Süd", "ziel": 5}),
		_kommando(&"grundsatz_setzen", {"hafen": "R", "grundsatz": "kurz_laden"}),
	]


func _sheet_oeffnen_bm_r() -> void:
	_ls.eintraege = [_bm_r()]
	_ls.gesamt = 1
	_sheet.oeffnen(_ls.snapshot(), _bm_r(), _massnahmen(), 0)


func _haefen(liste: Array[Brennpunkt]) -> Array[int]:
	var aus: Array[int] = []
	for b: Brennpunkt in liste:
		aus.append(b.hafen)
	return aus


# --- AC-27: Brennpunkt verschwindet bei offenem Sheet -------------------------------------------------------------

func test_ac27_brennpunkt_entfernt_zeigt_sonderlage_und_sperrt_alles() -> void:
	_sheet_oeffnen_bm_r()
	_sheet.tippen(FELD_TAKT)
	assert_int(_sheet.knopf()).is_equal(KommandoWeg.Knopf.FREI)
	_ls.eintraege = []
	_ls.gesamt = 0
	_sheet.snapshot(_ls.snapshot(), 10)
	assert_bool(_sheet.offen()).is_true()
	assert_bool(_sheet.geloest()).is_true()
	assert_str(_sheet.hinweis_text()).is_equal("Hier klemmt nichts mehr.")
	for i: int in _sheet.feld_zahl():
		assert_bool(_sheet.feld_gesperrt(i)).is_true()
	assert_bool(_sheet.verweise_gesperrt()).is_true()
	assert_int(_sheet.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	assert_object(_sheet.bestaetigen(20)).is_null()
	assert_bool(_sheet.tippen(FELD_SCHIFFE)).is_false()
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_ac27_lauf_verworfen_und_nicht_angezeigt() -> void:
	_sheet_oeffnen_bm_r()
	var nummer: int = _stufen.anforderungen.size()
	_ls.eintraege = []
	_sheet.snapshot(_ls.snapshot(), 10)
	assert_array(_stufen.verworfen).is_equal([PrognoseSteuerung.ANLASS_SCHLIESSEN])
	var sicht: PrognoseLesesicht = PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_FERTIG, nummer, N)
	assert_str(_sheet.prognose_inhalt(FELD_TAKT, sicht, RECHNET_AB_MS * 2).text).is_empty()
	# Weitere Snapshots und das Schließen verwerfen nicht erneut und fordern nichts an.
	_ls.eintraege = [_bm_r()]
	_sheet.snapshot(_ls.snapshot(), 20)
	_sheet.schliessen()
	assert_int(_stufen.verworfen.size()).is_equal(1)
	assert_int(_stufen.anforderungen.size()).is_equal(nummer)


func test_ac27_karte_erhaelt_kein_ende_des_fokus_bis_zum_schliessen() -> void:
	_sheet_oeffnen_bm_r()
	_ls.eintraege = []
	_sheet.snapshot(_ls.snapshot(), 10)
	_sheet.snapshot(_ls.snapshot(), 20)
	assert_array(_karte.rufe).is_empty()
	assert_bool(_sheet.offen()).is_true()


func test_ac27_anderer_brennpunkt_gleichen_hafens_zaehlt_nicht_als_vorhanden() -> void:
	_sheet_oeffnen_bm_r()
	_ls.eintraege = [Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, HAFEN_R, LINIE_SUED, SCHWERE, [] as Array[StringName])]
	_sheet.snapshot(_ls.snapshot(), 10)
	assert_bool(_sheet.geloest()).is_true()


func test_ac27_brennpunkt_bleibt_keine_sonderlage() -> void:
	_sheet_oeffnen_bm_r()
	_ls.eintraege = [_bm_s(), _bm_r()]
	_sheet.snapshot(_ls.snapshot(), 10)
	assert_bool(_sheet.geloest()).is_false()
	assert_str(_sheet.hinweis_text()).is_empty()
	assert_array(_stufen.verworfen).is_empty()


# --- AC-43 / Brennpunkte AC-34: Übernahme nur bei drei Auslösern ---------------------------------------------------

func test_ac43_neuer_brennpunkt_aendert_offene_liste_nicht() -> void:
	_ls.eintraege = [_bm_r()]
	_ls.gesamt = 1
	_liste.oeffnen(_ls.snapshot())
	_ls.eintraege = [_bm_s(), _bm_r()]
	_ls.gesamt = 2
	_liste.snapshot(_ls.snapshot())
	_liste.snapshot(_ls.snapshot())
	assert_array(_haefen(_liste.eintraege())).is_equal([HAFEN_R])
	assert_int(_liste.uebernommen_aus()).is_equal(1)


func test_ac43_sheet_geschlossen_uebernimmt_in_reihenfolge_der_lesesicht() -> void:
	_ls.eintraege = [_bm_r()]
	_liste.oeffnen(_ls.snapshot())
	_ls.eintraege = [_bm_s(), _bm_r()]
	_liste.snapshot(_ls.snapshot())
	_liste.sheet_geschlossen(_ls.snapshot())
	assert_array(_haefen(_liste.eintraege())).is_equal([HAFEN_S, HAFEN_R])


func test_ac43_neu_oeffnen_uebernimmt() -> void:
	_ls.eintraege = [_bm_r()]
	_liste.oeffnen(_ls.snapshot())
	_liste.schliessen()
	_ls.eintraege = [_bm_r(), _bm_s()]
	_liste.oeffnen(_ls.snapshot())
	assert_array(_haefen(_liste.eintraege())).is_equal([HAFEN_R, HAFEN_S])


func test_ac43_angenommene_massnahme_uebernimmt() -> void:
	_ls.eintraege = [_bm_r()]
	_liste.oeffnen(_ls.snapshot())
	_ls.eintraege = [_bm_s(), _bm_r()]
	_liste.massnahme_angenommen(_ls.snapshot())
	assert_array(_haefen(_liste.eintraege())).is_equal([HAFEN_S, HAFEN_R])


func test_ac43_geschlossene_liste_uebernimmt_nicht() -> void:
	_ls.eintraege = [_bm_r()]
	_liste.oeffnen(_ls.snapshot())
	_liste.schliessen()
	_ls.eintraege = [_bm_s()]
	_liste.sheet_geschlossen(_ls.snapshot())
	_liste.massnahme_angenommen(_ls.snapshot())
	assert_array(_haefen(_liste.eintraege())).is_equal([HAFEN_R])


func test_ac43_annahme_im_sheet_aktualisiert_die_liste() -> void:
	_sheet.massnahme_angenommen.connect(func(_k: Kommando) -> void: _liste.massnahme_angenommen(_ls.snapshot()))
	_ls.eintraege = [_bm_r()]
	_liste.oeffnen(_ls.snapshot())
	_sheet.oeffnen(_ls.snapshot(), _bm_r(), _massnahmen(), 0)
	_ls.eintraege = [_bm_s(), _bm_r()]
	_sheet.tippen(FELD_TAKT)
	_sheet.bestaetigen(0)
	assert_array(_haefen(_liste.eintraege())).is_equal([HAFEN_S, HAFEN_R])


func test_bm_ac34_weitere_und_alles_bearbeitet_aus_der_lesesicht() -> void:
	_ls.eintraege = [_bm_r(), _bm_s()]
	_ls.gesamt = 5
	_liste.oeffnen(_ls.snapshot())
	assert_int(_liste.weitere()).is_equal(3)
	assert_str(_liste.weitere_text()).is_equal("und 3 weitere")
	assert_str(_liste.leer_text()).is_empty()
	_ls.eintraege = []
	_ls.gesamt = 0
	_liste.sheet_geschlossen(_ls.snapshot())
	assert_bool(_liste.leer()).is_true()
	assert_str(_liste.leer_text()).is_equal("Alles bearbeitet. Das Netz läuft.")
	assert_str(_liste.weitere_text()).is_empty()


# --- Brennpunkte AC-36: Ablauf nach dem Bestätigen -----------------------------------------------------------------

func test_bm_ac36_schnell_gesichert_nie_wird_gesichert_ab_150_wird_gerechnet() -> void:
	_kern.verzug_ms = SICHERN_SCHNELL_MS
	_sheet_oeffnen_bm_r()
	var nummer_vorher: int = _stufen.anforderungen.size()
	_sheet.tippen(FELD_TAKT)
	_kern.zeit(0)
	_sheet.bestaetigen(0)
	assert_int(_sheet.knopf()).is_equal(KommandoWeg.Knopf.DRUCK)
	_sheet.aktualisieren(SICHERN_SCHNELL_MS - 1)
	assert_str(_sheet.knopf_text()).is_empty()
	_kern.zeit(SICHERN_SCHNELL_MS)
	_sheet.aktualisieren(SICHERN_VERZUG_MS)
	assert_str(_sheet.knopf_text()).is_empty()
	# Angenommen: Sheet offen, Feld gesetzt, Wahl aufgehoben.
	assert_bool(_sheet.offen()).is_true()
	assert_bool(_sheet.feld_gesetzt(FELD_TAKT)).is_true()
	assert_str(_sheet.feld_text(FELD_TAKT)).is_equal("Maßnahme gesetzt")
	assert_bool(_sheet.gewaehlt(FELD_TAKT)).is_false()
	assert_int(_sheet.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	# Die alte Sicht (vor dem Bestätigen) gilt nicht; ab 150 ms „wird gerechnet“.
	var alt: PrognoseLesesicht = PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_FERTIG, nummer_vorher, N)
	for k: PrognoseLesesicht.Kandidat in alt.kandidaten:
		k._erreicht = true
		k._stufe_idx = 1
	assert_str(_sheet.prognose_inhalt(FELD_SCHIFFE, alt, RECHNET_AB_MS - 1).text).is_empty()
	var zeile: PrognoseZeile.Inhalt = _sheet.prognose_inhalt(FELD_SCHIFFE, alt, RECHNET_AB_MS)
	assert_str(zeile.text).is_equal("wird gerechnet")
	assert_bool(zeile.muster).is_false()
	assert_str(_sheet.prognose_inhalt(FELD_TAKT, alt, RECHNET_AB_MS).text).is_empty()
	# Bei 200 ms liefert die Prognose den selbst gestarteten Lauf (größere Nummer, Index der übrigen Kandidaten).
	var neu: PrognoseLesesicht = PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_FERTIG, nummer_vorher + 1, N - 1)
	neu.kandidaten[0]._erreicht = true
	neu.kandidaten[0]._stufe_idx = 1
	var fertig: PrognoseZeile.Inhalt = _sheet.prognose_inhalt(FELD_SCHIFFE, neu, PROGNOSE_MS)
	assert_str(fertig.text).is_not_empty()
	assert_str(fertig.text).is_not_equal("wird gerechnet")
	assert_bool(fertig.muster).is_true()


func test_bm_ac36_langsam_gesichert_ab_100_wird_gesichert() -> void:
	_kern.verzug_ms = SICHERN_LANGSAM_MS
	_sheet_oeffnen_bm_r()
	_sheet.tippen(FELD_TAKT)
	_kern.zeit(0)
	_sheet.bestaetigen(0)
	assert_bool(_sheet.tippen(FELD_SCHIFFE)).is_false()
	assert_bool(_sheet.verweise_gesperrt()).is_true()
	_sheet.aktualisieren(SICHERN_VERZUG_MS - 1)
	assert_int(_sheet.knopf()).is_equal(KommandoWeg.Knopf.DRUCK)
	assert_str(_sheet.knopf_text()).is_empty()
	_sheet.aktualisieren(SICHERN_VERZUG_MS)
	assert_int(_sheet.knopf()).is_equal(KommandoWeg.Knopf.SICHERN)
	assert_str(_sheet.knopf_text()).is_equal("Wird gesichert")
	_kern.zeit(SICHERN_LANGSAM_MS)
	assert_bool(_sheet.feld_gesetzt(FELD_TAKT)).is_true()
	assert_bool(_sheet.offen()).is_true()
	assert_bool(_sheet.verweise_gesperrt()).is_false()


func test_bm_ac36_ablehnung_grund_am_eintrag_wahl_bleibt_nichts_bewegt_sich() -> void:
	_kern.journal_grund = &"nicht_gesichert"
	_sheet_oeffnen_bm_r()
	_sheet.tippen(FELD_TAKT)
	var zahl_vorher: int = _sheet.feld_zahl()
	_sheet.bestaetigen(0)
	assert_str(_sheet.knopf_text()).is_equal("Nicht gesichert. Versuch es noch einmal.")
	assert_bool(_sheet.gewaehlt(FELD_TAKT)).is_true()
	assert_bool(_sheet.feld_gesetzt(FELD_TAKT)).is_false()
	assert_int(_sheet.feld_zahl()).is_equal(zahl_vorher)
	assert_bool(_sheet.offen()).is_true()


func test_tr002_neuer_snapshot_prueft_neu_gleicher_nicht() -> void:
	_sheet_oeffnen_bm_r()
	var geprueft: int = _kern.geprueft.size()
	var s: Snapshot = _ls.snapshot()
	_sheet.snapshot(s, 10)
	assert_int(_kern.geprueft.size()).is_equal(geprueft + N)
	_sheet.snapshot(s, 20)
	assert_int(_kern.geprueft.size()).is_equal(geprueft + N)
