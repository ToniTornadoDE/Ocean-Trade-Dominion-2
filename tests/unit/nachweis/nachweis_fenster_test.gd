## Nachweis Story 008: Fensterlebenslauf und Sichern des Hauptwerts (ADR-0006 §3, GDD Regel 1, AC-55 letzter Satz).
## Nur Werte im Speicher, kein Kern, keine Datei; die Port-Methoden werden direkt gerufen.
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")
const NwEchtform = preload("res://tests/support/nachweis/nw_echtform.gd")

const T_Z: int = 1_000
const LOG_ZW: int = 40
const MAX_S: int = 172_800
const ZIEL_S: int = 50_000
const ERL_Z: int = 100_000
const ERL_ENDE: int = 900_000

var _nachweis: Nachweis
var _wa: NwWa
var _sr: NwEchtform.SchiffeEcht
var _max_s: int = MAX_S
var _naechste_id: int = 0


func before_test() -> void:
	_naechste_id = 0
	_max_s = MAX_S
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	_nachweis = Nachweis.new()
	_nachweis.fenster_max_quelle_setzen(func() -> int: return _max_s)


func _register(laufzeit_s: int) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(Nw1.VERLAUF_HAUPT)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	return LesesichtRegister.new(Spielzeit.new(laufzeit_s), systeme)


func _erloes(t: int, wert: int) -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, WirtschaftLesesicht.ART_ERLOES, t, wert)


## Zwischenstand bei [param t_z] und Annahme eines Eingriffs mit dem Log-Index des Zwischenstands.
func _fenster_oeffnen(t_z: int = T_Z, log_index: int = LOG_ZW) -> Kommando:
	_erloes(t_z, ERL_Z)
	_nachweis.zwischenstand_angelegt(t_z, log_index, _register(t_z))
	return _annehmen(log_index, t_z)


func _annehmen(log_index: int, zeit: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = Nw1.BESITZER_SPIELER
	k.nutzdaten = {"linie": Nw1.LINIE_A, "stufe": 0}
	_naechste_id += 1
	k.eingriff_id = _naechste_id
	_nachweis.kommando_angenommen(k, log_index, zeit, Wirkung.new(), _register(zeit))
	return k


# AC-1
func test_zwischenstand_ohne_annahme_oeffnet_kein_fenster() -> void:
	_erloes(T_Z, ERL_Z)
	_nachweis.zwischenstand_angelegt(T_Z, LOG_ZW, _register(T_Z))
	assert_object(_nachweis.fenster_zu(T_Z)).is_null()
	assert_int(_nachweis.naechste_grenze_s()).is_equal(-1)


func test_annahme_oeffnet_fenster_mit_werten_am_zwischenstand() -> void:
	_fenster_oeffnen()
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_object(f).is_not_null()
	assert_int(f.t_z).is_equal(T_Z)
	assert_int(f.zwischen.erloes).is_equal(ERL_Z)
	assert_int(f.zwischen.t_s).is_equal(T_Z)
	assert_bool(f.ist_gesichert()).is_false()


func test_annahme_mit_anderem_log_index_oeffnet_kein_fenster() -> void:
	_erloes(T_Z, ERL_Z)
	_nachweis.zwischenstand_angelegt(T_Z, LOG_ZW, _register(T_Z))
	_annehmen(LOG_ZW + 1, T_Z)
	assert_object(_nachweis.fenster_zu(T_Z)).is_null()


func test_zwei_eingriffe_im_selben_besuch_oeffnen_ein_fenster() -> void:
	_fenster_oeffnen()
	_annehmen(LOG_ZW + 1, T_Z + 60)
	assert_int(_nachweis.fenster_anzahl()).is_equal(1)


# AC-2
func test_form_a_sichert_den_hauptwert_bei_t_ende() -> void:
	_fenster_oeffnen()
	_erloes(ZIEL_S, ERL_ENDE)
	_nachweis.zielzeit_bestaetigt(ZIEL_S)
	_nachweis.fensterende_erreicht(ZIEL_S, -1, _register(ZIEL_S))
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_bool(f.ist_gesichert()).is_true()
	assert_int(f.haupt.erloes).is_equal(ERL_ENDE)
	assert_int(f.haupt.t_s).is_equal(ZIEL_S)
	assert_int(f.ende_s).is_equal(ZIEL_S)


func test_form_b_sichert_bei_t_und_setzt_das_ende() -> void:
	_fenster_oeffnen()
	var t: int = T_Z + 5_000
	_erloes(t, ERL_ENDE)
	_nachweis.fensterende_erreicht(t, LOG_ZW + 10, _register(t))
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_bool(f.ist_gesichert()).is_true()
	assert_int(f.haupt.erloes).is_equal(ERL_ENDE)
	assert_int(f.ende_s).is_equal(t)


func test_zweiter_aufruf_und_andere_werte_aendern_den_hauptwert_nicht() -> void:
	_fenster_oeffnen()
	_erloes(ZIEL_S, ERL_ENDE)
	_nachweis.zielzeit_bestaetigt(ZIEL_S)
	_nachweis.fensterende_erreicht(ZIEL_S, -1, _register(ZIEL_S))
	_erloes(ZIEL_S, ERL_ENDE + 5)
	_nachweis.fensterende_erreicht(ZIEL_S, -1, _register(ZIEL_S))
	_erloes(ZIEL_S + 10, 5)
	_nachweis.fensterende_erreicht(ZIEL_S + 10, LOG_ZW + 10, _register(ZIEL_S + 10))
	assert_int(_nachweis.fenster_zu(T_Z).haupt.erloes).is_equal(ERL_ENDE)


func test_aufruf_ohne_offenes_fenster_ist_wirkungslos() -> void:
	_nachweis.fensterende_erreicht(ZIEL_S, -1, _register(ZIEL_S))
	_nachweis.fensterende_erreicht(ZIEL_S, LOG_ZW, _register(ZIEL_S))
	assert_int(_nachweis.fenster_anzahl()).is_equal(0)


func test_form_a_mit_fremdem_t_ende_sichert_nicht() -> void:
	_fenster_oeffnen()
	_nachweis.zielzeit_bestaetigt(ZIEL_S)
	_nachweis.fensterende_erreicht(ZIEL_S + 1, -1, _register(ZIEL_S + 1))
	assert_bool(_nachweis.fenster_zu(T_Z).ist_gesichert()).is_false()


func test_ohne_sichten_wird_ungueltig_gesichert_und_nie_geschaetzt() -> void:
	_fenster_oeffnen()
	_nachweis.zielzeit_bestaetigt(ZIEL_S)
	_nachweis.fensterende_erreicht(ZIEL_S, -1, null)
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_bool(f.ist_gesichert()).is_true()
	assert_bool(f.haupt.gueltig).is_false()


# AC-3
func test_zielzeit_setzt_t_ende_nur_einmal() -> void:
	_fenster_oeffnen()
	_nachweis.zielzeit_bestaetigt(ZIEL_S)
	_nachweis.zielzeit_bestaetigt(ZIEL_S + 9_000)
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_int(f.ende_s).is_equal(ZIEL_S)
	assert_bool(f.ende_fest()).is_true()
	assert_int(_nachweis.naechste_grenze_s()).is_equal(ZIEL_S)


func test_zielzeit_nach_dem_sichern_aendert_nichts() -> void:
	_fenster_oeffnen()
	_erloes(ZIEL_S, ERL_ENDE)
	_nachweis.zielzeit_bestaetigt(ZIEL_S)
	_nachweis.fensterende_erreicht(ZIEL_S, -1, _register(ZIEL_S))
	_nachweis.zielzeit_bestaetigt(ZIEL_S + 100)
	assert_int(_nachweis.fenster_zu(T_Z).ende_s).is_equal(ZIEL_S)
	assert_int(_nachweis.fenster_zu(T_Z).haupt.erloes).is_equal(ERL_ENDE)


func test_alter_wert_mit_t_ziel_kleiner_gleich_t_z_trifft_kein_spaeter_geoeffnetes_fenster() -> void:
	_nachweis.zielzeit_bestaetigt(T_Z)
	_fenster_oeffnen()
	assert_bool(_nachweis.fenster_zu(T_Z).ende_fest()).is_false()
	_nachweis.zielzeit_bestaetigt(T_Z)
	assert_bool(_nachweis.fenster_zu(T_Z).ende_fest()).is_false()
	_nachweis.zielzeit_bestaetigt(T_Z - 5)
	assert_bool(_nachweis.fenster_zu(T_Z).ende_fest()).is_false()
	assert_int(_nachweis.naechste_grenze_s()).is_equal(T_Z + MAX_S)


# AC-4
func test_grenze_aus_t_z_plus_festgeschriebenem_max() -> void:
	_fenster_oeffnen()
	_max_s = 5
	assert_int(_nachweis.naechste_grenze_s()).is_equal(T_Z + MAX_S)


func test_grenze_ist_das_kleinste_t_ende_und_entfaellt_nach_dem_sichern() -> void:
	_fenster_oeffnen()
	_nachweis.zielzeit_bestaetigt(ZIEL_S)
	assert_int(_nachweis.naechste_grenze_s()).is_equal(ZIEL_S)
	_nachweis.fensterende_erreicht(ZIEL_S, -1, _register(ZIEL_S))
	assert_int(_nachweis.naechste_grenze_s()).is_equal(-1)
	# Ein zweites Fenster: dessen Grenze zählt, das gesicherte nicht.
	_fenster_oeffnen(ZIEL_S + 100, LOG_ZW + 20)
	assert_int(_nachweis.naechste_grenze_s()).is_equal(ZIEL_S + 100 + MAX_S)


func test_ohne_quelle_fuer_fenster_max_gibt_es_keine_implizite_grenze() -> void:
	_nachweis = Nachweis.new()
	_fenster_oeffnen()
	assert_int(_nachweis.naechste_grenze_s()).is_equal(-1)
	_nachweis.zielzeit_bestaetigt(ZIEL_S)
	assert_int(_nachweis.naechste_grenze_s()).is_equal(ZIEL_S)


func test_zuruecksetzen_leert_die_fenster() -> void:
	_fenster_oeffnen()
	_nachweis.zuruecksetzen(null)
	assert_int(_nachweis.fenster_anzahl()).is_equal(0)
	assert_int(_nachweis.naechste_grenze_s()).is_equal(-1)


# Review 1: Form (b) vor einer bestätigten Zielzeit: Hauptwert-Sekunde und Fensterende fallen nie auseinander.
func test_form_b_vor_der_zielzeit_setzt_das_ende_auf_die_messsekunde() -> void:
	_fenster_oeffnen()
	_nachweis.zielzeit_bestaetigt(ZIEL_S)
	var t: int = T_Z + 5_000
	_erloes(t, ERL_ENDE)
	_nachweis.fensterende_erreicht(t, LOG_ZW + 10, _register(t))
	var f: NachweisFenster = _nachweis.fenster_zu(T_Z)
	assert_bool(f.ist_gesichert()).is_true()
	assert_int(f.haupt.t_s).is_equal(t)
	assert_int(f.ende_s).is_equal(t)
	assert_int(_nachweis.naechste_grenze_s()).is_equal(-1)


# Review 2: Annahme des Kerns, höchstens ein offenes Fenster ohne festes Ende; gälten mehrere, träfe es das älteste.
func test_zielzeit_trifft_bei_mehreren_passenden_fenstern_das_aelteste() -> void:
	_fenster_oeffnen()
	_fenster_oeffnen(T_Z + 500, LOG_ZW + 20)
	_nachweis.zielzeit_bestaetigt(ZIEL_S)
	assert_int(_nachweis.fenster_zu(T_Z).ende_s).is_equal(ZIEL_S)
	assert_bool(_nachweis.fenster_zu(T_Z + 500).ende_fest()).is_false()


# Review 3: Zielzeit hinter t_z + max_s wird auf die Grenze geklemmt.
func test_zielzeit_hinter_der_grenze_wird_geklemmt() -> void:
	_fenster_oeffnen()
	_nachweis.zielzeit_bestaetigt(T_Z + MAX_S + 9_000)
	assert_int(_nachweis.fenster_zu(T_Z).ende_s).is_equal(T_Z + MAX_S)
	assert_int(_nachweis.naechste_grenze_s()).is_equal(T_Z + MAX_S)


# Review 4: Liefert die Quelle von fenster_max_s keine Ganzzahl, gibt es einen Fehler und kein Fenster.
func test_ungueltige_quelle_von_fenster_max_meldet_fehler_und_legt_kein_fenster_an() -> void:
	var fehler: FehlerPort = FehlerPort.new()
	_nachweis.fehler_setzen(fehler)
	_nachweis.fenster_max_quelle_setzen(func() -> Variant: return "viel")
	_fenster_oeffnen()
	assert_int(_nachweis.fenster_anzahl()).is_equal(0)
	assert_int(fehler.wert()).is_equal(1)
	assert_str(String(fehler.erste_art())).is_equal(String(Nachweis.ART_FENSTER_MAX_UNGUELTIG))
	assert_int(_nachweis.naechste_grenze_s()).is_equal(-1)
