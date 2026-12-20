## Nachweis Story 015: Fertigstellen eines Fensters, Rest-Karte und „zusammen“ (GDD nachweis.md Regeln 2, 7, 8, 11, 12;
## AC-28, AC-35, AC-39 Zahlen, AC-41, AC-43). Nur Werte im Speicher, kein Kern, keine Datei.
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
const ERLOES: StringName = WirtschaftLesesicht.ART_ERLOES

var _nachweis: Nachweis
var _wa: NwWa
var _sr: NwEchtform.SchiffeEcht
var _fehler: FehlerPort
var _pm: Array[int] = [20, 60, 200]
var _eingaben: NachweisFertigstellen.FertigEingaben


func before_test() -> void:
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	_fehler = FehlerPort.new()
	_pm = [20, 60, 200]
	_eingaben = NachweisFertigstellen.FertigEingaben.new()
	_eingaben.messpunkte_s = Nw1.MESSPUNKTE_S
	_eingaben.bk_min = Nw1.BETRIEBSKOSTEN_TAG_K
	_eingaben.erloes_grund = 5_250
	_eingaben.n_je_klasse = [3]
	_eingaben.kosten_tag_je_klasse = [Nw1.BETRIEBSKOSTEN_TAG_K]
	_nachweis = _neu(KontrollPlaner.new())


func _neu(planer: KontrollPlaner) -> Nachweis:
	var n: Nachweis = Nachweis.new(planer)
	n.fehler_setzen(_fehler)
	n.schwellen_quelle_setzen(func() -> Array[int]: return _pm)
	n.stellschrauben_setzen(NachweisStellschrauben.new(200, 1000, 500, 21))
	return n


func _register(t_s: int, verlauf: int = Nw1.VERLAUF_HAUPT) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(verlauf)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	return LesesichtRegister.new(Spielzeit.new(t_s), systeme)


## Öffnet das Fenster und nimmt `anzahl` Maßnahmen an (IDs ab 1) mit Register, damit `erl_ti` gültig gelesen wird.
func _annehmen(anzahl: int) -> void:
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	for id: int in range(1, anzahl + 1):
		var k: Kommando = Kommando.new()
		k.art = &"takt_setzen"
		k.besitzer = Nw1.BESITZER_SPIELER
		k.nutzdaten = {"linie": id, "stufe": 0}
		k.eingriff_id = id
		# E1 eine Sekunde nach t_z, jeder weitere 1 800 s nach dem vorigen (GDD AC-39: Rücknahme 1 800 s später).
		var zeit: int = T_Z + 1 + (id - 1) * 1_800
		_nachweis.kommando_angenommen(k, id - 1, zeit, Wirkung.new(), _register(zeit))


## Erlöse am Fensterende je Verlauf (Haupt, E1, E2, ohne alle), Betrieb 0.
func _erloese(haupt: int, k1: int, k2: int, ohne: int) -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, haupt)
	_wa.l_setzen(E1, ERLOES, T_ENDE, k1)
	_wa.l_setzen(E2, ERLOES, T_ENDE, k2)
	_wa.l_setzen(OHNE_ALLE, ERLOES, T_ENDE, ohne)


## Sichert den Hauptwert, hält alle Verläufe und gibt das Fenster frei.
func _halten(anzahl: int) -> void:
	_nachweis.fenster_zu(T_Z).sichern(NachweisMessung.messwerte_lesen(_register(T_ENDE), T_ENDE))
	for id: int in range(1, anzahl + 1):
		_nachweis.kontrolle_am_halt(T_Z, id, T_ENDE, _register(T_ENDE, id))
	if anzahl >= 2:
		_nachweis.kontrolle_am_halt(T_Z, OHNE_ALLE, T_ENDE, _register(T_ENDE, OHNE_ALLE))


func _fertig() -> bool:
	return _nachweis.fenster_fertigstellen(T_Z, _eingaben)


# AC-1 (GDD AC-35): zwei Eingriffe mit Rest-Ebene 0
func test_zwei_eingriffe_geben_rest_und_zusammen() -> void:
	_annehmen(2)
	_erloese(1_000_000, 995_000, 995_000, 989_000)
	_halten(2)
	assert_bool(_fertig()).is_true()
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_object(f.rest).is_not_null()
	assert_object(f.zusammen).is_not_null()
	assert_int(f.rest.se).is_equal(0)
	assert_int(f.rest.ergebnis).is_equal(1_000)
	assert_str(f.rest.grund).is_equal(NachweisEintrag.GRUND_KEIN)
	assert_int(f.zusammen.ergebnis).is_equal(11_000)


# AC-1: genau ein Eingriff
func test_ein_eingriff_hat_weder_rest_noch_zusammen() -> void:
	_annehmen(1)
	_erloese(1_000_000, 900_000, 0, 0)
	_halten(1)
	assert_bool(_fertig()).is_true()
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_object(f.rest).is_null()
	assert_object(f.zusammen).is_null()
	assert_int(_nachweis.eintrag_finden(E1).ergebnis).is_equal(100_000)
	assert_int(_nachweis.eintrag_finden(E1).k).is_equal(1)


# AC-2 (GDD AC-39)
func test_zahlen_mit_ruecknahme() -> void:
	_annehmen(2)
	_erloese(1_000_000, 990_000, 1_200_000, 1_000_000)
	_halten(2)
	assert_bool(_fertig()).is_true()
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_int(_nachweis.eintrag_finden(E1).ergebnis).is_equal(10_000)
	assert_int(_nachweis.eintrag_finden(E2).ergebnis).is_equal(-200_000)
	assert_int(_nachweis.eintrag_finden(E2).se).is_equal(-2)
	assert_bool(_nachweis.eintrag_finden(E1).fertig).is_true()
	assert_bool(_nachweis.eintrag_finden(E2).fertig).is_true()
	assert_int(f.rest.ergebnis).is_equal(190_000)
	assert_int(f.zusammen.ergebnis).is_equal(0)
	assert_int(f.zusammen.se).is_equal(0)


# AC-3 (GDD AC-41)
func test_k_gleich_eins_an_der_grenze() -> void:
	var planer: KontrollPlaner = KontrollPlaner.new()
	planer.eingriffe_nachweis_max = 1
	_nachweis = _neu(planer)
	_annehmen(2)
	_erloese(1_000_000, 900_000, 0, 0)
	_halten(1)
	assert_bool(_fertig()).is_true()
	var e2: NachweisEintrag = _nachweis.eintrag_finden(E2)
	assert_str(e2.grund).is_equal(NachweisEintrag.GRUND_GRENZE_ERREICHT)
	assert_int(e2.k).is_equal(1)
	assert_bool(e2.fertig).is_false()
	assert_object(_nachweis.fenster_zu(T_Z).rest).is_null()
	assert_object(_nachweis.fenster_zu(T_Z).zusammen).is_null()


# GDD AC-30: der Eingriff ohne Platz stört den Rest nicht
func test_eingriff_ohne_platz_bei_k_zwei_laesst_rest_zu() -> void:
	var planer: KontrollPlaner = KontrollPlaner.new()
	planer.eingriffe_nachweis_max = 2
	_nachweis = _neu(planer)
	_annehmen(3)
	_erloese(1_000_000, 990_000, 1_200_000, 1_000_000)
	_halten(2)
	assert_bool(_fertig()).is_true()
	assert_str(_nachweis.eintrag_finden(3).grund).is_equal(NachweisEintrag.GRUND_GRENZE_ERREICHT)
	assert_int(_nachweis.eintrag_finden(3).k).is_equal(2)
	assert_int(_nachweis.fenster_zu(T_Z).rest.ergebnis).is_equal(190_000)


# AC-4 (GDD AC-43): Ergebnis 0
func test_ergebnis_null_hat_stufe_und_ursache_null() -> void:
	_annehmen(1)
	_erloese(1_000_000, 1_000_000, 0, 0)
	_halten(1)
	assert_bool(_fertig()).is_true()
	var e: NachweisEintrag = _nachweis.eintrag_finden(E1)
	assert_int(e.ergebnis).is_equal(0)
	assert_int(e.se).is_equal(0)
	assert_int(e.ursache).is_equal(0)


# AC-4: Festschreiben
func test_festwerte_aendern_sich_nicht_mehr() -> void:
	_annehmen(2)
	_erloese(1_000_000, 990_000, 1_200_000, 1_000_000)
	_halten(2)
	_nachweis.ablage_quelle_setzen(func(_id: int) -> Dictionary:
		return {"delta": [100_000, 100_000, 100_000, 100_000, 100_000] as Array[int],
				"erl_basis": [1_000_000, 1_000_000, 1_000_000, 1_000_000, 1_000_000] as Array[int]})
	assert_bool(_fertig()).is_true()
	var e: NachweisEintrag = _nachweis.eintrag_finden(E2)
	assert_bool(e.hat_prognose).is_true()
	var vorher: Array[int] = [e.sp, e.se, e.ergebnis, e.basis, e.vergleich, e.ursache]
	var rest_vorher: int = _nachweis.fenster_zu(T_Z).rest.ergebnis
	_pm = [1, 2, 3]
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 5_000_000)
	_wa.l_setzen(E2, ERLOES, T_ENDE, 0)
	_nachweis.ablage_quelle_setzen(Callable())
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	f.haupt.erloes = 5_000_000
	f.kontrollwerte[E2].erloes = 0
	assert_bool(_fertig()).is_false()
	_nachweis.eintrag_fertigstellen(E2, 1, 7, 7, Nw1.MESSPUNKTE_S, Nw1.BETRIEBSKOSTEN_TAG_K)
	assert_array([e.sp, e.se, e.ergebnis, e.basis, e.vergleich, e.ursache]).is_equal(vorher)
	assert_int(_nachweis.fenster_zu(T_Z).rest.ergebnis).is_equal(rest_vorher)


# Ursache und Beiträge nach dem GDD-Beispiel (m = 5 250, bk = 800 000)
func test_ursache_und_beitraege_nach_dem_beispiel() -> void:
	_annehmen(1)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 2_205_000)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_BETRIEB, T_ENDE, 800_000)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_TEU, T_ENDE, 420)
	_wa.l_setzen(E1, ERLOES, T_ENDE, 1_575_000)
	_wa.l_setzen(E1, WirtschaftLesesicht.ART_BETRIEB, T_ENDE, 800_000)
	_wa.l_setzen(E1, WirtschaftLesesicht.ART_TEU, T_ENDE, 300)
	_halten(1)
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	f.haupt.wartezeit_kai_s = 14_400
	f.haupt.fracht_wartend_teu = 10
	f.kontrollwerte[E1].wartezeit_kai_s = 7_200
	f.kontrollwerte[E1].fracht_wartend_teu = 6
	assert_bool(_fertig()).is_true()
	var e: NachweisEintrag = _nachweis.eintrag_finden(E1)
	assert_int(e.ergebnis).is_equal(630_000)
	assert_int(e.se).is_equal(3)
	assert_array(e.beitraege).is_equal([630_000, -66_667, -10_500] as Array[int])
	assert_int(e.ursache).is_equal(NachweisErklaerwert.URSACHE_TEU)


# GDD AC-28: ungültiges teu in Kontrolle_1
func test_ungueltiges_teu_setzt_nur_c_teu_auf_null() -> void:
	_eingaben.erloes_grund = 7_000
	_annehmen(1)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 2_205_000)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_TEU, T_ENDE, 420)
	_wa.l_setzen(E1, ERLOES, T_ENDE, 1_575_000)
	_wa.s_saettigen(E1, WirtschaftLesesicht.ART_TEU)
	_halten(1)
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	f.haupt.wartezeit_kai_s = 14_400
	f.haupt.fracht_wartend_teu = 10
	f.kontrollwerte[E1].wartezeit_kai_s = 7_200
	f.kontrollwerte[E1].fracht_wartend_teu = 6
	assert_bool(f.kontrollwerte[E1].teu_gueltig).is_false()
	assert_bool(_fertig()).is_true()
	var e: NachweisEintrag = _nachweis.eintrag_finden(E1)
	assert_str(e.grund).is_equal(NachweisEintrag.GRUND_KEIN)
	assert_int(e.ergebnis).is_equal(630_000)
	assert_int(e.se).is_equal(3)
	# c_wz hängt nicht von m ab und bleibt wie im Beispiel. c_wt hängt von m ab; m fehlt (teu_X ungültig) und fällt auf
	# erloes_grund (7 000, nicht der wahre Wert 5 250) zurück: −rund_div(4 · 7 000 · 500, 1000) = −14 000 (Konflikt mit AC-28, siehe Notes).
	assert_array(e.beitraege).is_equal([0, -66_667, -14_000] as Array[int])
	assert_int(e.ursache).is_equal(0)


func test_rest_lautet_nicht_ermittelt_mit_grund_von_ohne_alle() -> void:
	_annehmen(2)
	_erloese(1_000_000, 990_000, 1_200_000, 1_000_000)
	_nachweis.fenster_zu(T_Z).sichern(NachweisMessung.messwerte_lesen(_register(T_ENDE), T_ENDE))
	_nachweis.kontrolle_am_halt(T_Z, E1, T_ENDE, _register(T_ENDE, E1))
	_nachweis.kontrolle_am_halt(T_Z, E2, T_ENDE, _register(T_ENDE, E2))
	_nachweis.kontrolle_nicht_ermittelt(T_Z, OHNE_ALLE, NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	assert_bool(_fertig()).is_true()
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_str(f.rest.grund).is_equal(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	assert_str(f.zusammen.grund).is_equal(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	assert_int(f.rest.ergebnis).is_equal(0)
	assert_int(_nachweis.eintrag_finden(E1).ergebnis).is_equal(10_000)


# GDD AC-27: ungültiger Wert macht auch den Rest nicht ermittelt
func test_ungueltiges_fenster_macht_rest_und_zusammen_nicht_ermittelt() -> void:
	_annehmen(2)
	_erloese(1_000_000, 990_000, 1_200_000, 1_000_000)
	_wa.s_saettigen(Nw1.VERLAUF_HAUPT, ERLOES)
	_halten(2)
	assert_bool(_fertig()).is_true()
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_str(f.rest.grund).is_equal(NachweisEintrag.GRUND_WERT_UNGUELTIG)
	assert_str(f.zusammen.grund).is_equal(NachweisEintrag.GRUND_WERT_UNGUELTIG)
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_WERT_UNGUELTIG)


# Prüfung von erl_ti_gueltig: ohne belastbares erl_ti gibt es keine basis, also nicht ermittelt
func test_ungueltiges_erl_ti_macht_den_eintrag_nicht_ermittelt() -> void:
	_annehmen(2)
	_nachweis.eintrag_finden(E1).erl_ti_gueltig = false
	_erloese(1_000_000, 990_000, 1_200_000, 1_000_000)
	_halten(2)
	assert_bool(_fertig()).is_true()
	assert_str(_nachweis.eintrag_finden(E1).grund).is_equal(NachweisEintrag.GRUND_WERT_UNGUELTIG)
	assert_bool(_nachweis.eintrag_finden(E1).fertig).is_false()
	assert_str(_nachweis.eintrag_finden(E2).grund).is_equal(NachweisEintrag.GRUND_KEIN)
	assert_int(_nachweis.fenster_zu(T_Z).rest.ergebnis).is_equal(190_000)


func test_ohne_freigabe_wird_nichts_gerechnet() -> void:
	_annehmen(1)
	_erloese(1_000_000, 900_000, 0, 0)
	assert_bool(_fertig()).is_false()
	assert_bool(_nachweis.fenster_zu(T_Z).fertig).is_false()


func test_unbrauchbare_pm_melden_einen_fehler_und_aendern_nichts() -> void:
	_annehmen(1)
	_erloese(1_000_000, 900_000, 0, 0)
	_halten(1)
	_pm = [60, 20, 200]
	assert_bool(_fertig()).is_false()
	assert_str(String(_fehler.erste_art())).is_equal(String(Nachweis.ART_SCHWELLEN_FEHLEN))
	assert_bool(_nachweis.fenster_zu(T_Z).fertig).is_false()
	assert_bool(_nachweis.eintrag_finden(E1).fertig).is_false()


func test_ohne_stellschrauben_meldet_einen_fehler() -> void:
	_nachweis = Nachweis.new(KontrollPlaner.new())
	_nachweis.fehler_setzen(_fehler)
	_nachweis.schwellen_quelle_setzen(func() -> Array[int]: return _pm)
	_annehmen(1)
	_erloese(1_000_000, 900_000, 0, 0)
	_halten(1)
	assert_bool(_fertig()).is_false()
	assert_str(String(_fehler.erste_art())).is_equal(String(NachweisFertigstellen.ART_STELLSCHRAUBEN_FEHLEN))
	assert_bool(_nachweis.fenster_zu(T_Z).fertig).is_false()


# Rest mit Ursache: Die Eingriffe wirken nicht, die Gesamtwirkung gegen OhneAlle steckt im Rest (GDD-Beispiel m = 5 250).
func test_rest_traegt_eine_ursache() -> void:
	_annehmen(2)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 2_205_000)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_TEU, T_ENDE, 420)
	for id: int in [E1, E2]:
		_wa.l_setzen(id, ERLOES, T_ENDE, 2_205_000)
		_wa.l_setzen(id, WirtschaftLesesicht.ART_TEU, T_ENDE, 420)
	_wa.l_setzen(OHNE_ALLE, ERLOES, T_ENDE, 1_575_000)
	_wa.l_setzen(OHNE_ALLE, WirtschaftLesesicht.ART_TEU, T_ENDE, 300)
	_halten(2)
	assert_bool(_fertig()).is_true()
	var rest: NachweisEintrag = _nachweis.fenster_zu(T_Z).rest
	assert_int(rest.ergebnis).is_equal(630_000)
	assert_int(rest.se).is_equal(3)
	assert_int(rest.ursache).is_equal(NachweisErklaerwert.URSACHE_TEU)
	assert_int(_nachweis.fenster_zu(T_Z).zusammen.ergebnis).is_equal(630_000)


# GDD Regel 11: „zusammen“ steht immer, auch wenn ein Platz keinen Wert hat; nur der Rest entfällt.
func test_zusammen_haengt_nicht_vom_grund_eines_platzes_ab() -> void:
	_annehmen(2)
	_erloese(1_000_000, 990_000, 1_200_000, 900_000)
	_nachweis.fenster_zu(T_Z).sichern(NachweisMessung.messwerte_lesen(_register(T_ENDE), T_ENDE))
	_nachweis.kontrolle_am_halt(T_Z, E1, T_ENDE, _register(T_ENDE, E1))
	_nachweis.kontrolle_nicht_ermittelt(T_Z, E2, NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	_nachweis.kontrolle_am_halt(T_Z, OHNE_ALLE, T_ENDE, _register(T_ENDE, OHNE_ALLE))
	assert_bool(_fertig()).is_true()
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_str(f.rest.grund).is_equal(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	assert_str(f.zusammen.grund).is_equal(NachweisEintrag.GRUND_KEIN)
	assert_int(f.zusammen.ergebnis).is_equal(100_000)


# Ein Auftrag mit Platz ohne Wert und ohne Grund ist eine Dateninkonsistenz: Fehler, Eintrag und Rest „nicht ermittelt“.
func test_platz_ohne_wert_und_grund_meldet_einen_fehler() -> void:
	_annehmen(2)
	_erloese(1_000_000, 990_000, 1_200_000, 1_000_000)
	_halten(2)
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	f.kontrollwerte.erase(E2)
	assert_bool(_fertig()).is_true()
	assert_str(String(_fehler.erste_art())).is_equal(String(NachweisFertigstellen.ART_AUFTRAG_OHNE_WERT))
	assert_str(_nachweis.eintrag_finden(E2).grund).is_equal(NachweisEintrag.GRUND_WERT_UNGUELTIG)
	assert_str(f.rest.grund).is_equal(NachweisEintrag.GRUND_WERT_UNGUELTIG)
	assert_str(f.zusammen.grund).is_equal(NachweisEintrag.GRUND_KEIN)


func test_zustand_bleibt_bereit() -> void:
	_annehmen(1)
	_erloese(1_000_000, 900_000, 0, 0)
	_halten(1)
	var zustand: int = _nachweis.fenster_zu(T_Z).zustand
	assert_bool(_fertig()).is_true()
	assert_int(_nachweis.fenster_zu(T_Z).zustand).is_equal(zustand)


func test_gebundene_quelle_rechnet_bei_der_freigabe() -> void:
	_nachweis.fertig_quelle_setzen(func() -> NachweisFertigstellen.FertigEingaben: return _eingaben)
	_annehmen(1)
	_erloese(1_000_000, 900_000, 0, 0)
	_halten(1)
	assert_bool(_nachweis.fenster_zu(T_Z).fertig).is_true()
	assert_int(_nachweis.eintrag_finden(E1).ergebnis).is_equal(100_000)
