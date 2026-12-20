## Nachweis Story 006: Eintrag bei Annahme eines Eingriffs und Kontrollaufträge (GDD AC-29 bis AC-31, AC-75).
## Nur Werte im Speicher, kein Kern, keine Datei; `kommando_angenommen` wird direkt gerufen.
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")

const T_Z: int = 1_000
const T_I: int = 5_000
const STUFEN_S: Array[int] = [86_400, 43_200, 28_800]
const FAECHER: Dictionary = {
	&"am_kai": [&"zuerst_da", &"dichter_takt", &"wenig_arbeit"],
	&"beim_laden": [&"aelteste", &"direkt", &"wertvoll"],
	&"bei_stau": [&"voll_laden", &"kurz_laden"],
}

var _nachweis: Nachweis
var _naechste_id: int = 0


func before_test() -> void:
	_naechste_id = 0
	_nachweis = _bauen(Nw1.EINGRIFFE_NACHWEIS_MAX, Nw1.INVESTITIONEN_NACHWEIS_MAX)
	_nachweis.zwischenstand_angelegt(T_Z, 0, null)


func _bauen(massnahmen: int, investitionen: int) -> Nachweis:
	var planer: KontrollPlaner = KontrollPlaner.new()
	planer.eingriffe_nachweis_max = massnahmen
	planer.investitionen_nachweis_max = investitionen
	return Nachweis.new(planer, STUFEN_S, FAECHER)


func _kommando(art: StringName, nutz: Dictionary, id: int = -1, besitzer: int = Nw1.BESITZER_SPIELER) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = besitzer
	k.nutzdaten = nutz
	if id < 0:
		_naechste_id += 1
		id = _naechste_id
	k.eingriff_id = id
	return k


func _melden(k: Kommando, betrag: int = 0, zeit: int = T_I) -> Array[KontrollAuftrag]:
	var w: Wirkung = Wirkung.new()
	w.betrag = betrag
	return _nachweis.kommando_angenommen(k, k.eingriff_id * 10, zeit, w, null)


func _massnahme() -> Kommando:
	return _kommando(&"takt_setzen", {"linie": Nw1.LINIE_A, "stufe": 1})


func _kauf() -> Kommando:
	return _kommando(&"kai_kaufen", {"hafen": 2, "zahl": 2})


func test_nur_eingriffe_mit_id_bekommen_einen_eintrag() -> void:
	var eingriffe: Array[Kommando] = [
		_kommando(&"takt_setzen", {"linie": 1, "stufe": 0}),
		_kommando(&"schiffszahl_setzen", {"linie": 1, "soll": 2}),
		_kommando(&"grundsatz_setzen", {"fach": "bei_stau", "wahl": "kurz_laden"}),
		_kommando(&"linie_kaufen", {KommandoDienst.NUTZ_NEUE_QUELLEN: [7]}),
		_kommando(&"kai_kaufen", {"hafen": 2, "zahl": 2}),
		_kommando(&"linie_aufloesen", {"linie": 1}),
	]
	for k: Kommando in eingriffe:
		_melden(k)
	_melden(_kommando(&"schiff_kaufen", {}, 0))
	_melden(_kommando(&"region_erschliessen", {}, 0))
	_melden(_kommando(&"takt_setzen", {"linie": 3}, 0, Nw1.BESITZER_KI))
	_melden(_kommando(&"takt_setzen", {"linie": 3}, 99, Nw1.BESITZER_KI))
	assert_int(_nachweis.eintraege().size()).is_equal(6)
	var ids: Array[int] = []
	for e: NachweisEintrag in _nachweis.eintraege():
		ids.append(e.eingriff_id)
	assert_array(ids).is_equal([1, 2, 3, 4, 5, 6])


func test_ids_null_liefern_weder_eintrag_noch_auftrag() -> void:
	var a: Array[KontrollAuftrag] = _melden(_kommando(&"schiff_kaufen", {}, 0), 500)
	assert_array(a).is_empty()
	assert_int(_nachweis.eintraege().size()).is_equal(0)


func test_eintrag_takt_enthaelt_felder_ohne_alten_wert() -> void:
	var k: Kommando = _kommando(&"takt_setzen", {"linie": Nw1.LINIE_A, "stufe": 1})
	_melden(k)
	var e: NachweisEintrag = _nachweis.eintrag_finden(k.eingriff_id)
	assert_int(e.eingriff_id).is_equal(k.eingriff_id)
	assert_str(String(e.kommando_art)).is_equal("takt_setzen")
	assert_int(e.ziel).is_equal(Nw1.LINIE_A)
	assert_int(e.neuer_wert).is_equal(STUFEN_S[1])
	assert_int(e.alter_wert).is_equal(0)
	assert_int(e.t_i).is_equal(T_I)
	assert_int(e.log_index).is_equal(k.eingriff_id * 10)
	assert_int(e.t_z).is_equal(T_Z)
	assert_int(e.betrag).is_equal(0)
	assert_bool(e.platz).is_true()


func test_betrag_stammt_aus_der_wirkung() -> void:
	var k: Kommando = _kommando(&"linie_kaufen", {KommandoDienst.NUTZ_NEUE_QUELLEN: [7]})
	_melden(k, 2_000_000)
	var e: NachweisEintrag = _nachweis.eintrag_finden(k.eingriff_id)
	assert_int(e.betrag).is_equal(2_000_000)
	assert_int(e.ziel).is_equal(7)
	assert_int(e.neuer_wert).is_equal(0)


func test_ziele_und_neue_werte_je_art() -> void:
	var s: Kommando = _kommando(&"schiffszahl_setzen", {"linie": 2, "soll": 4})
	var g: Kommando = _kommando(&"grundsatz_setzen", {"fach": "bei_stau", "wahl": "kurz_laden"})
	var kai: Kommando = _kommando(&"kai_kaufen", {"hafen": 3, "zahl": 5})
	var a: Kommando = _kommando(&"linie_aufloesen", {"linie": 2})
	for k: Kommando in [s, g, kai, a]:
		_melden(k)
	var es: NachweisEintrag = _nachweis.eintrag_finden(s.eingriff_id)
	assert_int(es.ziel).is_equal(2)
	assert_int(es.neuer_wert).is_equal(4)
	var eg: NachweisEintrag = _nachweis.eintrag_finden(g.eingriff_id)
	assert_int(eg.ziel).is_equal(2)
	assert_int(eg.neuer_wert).is_equal(1)
	var ek: NachweisEintrag = _nachweis.eintrag_finden(kai.eingriff_id)
	assert_int(ek.ziel).is_equal(3)
	assert_int(ek.neuer_wert).is_equal(5)
	assert_int(_nachweis.eintrag_finden(a.eingriff_id).ziel).is_equal(2)


func test_unbekannte_stufe_und_unbekannter_grundsatz() -> void:
	var t: Kommando = _kommando(&"takt_setzen", {"linie": 1, "stufe": 9})
	var g: Kommando = _kommando(&"grundsatz_setzen", {"fach": "unbekannt", "wahl": "x"})
	_melden(t)
	_melden(g)
	assert_int(_nachweis.eintrag_finden(t.eingriff_id).neuer_wert).is_equal(0)
	assert_int(_nachweis.eintrag_finden(g.eingriff_id).ziel).is_equal(Nachweis.CODE_UNBEKANNT)
	assert_int(_nachweis.eintrag_finden(g.eingriff_id).neuer_wert).is_equal(Nachweis.CODE_UNBEKANNT)


func test_auftrag_traegt_die_felder_und_status_offen() -> void:
	var k: Kommando = _kommando(&"linie_kaufen", {KommandoDienst.NUTZ_NEUE_QUELLEN: [7]})
	var a: Array[KontrollAuftrag] = _melden(k, 300)
	assert_int(a.size()).is_equal(1)
	assert_int(a[0].t_z).is_equal(T_Z)
	assert_int(a[0].eingriff_id).is_equal(k.eingriff_id)
	assert_str(String(a[0].kommando_art)).is_equal("linie_kaufen")
	assert_int(a[0].ziel).is_equal(7)
	assert_int(a[0].betrag).is_equal(300)
	assert_int(a[0].alter_wert).is_equal(0)
	assert_str(String(a[0].status)).is_equal("offen")
	assert_int(a[0].versuche).is_equal(0)


func test_auftrag_ohne_alle_genau_einmal_ab_zwei_plaetzen() -> void:
	var erst: Array[KontrollAuftrag] = _melden(_massnahme())
	assert_int(erst.size()).is_equal(1)
	var zweit: Array[KontrollAuftrag] = _melden(_massnahme())
	assert_int(zweit.size()).is_equal(2)
	assert_int(zweit[1].eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(zweit[1].t_z).is_equal(T_Z)
	assert_str(String(zweit[1].status)).is_equal("offen")
	var dritt: Array[KontrollAuftrag] = _melden(_massnahme())
	assert_int(dritt.size()).is_equal(1)
	assert_int(dritt[0].eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)


func test_kontingent_massnahmen_vier_eingriffe() -> void:
	var ks: Array[Kommando] = [_massnahme(), _massnahme(), _massnahme(), _massnahme()]
	var vierte: Array[KontrollAuftrag] = []
	for k: Kommando in ks:
		vierte = _melden(k)
	for n: int in 3:
		assert_bool(_nachweis.eintrag_finden(ks[n].eingriff_id).platz).is_true()
	var e4: NachweisEintrag = _nachweis.eintrag_finden(ks[3].eingriff_id)
	assert_bool(e4.platz).is_false()
	assert_str(String(e4.grund)).is_equal("grenze_erreicht")
	assert_array(vierte).is_empty()


func test_kontingent_investitionen_getrennt_von_massnahmen() -> void:
	var e1: Kommando = _kommando(&"linie_kaufen", {KommandoDienst.NUTZ_NEUE_QUELLEN: [1]})
	var e2: Kommando = _massnahme()
	var e3: Kommando = _massnahme()
	var e4: Kommando = _massnahme()
	var e5: Kommando = _kauf()
	var e6: Kommando = _kommando(&"linie_aufloesen", {"linie": 1})
	for k: Kommando in [e1, e2, e3, e4, e5]:
		_melden(k)
	var sechster: Array[KontrollAuftrag] = _melden(e6)
	for k: Kommando in [e1, e2, e3, e4, e5]:
		assert_bool(_nachweis.eintrag_finden(k.eingriff_id).platz).is_true()
	var x: NachweisEintrag = _nachweis.eintrag_finden(e6.eingriff_id)
	assert_bool(x.platz).is_false()
	assert_str(String(x.grund)).is_equal("grenze_erreicht")
	assert_array(sechster).is_empty()


func test_plaetze_stimmen_mit_dem_planer_ueberein() -> void:
	var planer: KontrollPlaner = KontrollPlaner.new()
	planer.eingriffe_nachweis_max = 2
	planer.investitionen_nachweis_max = 1
	var n: Nachweis = Nachweis.new(planer, STUFEN_S, FAECHER)
	n.zwischenstand_angelegt(T_Z, 0, null)
	var arten: Array[StringName] = [&"takt_setzen", &"kai_kaufen", &"takt_setzen", &"takt_setzen", &"linie_kaufen"]
	var ids: Array[int] = []
	var plan_arten: Array[StringName] = []
	for art: StringName in arten:
		var k: Kommando = _kommando(art, {})
		n.kommando_angenommen(k, 0, T_I, Wirkung.new(), null)
		ids.append(k.eingriff_id)
		plan_arten.append(art)
	var erwartet: Array[int] = planer.plaene(ids, plan_arten)
	for id: int in ids:
		assert_bool(n.eintrag_finden(id).platz).is_equal(erwartet.has(id))


func test_neues_fenster_zaehlt_die_kontingente_neu() -> void:
	for n: int in 4:
		_melden(_massnahme())
	_nachweis.zwischenstand_angelegt(T_Z + 100, 99, null)
	var a: Array[KontrollAuftrag] = _melden(_massnahme())
	assert_int(a.size()).is_equal(1)
	assert_int(a[0].t_z).is_equal(T_Z + 100)
	assert_bool(_nachweis.eintraege()[4].platz).is_true()


func test_dieselbe_eingriffs_id_legt_keinen_zweiten_eintrag_an() -> void:
	var k: Kommando = _massnahme()
	_melden(k)
	assert_array(_melden(k)).is_empty()
	assert_int(_nachweis.eintraege().size()).is_equal(1)


func test_heutiger_stand_zuruecksetzen_leert_die_eintraege_ohne_persistenz() -> void:
	_melden(_massnahme())
	_nachweis.zuruecksetzen(null)
	assert_int(_nachweis.eintraege().size()).is_equal(0)
	assert_object(_nachweis.fensterdaten_lesen()).is_null()


func test_planer_quelle_hat_vorrang_und_wird_je_aufruf_gelesen() -> void:
	var planer: KontrollPlaner = KontrollPlaner.new()
	planer.eingriffe_nachweis_max = 2
	planer.investitionen_nachweis_max = 1
	var n: Nachweis = Nachweis.new()
	n.planer_quelle_setzen(func() -> KontrollPlaner: return planer)
	n.zwischenstand_angelegt(T_Z, 0, null)
	for i: int in 3:
		n.kommando_angenommen(_massnahme(), i, T_I, Wirkung.new(), null)
	assert_bool(n.eintraege()[2].platz).is_false()
	planer.eingriffe_nachweis_max = 3
	n.kommando_angenommen(_massnahme(), 3, T_I, Wirkung.new(), null)
	assert_bool(n.eintraege()[3].platz).is_false()


func test_ohne_planer_gelten_die_vorgaben() -> void:
	var n: Nachweis = Nachweis.new()
	n.zwischenstand_angelegt(T_Z, 0, null)
	for i: int in KontrollPlaner.VORGABE_EINGRIFFE + 1:
		var k: Kommando = _kommando(&"takt_setzen", {"linie": 1, "stufe": 0})
		n.kommando_angenommen(k, i, T_I, Wirkung.new(), null)
	assert_bool(n.eintraege()[KontrollPlaner.VORGABE_EINGRIFFE].platz).is_false()
