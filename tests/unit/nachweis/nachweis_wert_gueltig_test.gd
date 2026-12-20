## Nachweis Story 014: `wert_gueltig` und Grund „Wert ungültig“ (GDD nachweis.md Formel `wert_gueltig`, Regel 12, AC-27, AC-28;
## ADR-0006 §3). Nur Werte im Speicher, kein Kern, keine Datei: Die Aufrufe des Kerns macht der Test selbst.
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")
const NwEchtform = preload("res://tests/support/nachweis/nw_echtform.gd")

const T_Z: int = 0
const T_ENDE: int = 86_400
const E1: int = 1
const E2: int = 2
const OHNE_ALLE: int = 0

var _nachweis: Nachweis
var _wa: NwWa
var _sr: NwEchtform.SchiffeEcht
var _fehler: FehlerPort


func before_test() -> void:
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	_fehler = FehlerPort.new()
	_nachweis = Nachweis.new(KontrollPlaner.new())
	_nachweis.fehler_setzen(_fehler)


## Register mit der Wirtschaftssicht eines Verlaufs: Haupt (`VERLAUF_HAUPT`), ohne alle (0) oder Kontrolle_i (Eingriffs-ID i).
func _register(t_s: int, verlauf: int = Nw1.VERLAUF_HAUPT) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(verlauf)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	return LesesichtRegister.new(Spielzeit.new(t_s), systeme)


## Öffnet das Fenster mit gültigem Zwischenstand und nimmt `anzahl` Maßnahmen an (IDs 1 bis `anzahl`).
func _annehmen(anzahl: int) -> void:
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	for id: int in range(1, anzahl + 1):
		var k: Kommando = Kommando.new()
		k.art = &"takt_setzen"
		k.besitzer = Nw1.BESITZER_SPIELER
		k.nutzdaten = {"linie": id, "stufe": 0}
		k.eingriff_id = id
		_nachweis.kommando_angenommen(k, id - 1, T_Z + id, Wirkung.new(), null)


func _haupt_sichern() -> void:
	_nachweis.fenster_zu(T_Z).sichern(NachweisMessung.messwerte_lesen(_register(T_ENDE), T_ENDE))


func _halt(ohne: int) -> void:
	_nachweis.kontrolle_am_halt(T_Z, ohne, T_ENDE, _register(T_ENDE, ohne))


func _alle_halten(anzahl: int) -> void:
	for id: int in range(1, anzahl + 1):
		_halt(id)
	if anzahl >= 2:
		_halt(OHNE_ALLE)


func _ist_nicht_ermittelt(id: int) -> void:
	var e: NachweisEintrag = _nachweis.eintrag_finden(id)
	assert_str(e.grund).is_equal(NachweisEintrag.GRUND_WERT_UNGUELTIG)
	assert_int(e.sp).is_equal(0)
	assert_int(e.se).is_equal(0)
	assert_int(e.ergebnis).is_equal(0)
	assert_int(e.abstand).is_equal(0)
	assert_int(e.vergleich).is_equal(9)
	assert_bool(e.fertig).is_false()
	assert_bool(e.fuer_trefferquote).is_false()


# AC-1 (GDD AC-27): gesättigter Erlös im Hauptverlauf
func test_gesaettigter_erloes_im_hauptverlauf_macht_alle_eingriffe_nicht_ermittelt() -> void:
	_annehmen(2)
	_wa.s_saettigen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_ERLOES)
	_haupt_sichern()
	assert_bool(_nachweis.fenster_zu(T_Z).haupt.gueltig).is_false()
	_alle_halten(2)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	assert_bool(_nachweis.fenster_zu(T_Z).wert_gueltig()).is_false()
	assert_bool(_nachweis.fenster_wert_gueltig(T_Z)).is_false()
	_ist_nicht_ermittelt(E1)
	_ist_nicht_ermittelt(E2)


# AC-1: gesättigter Betrieb in einer Kontrolle
func test_gesaettigter_betrieb_in_einer_kontrolle_macht_das_fenster_ungueltig() -> void:
	_annehmen(2)
	_haupt_sichern()
	_wa.s_saettigen(E2, WirtschaftLesesicht.ART_BETRIEB)
	_halt(E1)
	_halt(E2)
	_halt(OHNE_ALLE)
	assert_bool(_nachweis.fenster_zu(T_Z).kontrollwerte[E1].gueltig).is_true()
	assert_bool(_nachweis.fenster_zu(T_Z).kontrollwerte[E2].gueltig).is_false()
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	_ist_nicht_ermittelt(E1)
	_ist_nicht_ermittelt(E2)


# AC-1: gesättigter Summand an t_z
func test_ungueltiger_wert_am_zwischenstand_macht_das_fenster_ungueltig() -> void:
	_wa.s_saettigen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_BETRIEB)
	_annehmen(1)
	assert_bool(_nachweis.fenster_zu(T_Z).zwischen.gueltig).is_false()
	_wa.s_setzen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_BETRIEB, 0)
	_haupt_sichern()
	_halt(E1)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	_ist_nicht_ermittelt(E1)


func test_gueltiges_fenster_bleibt_unberuehrt() -> void:
	_annehmen(2)
	_haupt_sichern()
	_alle_halten(2)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	assert_bool(_nachweis.fenster_wert_gueltig(T_Z)).is_true()
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_KEIN)
	assert_str(_nachweis.eintrag_finden(E2).grund).is_equal(NachweisEintrag.GRUND_KEIN)


func test_ungueltigkeit_wirkt_erst_mit_der_freigabe() -> void:
	_annehmen(1)
	_wa.s_saettigen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_ERLOES)
	_haupt_sichern()
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_KEIN)
	_halt(E1)
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_WERT_UNGUELTIG)


func test_ein_vorhandener_grund_bleibt() -> void:
	_annehmen(2)
	_wa.s_saettigen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_ERLOES)
	_haupt_sichern()
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	_halt(E2)
	_halt(OHNE_ALLE)
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	assert_str(_nachweis.eintrag_finden(E2).grund).is_equal(NachweisEintrag.GRUND_WERT_UNGUELTIG)


func test_eintrag_ohne_platz_behaelt_grenze_erreicht() -> void:
	_annehmen(1)
	_nachweis.eintrag_finden(E1).platz = false
	_nachweis.eintrag_finden(E1).grund = NachweisEintrag.GRUND_GRENZE_ERREICHT
	_wa.s_saettigen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_ERLOES)
	_haupt_sichern()
	_halt(E1)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_GRENZE_ERREICHT)


# AC-2 (GDD AC-28): ungültiges teu setzt nur c_teu auf 0
func test_ungueltiges_teu_setzt_nur_c_teu_auf_null() -> void:
	var c: Array[int] = [630_000, -66_667, -10_500]
	var teu_ungueltig: Array[bool] = NachweisErklaerwert.gueltig_je_erklaerwert(false)
	assert_array(teu_ungueltig).is_equal([false, true, true])
	assert_array(NachweisErklaerwert.beitraege_gueltig(c, teu_ungueltig)).is_equal([0, -66_667, -10_500])
	var alle: Array[bool] = NachweisErklaerwert.gueltig_je_erklaerwert(true)
	assert_array(NachweisErklaerwert.beitraege_gueltig(c, alle)).is_equal(c)


func test_ac2_gesaettigtes_teu_laesst_das_fenster_gueltig_und_ist_teu_ungueltig() -> void:
	_annehmen(1)
	_wa.s_saettigen(E1, WirtschaftLesesicht.ART_TEU)
	_haupt_sichern()
	assert_bool(_nachweis.fenster_zu(T_Z).haupt.teu_gueltig).is_true()
	_halt(E1)
	var wert: Messwerte = _nachweis.kontrollwert(T_Z, E1)
	assert_bool(wert.gueltig).is_true()
	assert_bool(wert.teu_gueltig).is_false()
	assert_bool(_nachweis.fenster_wert_gueltig(T_Z)).is_true()
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_KEIN)
	var c: Array[int] = NachweisErklaerwert.beitraege(5_250, 800_000, 120, 7_200, 4, 1000, 500, _fehler)
	var gefiltert: Array[int] = NachweisErklaerwert.beitraege_gueltig(
			c, NachweisErklaerwert.gueltig_je_erklaerwert(wert.teu_gueltig))
	assert_int(gefiltert[0]).is_equal(0)
	assert_int(gefiltert[1]).is_equal(c[1])
	assert_int(gefiltert[2]).is_equal(c[2])


func test_fenster_ohne_werte_ist_gueltig() -> void:
	var f: NachweisFenster = NachweisFenster.new(T_Z, 0, 100, Messwerte.new())
	assert_bool(f.wert_gueltig()).is_true()
	var m: Messwerte = Messwerte.new()
	m.gueltig = false
	f.zwischen = m
	assert_bool(f.wert_gueltig()).is_false()


func test_unbekanntes_fenster_ist_nicht_gueltig() -> void:
	assert_bool(_nachweis.fenster_wert_gueltig(12_345)).is_false()
