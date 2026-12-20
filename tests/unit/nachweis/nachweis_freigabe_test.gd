## Nachweis Story 009: Werte am Halt, „nicht ermittelt“ vom Kern und Freigabe je Fenster (GDD Regeln 7 und 12, AC-33, AC-36,
## Edge Case „dritter Zwischenstand“; ADR-0006 §3). Nur Werte im Speicher, kein Kern, keine Datei: Die Aufrufe des Kerns
## (`kontrolle_am_halt`, `kontrolle_nicht_ermittelt`) macht der Test selbst.
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")
const NwEchtform = preload("res://tests/support/nachweis/nw_echtform.gd")

const T_Z: int = 0
const T_ENDE: int = 86_400
const ERLOES_ENDE: int = 500_000
const ERLOES_SPAETER: int = 900_000
const E1: int = 1
const E2: int = 2
const E3: int = 3
const OHNE_ALLE: int = 0
const UNBEKANNT: int = 77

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
	# Story 014: Ein Zwischenstand ohne Sichten ist ungültig und machte jedes Fenster „Wert ungültig“; der Test liest ihn gültig.
	var zwischen_sichten: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(Nw1.VERLAUF_HAUPT)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	_nachweis.zwischenstand_angelegt(T_Z, 0, LesesichtRegister.new(Spielzeit.new(T_Z), zwischen_sichten))


func _register(erloes: int) -> LesesichtRegister:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T_ENDE, erloes)
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(Nw1.VERLAUF_HAUPT)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	return LesesichtRegister.new(Spielzeit.new(T_ENDE), systeme)


## Nimmt `anzahl` Maßnahmen im selben Fenster an (IDs 1 bis `anzahl`); ab zwei kommt der Auftrag ohne alle dazu. Mit
## `mit_haupt` ist der Hauptwert danach gesichert (das Fenster ist am Ende).
func _annehmen(anzahl: int, mit_haupt: bool = true) -> void:
	for id: int in range(1, anzahl + 1):
		var k: Kommando = Kommando.new()
		k.art = &"takt_setzen"
		k.besitzer = Nw1.BESITZER_SPIELER
		k.nutzdaten = {"linie": id, "stufe": 0}
		k.eingriff_id = id
		_nachweis.kommando_angenommen(k, id - 1, T_Z + id, Wirkung.new(), null)
	if mit_haupt:
		_nachweis.fenster_zu(T_Z).sichern(Messwerte.new())


func _halt(ohne: int, erloes: int = ERLOES_ENDE) -> void:
	_nachweis.kontrolle_am_halt(T_Z, ohne, T_ENDE, _register(erloes))


func test_ac1_halt_legt_den_wert_ab_und_ein_zweiter_aufruf_aendert_ihn_nicht() -> void:
	_annehmen(1)
	_nachweis.fenster_zu(T_Z).sichern(Messwerte.new())
	_halt(E1)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	var wert: Messwerte = _nachweis.kontrollwert(T_Z, E1)
	assert_object(wert).is_not_null()
	assert_int(wert.t_s).is_equal(T_ENDE)
	assert_int(wert.erloes).is_equal(ERLOES_ENDE)
	_halt(E1, ERLOES_SPAETER)
	assert_int(_nachweis.kontrollwert(T_Z, E1).erloes).is_equal(ERLOES_ENDE)


func test_ac1_ohne_eingriff_null_liest_den_verlauf_ohne_alle() -> void:
	_annehmen(2)
	_halt(OHNE_ALLE)
	_halt(E1)
	_halt(E2)
	assert_object(_nachweis.kontrollwert(T_Z, OHNE_ALLE)).is_not_null()
	assert_int(_nachweis.kontrollwert(T_Z, OHNE_ALLE).erloes).is_equal(ERLOES_ENDE)


func test_ac1_halt_ohne_sichten_legt_einen_ungueltigen_wert_ab_und_schaetzt_nie() -> void:
	_annehmen(1)
	_nachweis.kontrolle_am_halt(T_Z, E1, T_ENDE, null)
	var wert: Messwerte = _nachweis.kontrollwert(T_Z, E1)
	assert_object(wert).is_not_null()
	assert_bool(wert.gueltig).is_false()
	assert_int(wert.erloes).is_equal(0)


func test_ac2_drei_von_vier_fertig_gibt_nichts_frei() -> void:
	_annehmen(3)
	_halt(E1)
	_halt(E2)
	_halt(E3)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_false()
	for id: int in [E1, E2, E3, OHNE_ALLE]:
		assert_object(_nachweis.kontrollwert(T_Z, id)).is_null()
		assert_str(_nachweis.kontrollgrund(T_Z, id)).is_equal(&"")


func test_ac2_der_vierte_gibt_alle_zugleich_frei() -> void:
	_annehmen(3)
	_halt(E1)
	_halt(E2)
	_halt(E3)
	_halt(OHNE_ALLE)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	for id: int in [E1, E2, E3, OHNE_ALLE]:
		assert_object(_nachweis.kontrollwert(T_Z, id)).is_not_null()


func test_ac2_ein_endgueltig_nicht_ermittelter_vierter_gibt_ebenfalls_frei() -> void:
	_annehmen(3)
	_halt(E1)
	_halt(E2)
	_halt(E3)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, OHNE_ALLE, NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	assert_object(_nachweis.kontrollwert(T_Z, OHNE_ALLE)).is_null()
	assert_str(_nachweis.kontrollgrund(T_Z, OHNE_ALLE)).is_equal(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)


func test_ac3_jeder_kerngrund_steht_am_eintrag_ohne_werte() -> void:
	var gruende: Array[StringName] = [
		NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT,
		NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT,
		NachweisEintrag.GRUND_REGELDATEN_GEAENDERT,
	]
	_annehmen(3)
	for i: int in range(gruende.size()):
		var vorbelegt: NachweisEintrag = _nachweis.eintrag_finden(i + 1)
		vorbelegt.sp = 2
		vorbelegt.se = -1
		vorbelegt.abstand = 3
		vorbelegt.ergebnis = 123
		_nachweis.kontrolle_nicht_ermittelt(T_Z, i + 1, gruende[i])
	_nachweis.kontrolle_nicht_ermittelt(T_Z, OHNE_ALLE, NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	for i: int in range(gruende.size()):
		var e: NachweisEintrag = _nachweis.eintrag_finden(i + 1)
		assert_str(e.grund).is_equal(gruende[i])
		assert_bool(e.fertig).is_false()
		assert_int(e.sp).is_equal(0)
		assert_int(e.se).is_equal(0)
		assert_int(e.abstand).is_equal(0)
		assert_int(e.betrag).is_equal(0)
		assert_object(_nachweis.kontrollwert(T_Z, i + 1)).is_null()


func test_ac3_es_gibt_genau_fuenf_unterschiedliche_gruende() -> void:
	assert_int(NachweisEintrag.GRUENDE.size()).is_equal(5)
	var verschieden: Dictionary = {}
	for g: StringName in NachweisEintrag.GRUENDE:
		verschieden[g] = true
	assert_int(verschieden.size()).is_equal(5)
	assert_bool(NachweisEintrag.GRUENDE.has(NachweisEintrag.GRUND_GRENZE_ERREICHT)).is_true()
	assert_bool(NachweisEintrag.GRUENDE.has(NachweisEintrag.GRUND_WERT_UNGUELTIG)).is_true()


func test_ac3_unbekannter_grund_wird_nicht_abgelegt_und_gemeldet() -> void:
	_annehmen(1)
	_nachweis.eintrag_finden(E1).sp = 2
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, &"quatsch")
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_false()
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(&"")
	assert_int(_nachweis.eintrag_finden(E1).sp).is_equal(2)
	assert_str(_nachweis.kontrollgrund(T_Z, E1)).is_equal(&"")
	assert_array(_nachweis.fensterdaten_lesen()["auftraege"] as Array).contains_exactly([[T_Z, E1]])
	assert_int(_fehler.wert()).is_equal(1)
	assert_str(_fehler.erste_art()).is_equal(Nachweis.ART_GRUND_UNBEKANNT)
	assert_int(_fehler.erster_schluessel()).is_equal(E1)


func test_ac3_grenze_erreicht_und_wert_ungueltig_kommen_nicht_vom_kern() -> void:
	_annehmen(1)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, NachweisEintrag.GRUND_GRENZE_ERREICHT)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, NachweisEintrag.GRUND_WERT_UNGUELTIG)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_false()
	assert_int(_fehler.wert()).is_equal(2)


func test_ac4_verdraengung_behaelt_das_fertige_und_gibt_das_fenster_frei() -> void:
	_annehmen(2)
	_halt(E1)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_false()
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E2, NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_false()
	_nachweis.kontrolle_nicht_ermittelt(T_Z, OHNE_ALLE, NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	assert_int(_nachweis.kontrollwert(T_Z, E1).erloes).is_equal(ERLOES_ENDE)
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(&"")
	assert_str(_nachweis.eintrag_finden(E2).grund).is_equal(NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	assert_str(_nachweis.kontrollgrund(T_Z, OHNE_ALLE)).is_equal(NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)


func test_grund_erscheint_am_eintrag_erst_mit_der_freigabe() -> void:
	_annehmen(2)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E2, NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	assert_str(_nachweis.eintrag_finden(E2).grund).is_equal(&"")
	assert_str(_nachweis.kontrollgrund(T_Z, E2)).is_equal(&"")


func test_ein_wert_nach_endgueltigem_grund_aendert_nichts() -> void:
	_annehmen(1)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, NachweisEintrag.GRUND_REGELDATEN_GEAENDERT)
	_halt(E1)
	assert_object(_nachweis.kontrollwert(T_Z, E1)).is_null()
	assert_str(_nachweis.kontrollgrund(T_Z, E1)).is_equal(NachweisEintrag.GRUND_REGELDATEN_GEAENDERT)


func test_offene_auftraege_stehen_in_den_fensterdaten_bis_wert_oder_grund_vorliegt() -> void:
	_annehmen(2)
	var offen: Array = _nachweis.fensterdaten_lesen()["auftraege"] as Array
	assert_array(offen).contains_exactly_in_any_order([[T_Z, E1], [T_Z, E2], [T_Z, OHNE_ALLE]])
	_halt(E1)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E2, NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	offen = _nachweis.fensterdaten_lesen()["auftraege"] as Array
	assert_array(offen).contains_exactly([[T_Z, OHNE_ALLE]])
	_halt(OHNE_ALLE)
	assert_array((_nachweis.fensterdaten_lesen() as Dictionary)["auftraege"] as Array).is_empty()
	assert_int(((_nachweis.fensterdaten_lesen() as Dictionary)["fenster"] as Array).size()).is_equal(1)


func test_unbekannter_auftrag_nach_dem_laden_bricht_nicht_und_verschwindet_aus_der_liste() -> void:
	_nachweis.zuruecksetzen({"auftraege": [[T_Z, UNBEKANNT]]})
	_nachweis.kontrolle_nicht_ermittelt(T_Z, UNBEKANNT, NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	assert_that(_nachweis.fensterdaten_lesen()).is_null()
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_false()
	assert_int(_fehler.wert()).is_equal(0)


func test_ein_fenster_ohne_auftraege_ist_nicht_freigegeben() -> void:
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_false()
	assert_bool(_nachweis.fenster_freigegeben(12_345)).is_false()


func test_freigabe_wartet_bei_fruehem_nicht_ermittelt_auf_das_fensterende() -> void:
	_annehmen(2, false)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E2, NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, OHNE_ALLE, NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_false()
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(&"")
	_nachweis.zielzeit_bestaetigt(T_ENDE)
	_nachweis.fensterende_erreicht(T_ENDE, -1, _register(ERLOES_ENDE))
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)


## Story 028: Bei geänderten Regeldaten liefert der Kern nie einen Hauptwert; die Freigabe kommt ohne Warten auf das Fensterende.
func test_regeldaten_geaendert_gibt_das_fenster_ohne_hauptwert_frei() -> void:
	_annehmen(2, false)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, NachweisEintrag.GRUND_REGELDATEN_GEAENDERT)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_false()
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E2, NachweisEintrag.GRUND_REGELDATEN_GEAENDERT)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, OHNE_ALLE, NachweisEintrag.GRUND_REGELDATEN_GEAENDERT)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	assert_bool(_nachweis.fenster_zu(T_Z).haupt_entfallen).is_true()
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_REGELDATEN_GEAENDERT)
	assert_str(_nachweis.eintrag_finden(E2).grund).is_equal(NachweisEintrag.GRUND_REGELDATEN_GEAENDERT)


## Story 028, Review: Ein Fenster ohne Hauptwert sichert später keinen mehr, weder über das Fensterende noch über die Zielzeit.
func test_fensterende_nach_entfallenem_hauptwert_sichert_keinen_hauptwert() -> void:
	_annehmen(1, false)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, NachweisEintrag.GRUND_REGELDATEN_GEAENDERT)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	_nachweis.zielzeit_bestaetigt(T_ENDE)
	_nachweis.fensterende_erreicht(T_ENDE, -1, _register(ERLOES_ENDE))
	_nachweis.fensterende_erreicht(T_ENDE, 1, _register(ERLOES_ENDE))
	assert_bool(_nachweis.fenster_zu(T_Z).ist_gesichert()).is_false()
	assert_bool(_nachweis.fenster_zu(T_Z).ende_fest()).is_false()
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_REGELDATEN_GEAENDERT)
	assert_int(_nachweis.eintrag_finden(E1).ergebnis).is_equal(0)


func test_haupt_entfaellt_gibt_ein_endgueltig_hauptwertloses_fenster_frei() -> void:
	_annehmen(1, false)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_false()
	_nachweis.haupt_entfaellt(T_Z)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()


func test_haupt_entfaellt_aendert_ein_gesichertes_fenster_nicht() -> void:
	_annehmen(1)
	_nachweis.haupt_entfaellt(T_Z)
	assert_bool(_nachweis.fenster_zu(T_Z).haupt_entfallen).is_false()


func test_auftrag_nach_der_freigabe_wird_gemeldet_und_nicht_gefuehrt() -> void:
	_annehmen(1)
	_halt(E1)
	assert_bool(_nachweis.fenster_freigegeben(T_Z)).is_true()
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = Nw1.BESITZER_SPIELER
	k.nutzdaten = {"linie": 9, "stufe": 0}
	k.eingriff_id = E2
	_nachweis.kommando_angenommen(k, 5, T_Z + 9, Wirkung.new(), null)
	assert_int(_fehler.wert()).is_greater_equal(1)
	assert_str(_fehler.erste_art()).is_equal(Nachweis.ART_AUFTRAG_NACH_FREIGABE)
	assert_array((_nachweis.fensterdaten_lesen() as Dictionary)["auftraege"] as Array).is_empty()
	assert_int(((_nachweis.fensterdaten_lesen() as Dictionary)["fenster"] as Array).size()).is_equal(1)
	assert_bool(_nachweis.fenster_zu(T_Z).auftraege.has(E2)).is_false()


func test_unbekanntes_fenster_beim_halt_streicht_nur_aus_der_liste() -> void:
	_nachweis.zuruecksetzen({"auftraege": [[500, E1]]})
	_nachweis.kontrolle_am_halt(500, E1, T_ENDE, _register(ERLOES_ENDE))
	assert_that(_nachweis.fensterdaten_lesen()).is_null()
	assert_object(_nachweis.kontrollwert(500, E1)).is_null()
	assert_int(_fehler.wert()).is_equal(0)


func test_zwei_verschiedene_kerngruende_auf_demselben_auftrag_der_erste_bleibt() -> void:
	_annehmen(1)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E1, NachweisEintrag.GRUND_REGELDATEN_GEAENDERT)
	assert_str(_nachweis.kontrollgrund(T_Z, E1)).is_equal(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
