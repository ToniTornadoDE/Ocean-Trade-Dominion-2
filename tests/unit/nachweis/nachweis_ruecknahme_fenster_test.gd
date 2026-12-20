## Nachweis Story 017: Rücknahme im fertigen Fenster (GDD AC-39, AC-40; AC-1 bis AC-3 der Story). Nur Werte im Speicher,
## kein Kern, keine Datei. Die Rücknahme wird aus den Einträgen abgeleitet und steht nicht in den Fensterdaten.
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
const TAKT_12H: int = 43_200
const TAKT_24H: int = 86_400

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
	_eingaben = NachweisFertigstellen.FertigEingaben.new()
	_eingaben.messpunkte_s = Nw1.MESSPUNKTE_S
	_eingaben.bk_min = Nw1.BETRIEBSKOSTEN_TAG_K
	_eingaben.erloes_grund = 5_250
	_eingaben.n_je_klasse = [3]
	_eingaben.kosten_tag_je_klasse = [Nw1.BETRIEBSKOSTEN_TAG_K]
	_nachweis = Nachweis.new(KontrollPlaner.new(), [TAKT_12H, TAKT_24H], {&"fach": [&"a", &"b"]})
	_nachweis.fehler_setzen(_fehler)
	_nachweis.schwellen_quelle_setzen(func() -> Array[int]: return _pm)
	_nachweis.stellschrauben_setzen(NachweisStellschrauben.new(200, 1000, 500, 21))


func _register(t_s: int, verlauf: int = Nw1.VERLAUF_HAUPT) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(verlauf)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	return LesesichtRegister.new(Spielzeit.new(t_s), systeme)


## Nimmt einen Takt-Eingriff an: Linie [param linie], Stufe 0 = 12 h, Stufe 1 = 24 h, alter Wert [param alt_s].
func _takt(id: int, linie: int, stufe: int, alt_s: int, zeit: int) -> void:
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = Nw1.BESITZER_SPIELER
	k.nutzdaten = {"linie": linie, "stufe": stufe}
	k.eingriff_id = id
	var w: Wirkung = Wirkung.new()
	w.alter_wert = alt_s
	_nachweis.kommando_angenommen(k, id - 1, zeit, w, _register(zeit))


## Zwei Eingriffe im Fenster; E1 24 h auf 12 h auf Linie 1, 1 800 s später E2 mit den gegebenen Werten.
func _zwei(linie2: int, stufe2: int, alt2_s: int) -> void:
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	_takt(E1, 1, 0, TAKT_24H, T_Z + 1)
	_takt(E2, linie2, stufe2, alt2_s, T_Z + 1_801)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 1_000_000)
	_wa.l_setzen(E1, ERLOES, T_ENDE, 990_000)
	_wa.l_setzen(E2, ERLOES, T_ENDE, 1_200_000)
	_wa.l_setzen(OHNE_ALLE, ERLOES, T_ENDE, 1_000_000)


func _fertig(ids: Array[int] = [E1, E2, OHNE_ALLE]) -> void:
	_nachweis.fenster_zu(T_Z).sichern(NachweisMessung.messwerte_lesen(_register(T_ENDE), T_ENDE))
	for id: int in ids:
		_nachweis.kontrolle_am_halt(T_Z, id, T_ENDE, _register(T_ENDE, id))
	assert_bool(_nachweis.fenster_fertigstellen(T_Z, _eingaben)).is_true()


# AC-1 (GDD AC-39)
func test_ruecknahme_wird_erkannt() -> void:
	_zwei(1, 1, TAKT_12H)
	_fertig()
	assert_int(_nachweis.ruecknahme_von(E2)).is_equal(E1)
	assert_int(_nachweis.ruecknahme_von(E1)).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(_nachweis.zurueckgenommen_durch(E1)).is_equal(E2)
	assert_int(_nachweis.zurueckgenommen_durch(E2)).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_bool(_nachweis.fenster_hat_ruecknahme(T_Z)).is_true()


func test_ruecknahme_dauer_fuer_den_satz_ist_t2_minus_t1() -> void:
	_zwei(1, 1, TAKT_12H)
	_fertig()
	var dauer_s: int = _nachweis.eintrag_finden(E2).t_i - _nachweis.eintrag_finden(E1).t_i
	assert_int(dauer_s).is_equal(1_800)


func test_ruecknahme_erst_im_fertigen_fenster() -> void:
	_zwei(1, 1, TAKT_12H)
	assert_int(_nachweis.ruecknahme_von(E2)).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_bool(_nachweis.fenster_hat_ruecknahme(T_Z)).is_false()


# AC-2 (GDD AC-40)
func test_anderer_wert_ist_keine_ruecknahme() -> void:
	_zwei(1, 0, TAKT_12H)
	_fertig()
	assert_int(_nachweis.ruecknahme_von(E2)).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_bool(_nachweis.fenster_hat_ruecknahme(T_Z)).is_false()


func test_andere_linie_ist_keine_ruecknahme() -> void:
	_zwei(2, 1, TAKT_12H)
	_fertig()
	assert_int(_nachweis.ruecknahme_von(E2)).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_bool(_nachweis.fenster_hat_ruecknahme(T_Z)).is_false()


# AC-3
func test_jeder_eingriff_behaelt_seinen_eintrag_und_seine_zahlen() -> void:
	_zwei(1, 1, TAKT_12H)
	_fertig()
	assert_int(_nachweis.eintraege().size()).is_equal(2)
	assert_int(_nachweis.eintrag_finden(E1).ergebnis).is_equal(10_000)
	assert_int(_nachweis.eintrag_finden(E2).ergebnis).is_equal(-200_000)
	assert_int(_nachweis.fenster_zu(T_Z).rest.ergebnis).is_equal(190_000)
	assert_int(_nachweis.fenster_zu(T_Z).zusammen.ergebnis).is_equal(0)


func test_erkennung_aendert_die_fensterdaten_nicht() -> void:
	_zwei(1, 1, TAKT_12H)
	_fertig()
	var vorher: Variant = _nachweis.fensterdaten_lesen()
	_nachweis.fenster_hat_ruecknahme(T_Z)
	_nachweis.ruecknahme_von(E2)
	assert_bool(_nachweis.fensterdaten_lesen() == vorher).is_true()


func test_ruecknahme_ueberlebt_den_rundlauf_ohne_gespeichertes_feld() -> void:
	_zwei(1, 1, TAKT_12H)
	_fertig()
	var neu: Nachweis = Nachweis.new(KontrollPlaner.new(), [TAKT_12H, TAKT_24H])
	neu.zuruecksetzen(_nachweis.fensterdaten_lesen())
	assert_int(neu.ruecknahme_von(E2)).is_equal(E1)
	assert_bool(neu.fenster_hat_ruecknahme(T_Z)).is_true()


## Nimmt `anzahl` Takt-Eingriffe auf Linie 1 an, abwechselnd 12 h und 24 h, beginnend 24 h auf 12 h; Zeit je 1 800 s weiter.
func _kette(anzahl: int) -> void:
	var planer: KontrollPlaner = KontrollPlaner.new()
	planer.eingriffe_nachweis_max = 4
	planer.investitionen_nachweis_max = 1
	_nachweis.planer_quelle_setzen(func() -> KontrollPlaner: return planer)
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	for id: int in range(1, anzahl + 1):
		var auf_12h: bool = id % 2 == 1
		_takt(id, 1, 0 if auf_12h else 1, TAKT_24H if auf_12h else TAKT_12H, T_Z + 1 + (id - 1) * 1_800)
		_wa.l_setzen(id, ERLOES, T_ENDE, 1_000_000)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 1_000_000)
	_wa.l_setzen(OHNE_ALLE, ERLOES, T_ENDE, 1_000_000)
	var ids: Array[int] = [OHNE_ALLE]
	for id: int in range(1, anzahl + 1):
		ids.append(id)
	_fertig(ids)


# Kette A→B→A→B: nur benachbarte Paare zählen.
func test_kette_nur_benachbarte_paare() -> void:
	_kette(4)
	assert_int(_nachweis.ruecknahme_von(1)).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(_nachweis.ruecknahme_von(2)).is_equal(1)
	assert_int(_nachweis.ruecknahme_von(3)).is_equal(2)
	assert_int(_nachweis.ruecknahme_von(4)).is_equal(3)
	assert_int(_nachweis.zurueckgenommen_durch(1)).is_equal(2)
	assert_int(_nachweis.zurueckgenommen_durch(2)).is_equal(3)
	assert_int(_nachweis.zurueckgenommen_durch(3)).is_equal(4)
	assert_int(_nachweis.zurueckgenommen_durch(4)).is_equal(Kennungen.KEIN_EINGRIFF)


func test_mehrere_kandidaten_zaehlt_der_zuletzt_angenommene() -> void:
	# Für E4 (neuer Wert 24 h) passen E1 und E3 (alter Wert 24 h); E3 ist der zuletzt angenommene.
	_kette(4)
	assert_int(_nachweis.ruecknahme_von(4)).is_equal(3)


func test_frueherer_eintrag_ohne_platz_zaehlt_nicht() -> void:
	_zwei(1, 1, TAKT_12H)
	_fertig()
	_nachweis.eintrag_finden(E1).platz = false
	assert_int(_nachweis.ruecknahme_von(E2)).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_bool(_nachweis.fenster_hat_ruecknahme(T_Z)).is_false()


func test_spaeterer_eintrag_ohne_platz_zaehlt_nicht() -> void:
	_zwei(1, 1, TAKT_12H)
	_fertig()
	_nachweis.eintrag_finden(E2).platz = false
	assert_int(_nachweis.ruecknahme_von(E2)).is_equal(Kennungen.KEIN_EINGRIFF)


func test_grundsatz_im_fenster() -> void:
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	for id: int in [E1, E2]:
		var k: Kommando = Kommando.new()
		k.art = &"grundsatz_setzen"
		k.besitzer = Nw1.BESITZER_SPIELER
		k.nutzdaten = {"fach": "fach", "wahl": "b" if id == E1 else "a"}
		k.eingriff_id = id
		var w: Wirkung = Wirkung.new()
		w.alter_wert = 0 if id == E1 else 1
		var zeit: int = T_Z + 1 + (id - 1) * 1_800
		_nachweis.kommando_angenommen(k, id - 1, zeit, w, _register(zeit))
		_wa.l_setzen(id, ERLOES, T_ENDE, 1_000_000)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 1_000_000)
	_wa.l_setzen(OHNE_ALLE, ERLOES, T_ENDE, 1_000_000)
	_fertig()
	assert_int(_nachweis.ruecknahme_von(E2)).is_equal(E1)
	assert_bool(_nachweis.fenster_hat_ruecknahme(T_Z)).is_true()


func test_gleichstand_bei_t_i_entscheidet_der_log_index() -> void:
	_nachweis.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	_takt(E1, 1, 0, TAKT_24H, T_Z + 5)
	_takt(E2, 1, 1, TAKT_12H, T_Z + 5)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, 1_000_000)
	for id: int in [E1, E2, OHNE_ALLE]:
		_wa.l_setzen(id, ERLOES, T_ENDE, 1_000_000)
	_fertig()
	assert_int(_nachweis.eintrag_finden(E1).t_i).is_equal(_nachweis.eintrag_finden(E2).t_i)
	assert_int(_nachweis.ruecknahme_von(E2)).is_equal(E1)
	assert_int(_nachweis.ruecknahme_von(E1)).is_equal(Kennungen.KEIN_EINGRIFF)
