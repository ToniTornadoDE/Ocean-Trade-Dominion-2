## EO Story 005: Prüfen, Wählen, Senden und Warten auf das Journal ([KommandoWeg]; GDD Entscheidungs-Oberfläche Regeln 9,
## 10, 11, AC-14, AC-15, AC-16; Brennpunkte und Maßnahmen AC-27; TR-oberflaeche-002, TR-oberflaeche-003).
extends GdUnitTestSuite

## Werte wie `assets/data/darstellung/kommando_weg.json` (kein Datei-I/O im Unit-Test).
const WERTE_JSON: String = """{"sichern_verzug_ms": 100, "sichern_verzug_min_ms": 50, "sichern_verzug_max_ms": 300,
	"texte": {"eo_sichern": "Wird gesichert", "eo_gesetzt": "Maßnahme gesetzt"}}"""
## Sätze der besitzenden Systeme bzw. des Kerns je Grund (Fixture).
const GRUND_TEXTE: Dictionary = {
	&"takt_unveraendert": "Dieser Takt gilt schon.",
	&"nicht_gesichert": "Nicht gesichert. Versuch es noch einmal.",
}
## Feldindizes der Maßnahmen von `BM_R` in Anzeigereihenfolge.
const FELD_TAKT: int = 0
const FELD_SCHIFFE: int = 1
const FELD_KURZ_LADEN: int = 2
## Takt Süd in Sekunden Spielzeit (AC-14).
const TAKT_SUED_S: int = 43200
## Schiffe der Linie im Linien-Panel (AC-15) und Grenzen des Zählers.
const SCHIFFE: int = 4
const SCHIFFE_MIN: int = 1
const SCHIFFE_MAX: int = 12

var _kern: EoFakeKernJournal
var _sperre: EingabeSperre
var _weg: KommandoWeg


func before_test() -> void:
	_kern = EoFakeKernJournal.new()
	_sperre = auto_free(EingabeSperre.new())
	_weg = KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(WERTE_JSON), _sperre, _grund_text)


func _grund_text(grund: StringName) -> String:
	return GRUND_TEXTE.get(grund, String(grund))


func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = 1
	k.art = art
	k.nutzdaten = nutzdaten
	return k


## Die drei Maßnahmen des Brennpunkts `BM_R` (Fixture).
func _bm_r() -> Array[Kommando]:
	return [
		_kommando(&"takt_setzen", {"linie": "Süd", "takt_s": TAKT_SUED_S}),
		_kommando(&"schiffszahl_setzen", {"linie": "Süd", "ziel": SCHIFFE + 1}),
		_kommando(&"grundsatz_setzen", {"hafen": "R", "grundsatz": "kurz_laden"}),
	]


## Läuft die Zeit in [param schritte] (ms) und meldet je Schritt den Knopf: `[ms, Knopf, Knopftext]`.
func _zeitlauf(schritte: Array[int]) -> Array[Array]:
	var aus: Array[Array] = []
	for ms: int in schritte:
		_weg.aktualisieren(ms)
		aus.append([ms, _weg.knopf(), _weg.knopf_text()])
		_kern.zeit(ms)
	return aus


# --- AC-14 (Regel 9): Prüfen vor dem Zeigen -------------------------------------------------------------------------

func test_ac14_abgelehnter_takt_ist_gedimmt_traegt_satz_und_prognose_erhaelt_zwei_kandidaten() -> void:
	_kern.pruef_gruende[&"takt_setzen"] = &"takt_unveraendert"

	_weg.oeffnen(1, _bm_r())

	assert_bool(_weg.feld_gesperrt(FELD_TAKT)).is_true()
	assert_str(_weg.feld_text(FELD_TAKT)).is_equal("Dieser Takt gilt schon.")
	assert_bool(_weg.feld_gesperrt(FELD_KURZ_LADEN)).is_false()
	assert_int(_weg.offene_kandidaten().size()).is_equal(2)
	assert_bool(_weg.offene_kandidaten().has(_weg._kandidaten[FELD_TAKT])).is_false()
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_ac14_gesperrtes_feld_laesst_sich_nicht_waehlen() -> void:
	_kern.pruef_gruende[&"takt_setzen"] = &"takt_unveraendert"
	_weg.oeffnen(1, _bm_r())

	assert_bool(_weg.tippen(FELD_TAKT)).is_false()
	assert_int(_weg.wahl()).is_equal(KommandoWeg.KEINE_WAHL)


func test_tr002_gleiche_snapshot_id_prueft_nicht_erneut_neue_id_prueft_alle() -> void:
	_weg.oeffnen(7, _bm_r())
	assert_int(_kern.geprueft.size()).is_equal(3)

	_weg.snapshot(7)
	assert_int(_kern.geprueft.size()).is_equal(3)

	_weg.snapshot(8)
	assert_int(_kern.geprueft.size()).is_equal(6)
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_tr002_wahl_faellt_weg_wenn_neuer_snapshot_das_feld_sperrt() -> void:
	_weg.oeffnen(1, _bm_r())
	_weg.tippen(FELD_TAKT)

	_kern.pruef_gruende[&"takt_setzen"] = &"takt_unveraendert"
	_weg.snapshot(2)

	assert_int(_weg.wahl()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_int(_weg.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)


# --- AC-15 (Regel 10): Wählen, dann bestätigen ----------------------------------------------------------------------

func test_ac15_tipp_waehlt_zweiter_tipp_hebt_auf_ohne_kommando() -> void:
	_weg.oeffnen(1, _bm_r())
	assert_int(_weg.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)

	assert_bool(_weg.tippen(FELD_KURZ_LADEN)).is_true()
	assert_bool(_weg.gewaehlt(FELD_KURZ_LADEN)).is_true()
	assert_int(_weg.knopf()).is_equal(KommandoWeg.Knopf.FREI)

	assert_bool(_weg.tippen(FELD_KURZ_LADEN)).is_true()
	assert_bool(_weg.gewaehlt(FELD_KURZ_LADEN)).is_false()
	assert_int(_weg.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_ac15_hoechstens_eine_wahl_je_sheet() -> void:
	_weg.oeffnen(1, _bm_r())
	_weg.tippen(FELD_TAKT)
	_weg.tippen(FELD_KURZ_LADEN)

	assert_bool(_weg.gewaehlt(FELD_TAKT)).is_false()
	assert_int(_weg.wahl()).is_equal(FELD_KURZ_LADEN)


func test_ac15_zaehler_plus_waehlt_ziel_5_minus_hebt_wahl_auf() -> void:
	_weg.oeffnen(1, [] as Array[Kommando])
	_weg.zaehler_einrichten(SCHIFFE, SCHIFFE_MIN, SCHIFFE_MAX,
			func(ziel: int) -> Kommando: return _kommando(&"schiffszahl_setzen", {"ziel": ziel}))

	_weg.zaehler_tippen(1)
	assert_int(_weg.zaehler_ziel()).is_equal(SCHIFFE + 1)
	assert_int(_weg.wahl()).is_equal(KommandoWeg.WAHL_ZAEHLER)
	assert_int(_weg.gewaehltes_kommando().nutzdaten["ziel"]).is_equal(SCHIFFE + 1)
	assert_int(_weg.knopf()).is_equal(KommandoWeg.Knopf.FREI)

	_weg.zaehler_tippen(-1)
	assert_int(_weg.zaehler_ziel()).is_equal(SCHIFFE)
	assert_int(_weg.wahl()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_int(_weg.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_ac15_zaehler_bleibt_in_seinen_grenzen() -> void:
	_weg.oeffnen(1, [] as Array[Kommando])
	_weg.zaehler_einrichten(SCHIFFE_MIN, SCHIFFE_MIN, SCHIFFE_MAX, func(_z: int) -> Kommando: return null)

	assert_bool(_weg.zaehler_tippen(-1)).is_false()
	assert_int(_weg.zaehler_ziel()).is_equal(SCHIFFE_MIN)


# --- AC-16 (Regel 11): Senden und Warten ----------------------------------------------------------------------------

func test_ac16_druck_bis_100_ms_dann_wird_gesichert_bis_300_ms() -> void:
	_kern.verzug_ms = 300
	_weg.oeffnen(1, _bm_r())
	_weg.tippen(FELD_KURZ_LADEN)

	_weg.bestaetigen(0)
	var lauf: Array[Array] = _zeitlauf([0, 50, 99, 100, 200, 299])

	assert_array(lauf).is_equal([
		[0, KommandoWeg.Knopf.DRUCK, ""],
		[50, KommandoWeg.Knopf.DRUCK, ""],
		[99, KommandoWeg.Knopf.DRUCK, ""],
		[100, KommandoWeg.Knopf.SICHERN, "Wird gesichert"],
		[200, KommandoWeg.Knopf.SICHERN, "Wird gesichert"],
		[299, KommandoWeg.Knopf.SICHERN, "Wird gesichert"],
	])
	assert_bool(_weg.wartet()).is_true()
	_kern.zeit(300)
	assert_bool(_weg.wartet()).is_false()


func test_ac16_bei_50_ms_verzug_erscheint_wird_gesichert_nie() -> void:
	_kern.verzug_ms = 50
	_weg.oeffnen(1, _bm_r())
	_weg.tippen(FELD_KURZ_LADEN)

	_weg.bestaetigen(0)
	var lauf: Array[Array] = _zeitlauf([0, 25, 49, 50, 100, 150])

	for zeile: Array in lauf:
		assert_str(zeile[2]).is_not_equal("Wird gesichert")
		assert_int(zeile[1]).is_not_equal(KommandoWeg.Knopf.SICHERN)
	assert_bool(_weg.wartet()).is_false()


func test_ac16_waehrend_des_wartens_aendern_tipps_nichts_und_journalsperre_wirkt() -> void:
	_kern.verzug_ms = 300
	_weg.oeffnen(1, _bm_r())
	_weg.zaehler_einrichten(SCHIFFE, SCHIFFE_MIN, SCHIFFE_MAX, func(_z: int) -> Kommando: return null)
	_weg.tippen(FELD_KURZ_LADEN)
	_weg.bestaetigen(0)

	assert_bool(_weg.nimmt_eingabe()).is_false()
	assert_int(_sperre.wirksam()).is_equal(EingabeSperre.Grund.JOURNAL)
	assert_bool(_weg.tippen(FELD_TAKT)).is_false()
	assert_bool(_weg.tippen(FELD_KURZ_LADEN)).is_false()
	assert_bool(_weg.zaehler_tippen(1)).is_false()
	assert_object(_weg.bestaetigen(10)).is_null()
	assert_int(_weg.wahl()).is_equal(FELD_KURZ_LADEN)

	_kern.zeit(300)
	assert_bool(_weg.nimmt_eingabe()).is_true()
	assert_int(_sperre.wirksam()).is_equal(EingabeSperre.Grund.KEINE)


func test_ac16_angenommen_traegt_massnahme_gesetzt_hebt_wahl_auf_und_stufen_double_laeuft_mit_2_kandidaten() -> void:
	var stufen: EoFakeStufen = EoFakeStufen.new()
	_kern.prognose = stufen
	_kern.verzug_ms = 300
	_weg.oeffnen(1, _bm_r())
	stufen.lauf_anfordern(&"brennpunkt", _weg.offene_kandidaten(), &"oeffnen")
	var signale: Array[Kommando] = []
	_weg.angenommen.connect(func(k: Kommando, _e: PruefErgebnis) -> void: signale.append(k))
	_weg.tippen(FELD_KURZ_LADEN)

	_weg.bestaetigen(0)
	_zeitlauf([0, 100, 300])

	assert_bool(_weg.feld_gesetzt(FELD_KURZ_LADEN)).is_true()
	assert_str(_weg.feld_text(FELD_KURZ_LADEN)).is_equal("Maßnahme gesetzt")
	assert_int(_weg.wahl()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_int(_weg.knopf()).is_equal(KommandoWeg.Knopf.GESPERRT)
	assert_int(signale.size()).is_equal(1)
	assert_int(stufen.anforderungen.size()).is_equal(2)
	assert_int((stufen.anforderungen[1][1] as Array).size()).is_equal(2)
	assert_str(String(stufen.anforderungen[1][2])).is_equal("bestaetigt")
	assert_int(_weg.offene_kandidaten().size()).is_equal(2)


func test_ac16_nicht_gesichert_zeigt_text_des_kerns_am_knopf_und_wahl_bleibt() -> void:
	_kern.verzug_ms = 300
	_kern.journal_grund = &"nicht_gesichert"
	_weg.oeffnen(1, _bm_r())
	_weg.tippen(FELD_KURZ_LADEN)

	_weg.bestaetigen(0)
	_zeitlauf([0, 100, 300])

	assert_str(_weg.knopf_text()).is_equal("Nicht gesichert. Versuch es noch einmal.")
	assert_int(_weg.wahl()).is_equal(FELD_KURZ_LADEN)
	assert_int(_weg.knopf()).is_equal(KommandoWeg.Knopf.FREI)
	assert_bool(_weg.feld_gesetzt(FELD_KURZ_LADEN)).is_false()


func test_ac16_neuer_snapshot_waehrend_des_wartens_wird_nach_der_antwort_geprueft() -> void:
	_kern.verzug_ms = 300
	_weg.oeffnen(1, _bm_r())
	_weg.tippen(FELD_KURZ_LADEN)
	_weg.bestaetigen(0)

	_weg.snapshot(2)
	assert_int(_kern.geprueft.size()).is_equal(3)

	_kern.zeit(300)
	assert_int(_kern.geprueft.size()).is_equal(6)


func test_werte_lehnen_verzug_ausserhalb_des_bereichs_ab() -> void:
	var roh: String = WERTE_JSON.replace("\"sichern_verzug_ms\": 100", "\"sichern_verzug_ms\": 400")

	assert_object(KommandoWeg.Werte.aus_text(roh)).is_null()
	assert_int(KommandoWeg.Werte.aus_text(WERTE_JSON).sichern_verzug_ms).is_equal(100)


# --- Brennpunkte AC-27: ein Kommando unterwegs ----------------------------------------------------------------------

func test_ac27_zweimal_tippen_sendet_genau_ein_kommando() -> void:
	_kern.verzug_ms = 300
	_weg.oeffnen(1, _bm_r())
	_weg.tippen(FELD_KURZ_LADEN)

	_weg.bestaetigen(0)
	_weg.bestaetigen(20)
	_kern.zeit(300)

	assert_int(_kern.gesendet.size()).is_equal(1)


func test_ac27_eingeschleustes_zweites_kommando_wird_mit_wartet_auf_sicherung_abgelehnt() -> void:
	_kern.verzug_ms = 300
	_weg.oeffnen(1, _bm_r())
	_weg.tippen(FELD_KURZ_LADEN)
	_weg.bestaetigen(0)

	var zweites: PruefErgebnis = _weg.senden(_bm_r()[FELD_TAKT], 20)

	assert_bool(zweites.angenommen).is_false()
	assert_str(String(zweites.grund)).is_equal("wartet_auf_sicherung")
	assert_int(_kern.gesendet.size()).is_equal(1)


func test_ac27_nicht_gesichert_vergibt_keine_id_wirkt_nicht_und_wahl_bleibt() -> void:
	_kern.verzug_ms = 300
	_kern.journal_grund = &"nicht_gesichert"
	var abgelehnte: Array[PruefErgebnis] = []
	_weg.abgelehnt.connect(func(_k: Kommando, e: PruefErgebnis) -> void: abgelehnte.append(e))
	_weg.oeffnen(1, _bm_r())
	_weg.tippen(FELD_KURZ_LADEN)

	_weg.bestaetigen(0)
	_kern.zeit(300)

	assert_int(abgelehnte.size()).is_equal(1)
	assert_int(abgelehnte[0].eingriff_id).is_equal(0)
	assert_int(_kern.letzte_id).is_equal(0)
	assert_bool(_weg.feld_gesetzt(FELD_KURZ_LADEN)).is_false()
	assert_int(_weg.wahl()).is_equal(FELD_KURZ_LADEN)
	assert_str(_weg.knopf_text()).is_equal("Nicht gesichert. Versuch es noch einmal.")


# --- Eingriffs-ID (GDD Nachweis Regel 1; ADR-0005 §4, §6) -----------------------------------------------------------

func test_senden_fordert_eingriffs_id_genau_fuer_eingriffe_und_laesst_den_kandidaten_unveraendert() -> void:
	var erwartet: Dictionary[StringName, bool] = {
		&"takt_setzen": true, &"schiffszahl_setzen": true, &"grundsatz_setzen": true, &"linie_kaufen": true,
		&"kai_kaufen": true, &"linie_aufloesen": true, &"schiff_kaufen": false, &"region_erschliessen": false,
		&"kredit_aufnehmen": false, &"kredit_tilgen": false,
	}
	for art: StringName in erwartet:
		var kandidat: Kommando = _kommando(art, {"wert": 1})
		_weg.senden(kandidat, 0)
		var gesendet: Kommando = _kern.gesendet.back()
		# Ganzzahl 1, denn das Journal kodiert kein `bool`.
		assert_that(gesendet.nutzdaten.get(KommandoDienst.NUTZ_EINGRIFF)).override_failure_message(String(art)) \
				.is_equal(1 if erwartet[art] else null)
		assert_int(gesendet.nutzdaten["wert"]).is_equal(1)
		assert_dict(kandidat.nutzdaten).is_equal({"wert": 1})
