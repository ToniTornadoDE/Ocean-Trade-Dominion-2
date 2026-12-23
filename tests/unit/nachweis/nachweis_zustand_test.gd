## Nachweis Story 018: Zustandsreihe bis Bereit, Verwerfen nach `nachweis_fenster_max` Fenstern und Kein Rücksprung
## (GDD AC-37, AC-38 erster Teil; ADR-0015 Lücke 2a). Nur Werte im Speicher; die Aufrufe des Kerns macht der Test selbst.
extends GdUnitTestSuite

const Z := NachweisZustand.Wert
## Startwert aus dem GDD (Tuning Knobs, 7 bis 60) und der Grenzwert von AC-2: 21 Fenster bleiben, das 22. löst das Verwerfen aus.
const FENSTER_MAX: int = 21
const T_ENDE_ABSTAND: int = 1_000
const OHNE_ALLE: int = 0

var _nachweis: Nachweis
var _naechste_id: int = 0


func before_test() -> void:
	_naechste_id = 0
	_nachweis = Nachweis.new(KontrollPlaner.new())
	_nachweis.fehler_setzen(FehlerPort.new())
	_nachweis.stellschrauben_setzen(NachweisStellschrauben.new(200, 1000, 500, FENSTER_MAX))


## Öffnet das Fenster bei [param t_z] mit einem Eingriff und liefert dessen ID.
func _oeffnen(t_z: int) -> int:
	_nachweis.zwischenstand_angelegt(t_z, t_z, null)
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten = {"linie": 1, "stufe": 0}
	_naechste_id += 1
	k.eingriff_id = _naechste_id
	_nachweis.kommando_angenommen(k, t_z, t_z + 1, Wirkung.new(), null)
	return k.eingriff_id


func _ende(t_z: int) -> void:
	_nachweis.fensterende_erreicht(t_z + T_ENDE_ABSTAND, -1, null)


## Das Fenster bekommt ein festes Ende bei `t_z + T_ENDE_ABSTAND`.
func _ende_festlegen(t_z: int) -> void:
	_nachweis.zielzeit_bestaetigt(t_z + T_ENDE_ABSTAND)


func _fertig(t_z: int, id: int) -> void:
	_ende_festlegen(t_z)
	_ende(t_z)
	_nachweis.kontrolle_gestartet(t_z, id, 1)
	_nachweis.kontrolle_am_halt(t_z, id, t_z + T_ENDE_ABSTAND, null)


func test_ac1_zustaende_nacheinander_ohne_auslassen() -> void:
	var id: int = _oeffnen(100)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.OFFEN)
	_ende_festlegen(100)
	_ende(100)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.WARTET)
	_nachweis.kontrolle_gestartet(100, id, 1)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.WIRD_GERECHNET)
	assert_bool(_nachweis.fenster_freigegeben(100)).is_false()
	_nachweis.kontrolle_am_halt(100, id, 100 + T_ENDE_ABSTAND, null)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.BEREIT)


func test_ac1_nicht_ermittelt_durchlaeuft_dieselben_zustaende() -> void:
	var id: int = _oeffnen(100)
	_ende_festlegen(100)
	_ende(100)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.WARTET)
	_nachweis.kontrolle_gestartet(100, id, 1)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.WIRD_GERECHNET)
	_nachweis.kontrolle_nicht_ermittelt(100, id, NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.BEREIT)
	assert_str(_nachweis.eintrag_finden(id).grund).is_equal(NachweisEintrag.GRUND_VERSUCHE_ERSCHOEPFT)


func test_ac1_unbekannter_eintrag_und_unbekanntes_fenster() -> void:
	assert_int(_nachweis.eintrag_zustand(99)).is_equal(Nachweis.ZUSTAND_UNBEKANNT)
	_nachweis.kontrolle_gestartet(555, 1, 1)
	assert_int(_nachweis.fenster_anzahl()).is_equal(0)


func test_ac1_kontrolle_gestartet_schaltet_alle_eintraege_des_fensters() -> void:
	var id1: int = _oeffnen(100)
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten = {"linie": 2, "stufe": 0}
	k.eingriff_id = 50
	_nachweis.kommando_angenommen(k, 101, 102, Wirkung.new(), null)
	_ende_festlegen(100)
	_ende(100)
	_nachweis.kontrolle_gestartet(100, OHNE_ALLE, 1)
	assert_int(_nachweis.eintrag_zustand(id1)).is_equal(Z.WIRD_GERECHNET)
	assert_int(_nachweis.eintrag_zustand(50)).is_equal(Z.WIRD_GERECHNET)


## Öffnet und schließt [param anzahl] Fenster ab `t_z` 10 000 (Schritt 10 000) bis Bereit und setzt sie auf Im Logbuch.
func _logbuch_fenster(anzahl: int) -> void:
	for i: int in range(anzahl):
		var t_z: int = 10_000 * (i + 1)
		_fertig(t_z, _oeffnen(t_z))
		_nachweis.fenster_zu(t_z).zustand_anheben(Z.IM_LOGBUCH)


func test_ac2_22_fenster_im_logbuch_das_aelteste_entfaellt_und_steht_vorher_auf_verworfen() -> void:
	_logbuch_fenster(FENSTER_MAX)
	var erstes_fenster: NachweisFenster = _nachweis.fenster_zu(10_000)
	var erstes_id: int = 1
	assert_int(_nachweis.fenster_anzahl()).is_equal(FENSTER_MAX)
	var t_neu: int = 10_000 * (FENSTER_MAX + 1)
	_fertig(t_neu, _oeffnen(t_neu))
	# Die Freigabe des 22. Fensters löst das Verwerfen aus.
	assert_int(_nachweis.fenster_anzahl()).is_equal(FENSTER_MAX)
	assert_object(_nachweis.fenster_zu(10_000)).is_null()
	assert_object(_nachweis.eintrag_finden(erstes_id)).is_null()
	assert_int(_nachweis.eintraege().size()).is_equal(FENSTER_MAX)
	assert_int(erstes_fenster.zustand).is_equal(Z.VERWORFEN)
	assert_array(erstes_fenster.zustandsfolge).is_equal([Z.OFFEN, Z.WARTET, Z.WIRD_GERECHNET, Z.BEREIT, Z.GESEHEN, Z.IM_LOGBUCH, Z.VERWORFEN])
	assert_int(_nachweis.eintrag_zustand(erstes_id)).is_equal(Nachweis.ZUSTAND_UNBEKANNT)
	assert_object(_nachweis.fenster_zu(20_000)).is_not_null()
	assert_bool(_nachweis.fenster_freigegeben(t_neu)).is_true()


func test_ac2_verwerfen_ist_vollstaendig_plaene_und_offene_paare_leer() -> void:
	_logbuch_fenster(FENSTER_MAX + 1)
	_nachweis.fenster_begrenzen()
	assert_bool(_nachweis._plaene.has(10_000)).is_false()
	assert_bool(_nachweis._plaene.has(20_000)).is_true()
	var rest: Dictionary = _nachweis.fensterdaten_lesen() as Dictionary
	assert_array(rest["auftraege"] as Array).is_empty()
	var kopfe: Array[String] = []
	for f: Variant in rest["fenster"] as Array:
		kopfe.append(((f as Array)[0] as String).get_slice(",", 0))
	assert_int(kopfe.size()).is_equal(FENSTER_MAX)
	assert_bool(kopfe.has("10000")).is_false()
	assert_bool(kopfe.has("20000")).is_true()


func test_ac2_offene_paare_des_verworfenen_fensters_entfallen() -> void:
	var id: int = _oeffnen(10_000)
	_fertig(10_000, id)
	# Ein Paar bleibt in den Fensterdaten stehen (etwa nach dem Laden, ohne Fenster-Zustand).
	_nachweis.zuruecksetzen(null)
	_nachweis._fensterdaten[Nachweis.SCHLUESSEL_AUFTRAEGE] = [[10_000, 7], [20_000, 8]]
	_nachweis._fenster.append(NachweisFenster.new(10_000, 1, 0, null))
	_nachweis._fenster[0].zustand_anheben(Z.IM_LOGBUCH)
	_nachweis._stellschrauben = NachweisStellschrauben.new(200, 1000, 500, 0)
	_nachweis.fenster_begrenzen()
	assert_array(_nachweis._fensterdaten[Nachweis.SCHLUESSEL_AUFTRAEGE] as Array).is_equal([[20_000, 8]])


func test_ac2_fenster_in_bereit_wird_nie_verworfen_auch_ueber_dem_limit() -> void:
	for i: int in range(FENSTER_MAX + 1):
		var t_z: int = 10_000 * (i + 1)
		_fertig(t_z, _oeffnen(t_z))
	assert_int(_nachweis.fenster_anzahl()).is_equal(FENSTER_MAX + 1)
	_nachweis.fenster_begrenzen()
	assert_int(_nachweis.fenster_anzahl()).is_equal(FENSTER_MAX + 1)
	assert_int(_nachweis.fenster_zu(10_000).zustand).is_equal(Z.BEREIT)


func test_ac2_neueres_logbuchfenster_bleibt_solange_aelteres_im_logbuch_da_ist() -> void:
	_logbuch_fenster(FENSTER_MAX + 2)
	assert_int(_nachweis.fenster_anzahl()).is_equal(FENSTER_MAX)
	assert_object(_nachweis.fenster_zu(10_000)).is_null()
	assert_object(_nachweis.fenster_zu(20_000)).is_null()
	assert_object(_nachweis.fenster_zu(30_000)).is_not_null()


func test_ac2_aeltestes_bereit_blockiert_nicht_das_verwerfen_des_aeltesten_im_logbuch() -> void:
	_fertig(10_000, _oeffnen(10_000))
	_fertig(20_000, _oeffnen(20_000))
	_nachweis.fenster_zu(20_000).zustand_anheben(Z.IM_LOGBUCH)
	_nachweis._stellschrauben = NachweisStellschrauben.new(200, 1000, 500, 1)
	_nachweis.fenster_begrenzen()
	assert_object(_nachweis.fenster_zu(10_000)).is_not_null()
	assert_object(_nachweis.fenster_zu(20_000)).is_null()


## Ohne Stellschrauben gilt keine Grenze (nur Tests).
func test_ac2_ohne_stellschrauben_gilt_keine_grenze() -> void:
	_nachweis = Nachweis.new(KontrollPlaner.new())
	_nachweis.fehler_setzen(FehlerPort.new())
	for i: int in range(FENSTER_MAX + 3):
		var t_z: int = 10_000 * (i + 1)
		_fertig(t_z, _oeffnen(t_z))
		_nachweis.fenster_zu(t_z).zustand_anheben(Z.IM_LOGBUCH)
	_nachweis.fenster_begrenzen()
	assert_int(_nachweis.fenster_anzahl()).is_equal(FENSTER_MAX + 3)


func test_ac3_zweites_fensterende_zweites_oeffnen_und_erneuter_halt_aendern_bereit_nicht() -> void:
	var id: int = _oeffnen(100)
	_fertig(100, id)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.BEREIT)
	_ende(100)
	_nachweis.fensterende_erreicht(100 + T_ENDE_ABSTAND, -1, null)
	_nachweis.zwischenstand_angelegt(100, 100, null)
	_nachweis.haupt_entfaellt(100)
	_nachweis.kontrolle_gestartet(100, id, 2)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.BEREIT)


func test_ac3_weitere_aufrufe_von_kontrolle_gestartet_aendern_nichts() -> void:
	var id: int = _oeffnen(100)
	_ende_festlegen(100)
	_ende(100)
	_nachweis.kontrolle_gestartet(100, id, 1)
	_nachweis.kontrolle_gestartet(100, OHNE_ALLE, 1)
	_nachweis.kontrolle_gestartet(100, id, 2)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.WIRD_GERECHNET)


func test_ac3_zustandsfunktionen_gehen_nie_zurueck() -> void:
	assert_int(NachweisZustand.vorruecken_bis(Z.BEREIT, Z.WARTET)).is_equal(Z.BEREIT)
	assert_int(NachweisZustand.vorruecken_bis(Z.OFFEN, Z.BEREIT)).is_equal(Z.BEREIT)
	assert_int(NachweisZustand.naechster(Z.VERWORFEN)).is_equal(Z.VERWORFEN)
	assert_int(NachweisZustand.naechster(Z.WARTET)).is_equal(Z.WIRD_GERECHNET)


func test_ac1_nicht_ermittelt_ohne_start_laeuft_lueckenlos_ueber_wird_gerechnet() -> void:
	var id: int = _oeffnen(100)
	_ende_festlegen(100)
	_ende(100)
	# Pfad wie bei Verdrängung oder ZWISCHENSTAND_FEHLT: kein kontrolle_gestartet.
	_nachweis.kontrolle_nicht_ermittelt(100, id, NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.BEREIT)
	assert_array(_nachweis.fenster_zu(100).zustandsfolge).is_equal([Z.OFFEN, Z.WARTET, Z.WIRD_GERECHNET, Z.BEREIT])


func test_ac3_kontrolle_gestartet_vor_gesichertem_hauptwert_wird_ignoriert() -> void:
	var id: int = _oeffnen(100)
	_nachweis.kontrolle_gestartet(100, id, 1)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.OFFEN)


# Story 023: Nach dem Laden kommt die Meldung vor dem wiedergegebenen Fensterende (ADR-0015 Lücke 4, Regel 8).
func test_gestartet_vor_dem_fensterende_ergibt_am_ende_wird_gerechnet() -> void:
	var id: int = _oeffnen(100)
	_nachweis.kontrolle_gestartet(100, id, 1)
	_ende_festlegen(100)
	_ende(100)
	assert_int(_nachweis.eintrag_zustand(id)).is_equal(Z.WIRD_GERECHNET)
	assert_array(_nachweis.fenster_zu(100).zustandsfolge).is_equal([Z.OFFEN, Z.WARTET, Z.WIRD_GERECHNET])


func test_ac3_zurueckstellen_wegen_drosselung_laesst_wartet_und_wird_gerechnet_stehen() -> void:
	# Die Drosselung meldet dem Nachweis nichts; andere Aufrufe (anderes Fenster, Grenzen, Begrenzen) ändern die Zustände nicht.
	var id1: int = _oeffnen(100)
	_ende_festlegen(100)
	_ende(100)
	var id2: int = _oeffnen(20_000)
	_ende_festlegen(20_000)
	_ende(20_000)
	_nachweis.kontrolle_gestartet(20_000, id2, 1)
	_nachweis.naechste_grenze_s()
	_nachweis.fenster_begrenzen()
	assert_int(_nachweis.eintrag_zustand(id1)).is_equal(Z.WARTET)
	assert_int(_nachweis.eintrag_zustand(id2)).is_equal(Z.WIRD_GERECHNET)
