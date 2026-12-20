## Story nachweis/002: Testgerüst NW-1 und Doubles des Nachweises (TR-nachweis-011). Belegt AC-1 bis AC-4: das
## Netz NW-1, die benannten Testwerte, die sechs Doubles und ihren Weg durch das [LesesichtRegister].
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwAufbau = preload("res://tests/support/nachweis/nw_aufbau.gd")
const NwKern = preload("res://tests/support/nachweis/nw_kern_double.gd")
const NwFn = preload("res://tests/support/nachweis/nw_fn_double.gd")
const NwSr = preload("res://tests/support/nachweis/nw_sr_double.gd")
const NwLt = preload("res://tests/support/nachweis/nw_lt_double.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")

const T_Z: int = 100
const T_ENDE: int = T_Z + Nw1.BEISPIEL_FENSTER_S
const T_BESUCH: int = T_ENDE + 1_000

var _aufbau: NwAufbau


func before_test() -> void:
	_aufbau = NwAufbau.new()


# --- AC-1: Netz NW-1 -------------------------------------------------------------------------------------------

func test_ac1_besitzer_und_linien() -> void:
	assert_bool(Nw1.BESITZER_SPIELER != Nw1.BESITZER_KI).is_true()
	assert_int(Nw1.bahn(Nw1.LINIE_A).size()).is_equal(2)
	assert_int(Nw1.bahn(Nw1.LINIE_B)[0]).is_equal(Nw1.bahn(Nw1.LINIE_A)[1])
	assert_int(Nw1.umlauf_s(Nw1.LINIE_A)).is_equal(Nw1.UMLAUF_A_S)
	assert_array(Nw1.linien_von(Nw1.BESITZER_SPIELER)).is_equal([Nw1.LINIE_A, Nw1.LINIE_B])
	assert_array(Nw1.linien_von(Nw1.BESITZER_KI)).is_empty()


func test_ac1_klassen_und_bk_min() -> void:
	var kosten: Dictionary[StringName, int] = Nw1.betriebskosten_tag()
	assert_int(kosten[Nw1.KLASSE_K]).is_equal(Nw1.BETRIEBSKOSTEN_TAG_K)
	assert_bool(kosten[Nw1.KLASSE_H] > kosten[Nw1.KLASSE_K]).is_true()
	assert_int(Nw1.bk_min()).is_equal(Nw1.BETRIEBSKOSTEN_TAG_K)


func test_ac1_region_r_fuer_besitzer_1_nicht_erschlossen() -> void:
	assert_bool(Nw1.erschlossen(Nw1.BESITZER_SPIELER, Nw1.REGION_R)).is_false()
	assert_bool(Nw1.erschlossen(Nw1.BESITZER_KI, Nw1.REGION_R)).is_true()


# --- AC-2: Regeldaten und Messpunkte ----------------------------------------------------------------------------

func test_ac2_regeldaten_stimmen_mit_dem_gdd() -> void:
	var ist: Dictionary[StringName, int] = Nw1.regeldaten()
	assert_int(ist.size()).is_equal(Nw1.REGELDATEN_GDD.size())
	for name: StringName in Nw1.REGELDATEN_GDD:
		assert_int(Nw1.regel(name)).override_failure_message(String(name)).is_equal(Nw1.REGELDATEN_GDD[name])


func test_ac2_messpunkte_und_unbekannter_name() -> void:
	assert_int(Nw1.MESSPUNKTE_S.size()).is_equal(5)
	assert_int(Nw1.MESSPUNKTE_S[4]).is_equal(Nw1.FENSTER_MAX_S)
	assert_int(Nw1.regel(&"gibt_es_nicht")).is_equal(-1)


# --- AC-3: Doubles ----------------------------------------------------------------------------------------------

func test_ac3_wa_double_formel_s_plus_z_plus_l() -> void:
	var t: int = Nw1.FENSTER_MIN_S
	_aufbau.wa.s_setzen(Nw1.VERLAUF_HAUPT, NwWa.ART_ERLOES, Nw1.BEISPIEL_S_ERLOES)
	_aufbau.wa.zeilen_setzen(Nw1.VERLAUF_HAUPT, NwWa.ART_ERLOES, Nw1.BEISPIEL_Z_ERLOES.duplicate())
	_aufbau.wa.l_setzen(Nw1.VERLAUF_HAUPT, NwWa.ART_ERLOES, t, Nw1.BEISPIEL_ERLOES_LAUFEND)
	var sicht: WirtschaftLesesicht = _aufbau.wa.ansicht(Nw1.VERLAUF_HAUPT)
	assert_int(sicht.wert_kumuliert(NwWa.ART_ERLOES, t)).is_equal(Nw1.BEISPIEL_ERLOES_KUMULIERT)
	assert_bool(sicht.wert_gueltig(NwWa.ART_ERLOES, t)).is_true()
	_aufbau.wa.l_setzen(Nw1.VERLAUF_HAUPT, NwWa.ART_BETRIEB, t, Nw1.BEISPIEL_BETRIEB)
	assert_int(sicht.wert_kumuliert(NwWa.ART_BETRIEBSERGEBNIS, t)).is_equal(Nw1.BEISPIEL_ERLOES_KUMULIERT - Nw1.BEISPIEL_BETRIEB)


func test_ac3_wa_double_verlaeufe_getrennt() -> void:
	var t: int = Nw1.MESSPUNKTE_S[0]
	_aufbau.wa.l_setzen(Nw1.VERLAUF_HAUPT, NwWa.ART_TEU, t, Nw1.BEISPIEL_TEU_HAUPT)
	_aufbau.wa.l_setzen(1, NwWa.ART_TEU, t, Nw1.BEISPIEL_TEU_KONTROLLE)
	assert_int(_aufbau.wa.ansicht(Nw1.VERLAUF_HAUPT).wert_kumuliert(NwWa.ART_TEU, t)).is_equal(Nw1.BEISPIEL_TEU_HAUPT)
	assert_int(_aufbau.wa.ansicht(1).wert_kumuliert(NwWa.ART_TEU, t)).is_equal(Nw1.BEISPIEL_TEU_KONTROLLE)
	assert_int(_aufbau.wa.ansicht(Nw1.VERLAUF_OHNE_ALLE).wert_kumuliert(NwWa.ART_TEU, t)).is_equal(0)


func test_ac3_wa_double_vierzehn_zeilen_gehen_ein_fuenfzehnte_nicht() -> void:
	var max_zeilen: int = Nw1.PERIODEN_MAX
	var zeilen: Array[int] = []
	for i: int in max_zeilen:
		zeilen.append(10)
	assert_bool(_aufbau.wa.zeilen_setzen(Nw1.VERLAUF_HAUPT, NwWa.ART_ERLOES, zeilen)).is_true()
	assert_int(_aufbau.wa.ansicht(Nw1.VERLAUF_HAUPT).wert_kumuliert(NwWa.ART_ERLOES, 0)).is_equal(max_zeilen * 10)
	zeilen.append(10)
	assert_bool(_aufbau.wa.zeilen_setzen(Nw1.VERLAUF_HAUPT, NwWa.ART_ERLOES, zeilen)).is_false()
	assert_int(_aufbau.wa.ansicht(Nw1.VERLAUF_HAUPT).wert_kumuliert(NwWa.ART_ERLOES, 0)).is_equal(max_zeilen * 10)


func test_ac3_wa_double_jeder_summand_einzeln_saettigbar() -> void:
	var v: int = Nw1.VERLAUF_HAUPT
	var t: int = 100
	for fall: int in 3:
		var wa: NwWa = NwWa.new()
		wa.zeilen_setzen(v, NwWa.ART_ERLOES, [1, 2])
		match fall:
			0:
				wa.s_saettigen(v, NwWa.ART_ERLOES)
			1:
				assert_bool(wa.zeile_saettigen(v, NwWa.ART_ERLOES, 1)).is_true()
			2:
				wa.l_saettigen(v, NwWa.ART_ERLOES, t)
		var sicht: WirtschaftLesesicht = wa.ansicht(v)
		assert_int(sicht.wert_kumuliert(NwWa.ART_ERLOES, t)).is_equal(Nw1.INT_MAX)
		assert_bool(sicht.wert_gueltig(NwWa.ART_ERLOES, t)).is_false()
		assert_bool(sicht.wert_gueltig(NwWa.ART_BETRIEBSERGEBNIS, t)).is_false()
		assert_bool(sicht.wert_gueltig(NwWa.ART_TEU, t)).is_true()
	assert_bool(_aufbau.wa.zeile_saettigen(v, NwWa.ART_ERLOES, 5)).is_false()


func test_ac3_fn_sr_lt_doubles() -> void:
	_aufbau.fn.bestand_setzen(Nw1.VERLAUF_HAUPT, Nw1.BESITZER_SPIELER, Nw1.BEISPIEL_WARTEND_HAUPT)
	_aufbau.fn.bestand_setzen(1, Nw1.BESITZER_SPIELER, Nw1.BEISPIEL_WARTEND_KONTROLLE)
	_aufbau.sr.n_c_setzen(Nw1.VERLAUF_HAUPT, Nw1.BESITZER_SPIELER, Nw1.KLASSE_K, 3)
	_aufbau.sr.wartezeit_setzen(Nw1.VERLAUF_HAUPT, Nw1.BESITZER_SPIELER, Nw1.BEISPIEL_WARTEZEIT_S)
	_aufbau.lt.nw1_eintragen(Nw1.VERLAUF_HAUPT)
	_aufbau.lt.aufgeloest_setzen(Nw1.VERLAUF_HAUPT, Nw1.LINIE_B, true)
	assert_int((_aufbau.fn.ansicht(Nw1.VERLAUF_HAUPT) as NwFn).bestand_wartend(Nw1.BESITZER_SPIELER)).is_equal(Nw1.BEISPIEL_WARTEND_HAUPT)
	assert_int((_aufbau.fn.ansicht(1) as NwFn).bestand_wartend(Nw1.BESITZER_SPIELER)).is_equal(Nw1.BEISPIEL_WARTEND_KONTROLLE)
	assert_int((_aufbau.fn.ansicht(1) as NwFn).bestand_wartend(Nw1.BESITZER_KI)).is_equal(0)
	var sr: NwSr = _aufbau.sr.ansicht(Nw1.VERLAUF_HAUPT) as NwSr
	assert_int(sr.n_c(Nw1.BESITZER_SPIELER, Nw1.KLASSE_K)).is_equal(3)
	assert_int(sr.n_c(Nw1.BESITZER_SPIELER, Nw1.KLASSE_H)).is_equal(0)
	assert_int(sr.wartezeit_kai_s(Nw1.BESITZER_SPIELER)).is_equal(Nw1.BEISPIEL_WARTEZEIT_S)
	var lt: NwLt = _aufbau.lt.ansicht(Nw1.VERLAUF_HAUPT) as NwLt
	assert_int(lt.umlauf_s(Nw1.LINIE_A)).is_equal(Nw1.UMLAUF_A_S)
	assert_array(lt.bahn(Nw1.LINIE_B)).is_equal(Nw1.bahn(Nw1.LINIE_B))
	assert_bool(lt.aufgeloest(Nw1.LINIE_A)).is_false()
	assert_bool(lt.aufgeloest(Nw1.LINIE_B)).is_true()
	assert_bool((_aufbau.lt.ansicht(1) as NwLt).hat(Nw1.LINIE_A)).is_false()


func test_ac3_pg_double_eintrag_entfernbar() -> void:
	var basis: Dictionary[int, int] = {Nw1.MESSPUNKTE_S[0]: 1_000, Nw1.MESSPUNKTE_S[1]: 4_000}
	_aufbau.pg.eintrag_setzen(7, 2, basis)
	assert_bool(_aufbau.pg.hat(7)).is_true()
	assert_int(_aufbau.pg.delta(7)).is_equal(2)
	assert_array(_aufbau.pg.messpunkte(7)).is_equal([Nw1.MESSPUNKTE_S[0], Nw1.MESSPUNKTE_S[1]])
	assert_int(_aufbau.pg.erl_basis(7, Nw1.MESSPUNKTE_S[1])).is_equal(4_000)
	assert_bool(_aufbau.pg.hat_messpunkt(7, Nw1.MESSPUNKTE_S[2])).is_false()
	_aufbau.pg.eintrag_entfernen(7)
	assert_bool(_aufbau.pg.hat(7)).is_false()
	assert_array(_aufbau.pg.messpunkte(7)).is_empty()


func test_ac3_kern_double_fenster_log_und_verlaeufe() -> void:
	var kern: NwKern = NwKern.new()
	kern.fenster_anlegen(T_Z, T_ENDE)
	kern.eingriff_eintragen(1, Nw1.BESITZER_SPIELER, &"takt_setzen", 100)
	kern.eingriff_eintragen(2, Nw1.BESITZER_SPIELER, &"schiff_kaufen", 110)
	assert_int(kern.fenster_von(T_Z).t_ende).is_equal(T_ENDE)
	assert_int(kern.log[1].log_index).is_equal(1)
	assert_int(kern.log[1].eingriff_id).is_equal(2)
	assert_int(kern.log[1].besitzer).is_equal(Nw1.BESITZER_SPIELER)
	kern.kontrolle_am_halt(T_Z, 1)
	kern.kontrolle_nicht_ermittelt(T_Z, Nw1.VERLAUF_OHNE_ALLE, &"versuche_erschoepft")
	assert_bool(kern.verlauf_stand(T_Z, 1).fertig).is_true()
	assert_bool(kern.verlauf_stand(T_Z, 1).nicht_ermittelt).is_false()
	assert_bool(kern.verlauf_stand(T_Z, Nw1.VERLAUF_OHNE_ALLE).nicht_ermittelt).is_true()
	assert_str(String(kern.verlauf_stand(T_Z, Nw1.VERLAUF_OHNE_ALLE).grund)).is_equal("versuche_erschoepft")
	kern.fensterende(T_Z)
	kern.oeffnen(T_ENDE, T_ENDE)
	kern.besuchsende()
	assert_array(kern.ereignisse).is_equal([NwKern.EREIGNIS_FENSTERENDE, NwKern.EREIGNIS_OEFFNEN,
			NwKern.EREIGNIS_BESUCHSENDE])


func test_ac3_kern_double_steuert_den_port() -> void:
	var port: TestNachweis = TestNachweis.new()
	var kern: NwKern = NwKern.new()
	kern.port = port
	kern.aufbau = _aufbau
	kern.fenster_anlegen(T_Z, T_ENDE)
	kern.kontrolle_am_halt(T_Z, 1)
	kern.kontrolle_nicht_ermittelt(T_Z, Nw1.VERLAUF_OHNE_ALLE, &"zwischenstand_fehlt")
	kern.oeffnen(T_ENDE, T_BESUCH)
	assert_int(port.halt_aufrufe.size()).is_equal(1)
	assert_int(port.halt_aufrufe[0].t_z).is_equal(T_Z)
	assert_int(port.halt_aufrufe[0].ohne_eingriff).is_equal(1)
	assert_int(port.halt_aufrufe[0].t_ende).is_equal(T_ENDE)
	assert_int(port.halt_aufrufe[0].sichten.laufzeit_s()).is_equal(T_ENDE)
	assert_int(port.nicht_ermittelt_aufrufe.size()).is_equal(1)
	assert_array(port.besuch_aufrufe).is_equal([T_BESUCH])


# --- AC-4: Doubles über das Register ----------------------------------------------------------------------------

func test_ac4_doubles_ueber_das_register_lesbar() -> void:
	var t: int = Nw1.MESSPUNKTE_S[2]
	_aufbau.wa.l_setzen(Nw1.VERLAUF_HAUPT, NwWa.ART_ERLOES, t, Nw1.BEISPIEL_ERLOES_LAUFEND)
	_aufbau.fn.bestand_setzen(Nw1.VERLAUF_HAUPT, Nw1.BESITZER_SPIELER, Nw1.BEISPIEL_WARTEND_HAUPT)
	_aufbau.sr.wartezeit_setzen(Nw1.VERLAUF_HAUPT, Nw1.BESITZER_SPIELER, Nw1.BEISPIEL_WARTEZEIT_S)
	_aufbau.lt.nw1_eintragen(Nw1.VERLAUF_HAUPT)
	var register: LesesichtRegister = _aufbau.register(Nw1.VERLAUF_HAUPT, t)
	var wa: WirtschaftLesesicht = register.sicht(NwAufbau.SCHLUESSEL_WA) as WirtschaftLesesicht
	assert_object(wa).is_not_null()
	assert_int(wa.wert_kumuliert(NwWa.ART_ERLOES, t)).is_equal(Nw1.BEISPIEL_ERLOES_LAUFEND)
	assert_int(wa.snapshot_id).is_equal(-1)
	assert_int(wa.gueltig_ab_s).is_equal(t)
	assert_int((register.sicht(NwAufbau.SCHLUESSEL_FN) as NwFn).bestand_wartend(Nw1.BESITZER_SPIELER)).is_equal(Nw1.BEISPIEL_WARTEND_HAUPT)
	assert_int((register.sicht(NwAufbau.SCHLUESSEL_SR) as NwSr).wartezeit_kai_s(Nw1.BESITZER_SPIELER)).is_equal(Nw1.BEISPIEL_WARTEZEIT_S)
	assert_int((register.sicht(NwAufbau.SCHLUESSEL_LT) as NwLt).umlauf_s(Nw1.LINIE_A)).is_equal(Nw1.UMLAUF_A_S)
	assert_object(register.sicht(&"unbekannt")).is_null()


func test_ac4_register_je_verlauf_liest_den_eigenen_verlauf() -> void:
	var t: int = Nw1.MESSPUNKTE_S[1]
	_aufbau.wa.l_setzen(Nw1.VERLAUF_HAUPT, NwWa.ART_TEU, t, Nw1.BEISPIEL_TEU_HAUPT)
	_aufbau.wa.l_setzen(2, NwWa.ART_TEU, t, Nw1.BEISPIEL_TEU_KONTROLLE)
	var haupt: WirtschaftLesesicht = _aufbau.register(Nw1.VERLAUF_HAUPT, t).sicht(NwAufbau.SCHLUESSEL_WA) as WirtschaftLesesicht
	var kontrolle: WirtschaftLesesicht = _aufbau.register(2, t).sicht(NwAufbau.SCHLUESSEL_WA) as WirtschaftLesesicht
	assert_int(haupt.wert_kumuliert(NwWa.ART_TEU, t)).is_equal(Nw1.BEISPIEL_TEU_HAUPT)
	assert_int(kontrolle.wert_kumuliert(NwWa.ART_TEU, t)).is_equal(Nw1.BEISPIEL_TEU_KONTROLLE)


# --- Zeitfenster der WA-Sicht, kontrolle_gestartet und Besuchsreihenfolge ----------------------------------------

func test_ac3_wa_double_zeitfenster_wie_die_echte_sicht() -> void:
	var v: int = Nw1.VERLAUF_HAUPT
	var beginn: int = Nw1.MESSPUNKTE_S[1]
	var stichtag: int = Nw1.MESSPUNKTE_S[3]
	_aufbau.wa.zeitfenster_setzen(v, beginn, stichtag)
	var sicht: WirtschaftLesesicht = _aufbau.wa.ansicht(v)
	sicht.gueltig_ab_s = Nw1.MESSPUNKTE_S[2]
	assert_bool(sicht.wert_gueltig(NwWa.ART_ERLOES, sicht.gueltig_ab_s - 1)).is_false()
	assert_bool(sicht.wert_gueltig(NwWa.ART_ERLOES, sicht.gueltig_ab_s)).is_true()
	assert_bool(sicht.wert_gueltig(NwWa.ART_ERLOES, stichtag)).is_true()
	assert_bool(sicht.wert_gueltig(NwWa.ART_ERLOES, stichtag + 1)).is_false()
	assert_int(sicht.wert_kumuliert(NwWa.ART_ERLOES, stichtag + 1)).is_equal(0)
	# Periodenbeginn nach gueltig_ab_s: davor ungültig.
	sicht.gueltig_ab_s = 0
	assert_bool(sicht.wert_gueltig(NwWa.ART_ERLOES, beginn - 1)).is_false()
	assert_bool(sicht.wert_gueltig(NwWa.ART_ERLOES, beginn)).is_true()


func test_ac3_wa_double_lesen_legt_keine_eintraege_an() -> void:
	var wa: NwWa = NwWa.new()
	var sicht: WirtschaftLesesicht = wa.ansicht(7)
	assert_int(sicht.wert_kumuliert(NwWa.ART_ERLOES, 0)).is_equal(0)
	assert_bool(wa.get("_daten").has(7)).is_false()


func test_ac3_kern_double_meldet_kontrolle_gestartet_vor_dem_halt() -> void:
	var port: TestNachweis = TestNachweis.new()
	var kern: NwKern = NwKern.new()
	kern.port = port
	kern.aufbau = _aufbau
	kern.fenster_anlegen(T_Z, T_ENDE)
	kern.kontrolle_am_halt(T_Z, 1)
	assert_array(port.reihenfolge).is_equal([&"kontrolle_gestartet", &"kontrolle_am_halt"])
	assert_int(port.gestartet_aufrufe[0]["versuch"]).is_equal(1)
	assert_int(kern.verlauf_stand(T_Z, 1).versuche).is_equal(1)
	kern.kontrolle_starten(T_Z, 2)
	kern.kontrolle_starten(T_Z, 2)
	assert_int(port.gestartet_aufrufe[2]["versuch"]).is_equal(2)


func test_ac3_kern_double_oeffnen_besuch_nur_bei_neuem_besuch_und_vor_der_zielzeit() -> void:
	var port: TestNachweis = TestNachweis.new()
	var kern: NwKern = NwKern.new()
	kern.port = port
	kern.oeffnen(T_ENDE, T_BESUCH)
	assert_array(port.reihenfolge).is_equal([&"besuch_begonnen", &"zielzeit_bestaetigt"])
	kern.oeffnen(T_ENDE, T_BESUCH, false)
	assert_array(port.reihenfolge).is_equal([&"besuch_begonnen", &"zielzeit_bestaetigt", &"zielzeit_bestaetigt"])
	assert_int(port.besuch_aufrufe.size()).is_equal(1)
