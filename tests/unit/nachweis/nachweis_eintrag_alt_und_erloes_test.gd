## Nachweis Story 007: alter Wert und `erl_ti` im Eintrag (GDD AC-31, AC-73, Regel 6, ADR-0015 Lücke 1a).
## Nur Werte im Speicher, kein Kern, keine Datei; `kommando_angenommen` wird direkt gerufen.
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")
const NwEchtform = preload("res://tests/support/nachweis/nw_echtform.gd")

const T_Z: int = 0
const T_2: int = 7_200
const ALT_TAKT_S: int = 86_400
const NEU_TAKT_STUFE: int = 1
const STUFEN_S: Array[int] = [86_400, 43_200, 28_800]
## Alter Grundsatz-Code ungleich 0, damit Kopieren und Nicht-Setzen unterscheidbar sind.
const ALT_GRUNDSATZ_CODE: int = 1
const ERL_BEI_TZ: int = 300_000
const ERL_SEIT_TZ: int = 400_000
const FAECHER: Dictionary = {&"bei_stau": [&"voll_laden", &"kurz_laden"]}

var _nachweis: Nachweis
var _wa: NwWa
var _sr: NwEchtform.SchiffeEcht
var _naechste_id: int = 0


func before_test() -> void:
	_naechste_id = 0
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	_nachweis = Nachweis.new(KontrollPlaner.new(), STUFEN_S, FAECHER)
	_nachweis.zwischenstand_angelegt(T_Z, 0, null)


func _register(laufzeit_s: int) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(Nw1.VERLAUF_HAUPT)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	return LesesichtRegister.new(Spielzeit.new(laufzeit_s), systeme)


func _kommando(art: StringName, nutz: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = Nw1.BESITZER_SPIELER
	k.nutzdaten = nutz
	_naechste_id += 1
	k.eingriff_id = _naechste_id
	return k


func _melden(k: Kommando, alt: int, zeit: int, sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
	var w: Wirkung = Wirkung.new()
	w.alter_wert = alt
	return _nachweis.kommando_angenommen(k, k.eingriff_id * 10, zeit, w, sichten)


func test_takt_setzen_traegt_den_alten_wert_in_eintrag_und_auftrag() -> void:
	var k: Kommando = _kommando(&"takt_setzen", {"linie": Nw1.LINIE_A, "stufe": NEU_TAKT_STUFE})
	var a: Array[KontrollAuftrag] = _melden(k, ALT_TAKT_S, T_2, null)
	var e: NachweisEintrag = _nachweis.eintrag_finden(k.eingriff_id)
	assert_int(e.alter_wert).is_equal(ALT_TAKT_S)
	assert_int(e.neuer_wert).is_equal(STUFEN_S[NEU_TAKT_STUFE])
	assert_int(a[0].alter_wert).is_equal(ALT_TAKT_S)


func test_schiffszahl_und_grundsatz_tragen_den_alten_wert() -> void:
	var s: Kommando = _kommando(&"schiffszahl_setzen", {"linie": 2, "soll": 4})
	var g: Kommando = _kommando(&"grundsatz_setzen", {"fach": "bei_stau", "wahl": "kurz_laden"})
	var as_: Array[KontrollAuftrag] = _melden(s, 3, T_2, null)
	var ag: Array[KontrollAuftrag] = _melden(g, ALT_GRUNDSATZ_CODE, T_2, null)
	assert_int(_nachweis.eintrag_finden(s.eingriff_id).alter_wert).is_equal(3)
	assert_int(as_[0].alter_wert).is_equal(3)
	assert_int(_nachweis.eintrag_finden(g.eingriff_id).alter_wert).is_equal(ALT_GRUNDSATZ_CODE)
	assert_int(ag[0].alter_wert).is_equal(ALT_GRUNDSATZ_CODE)


func test_ohne_wirkung_bleibt_der_alte_wert_null() -> void:
	var k: Kommando = _kommando(&"takt_setzen", {"linie": 1, "stufe": 0})
	_nachweis.kommando_angenommen(k, 1, T_2, null, null)
	assert_int(_nachweis.eintrag_finden(k.eingriff_id).alter_wert).is_equal(0)


func test_erster_eingriff_liest_erl_ti_aus_den_messwerten_der_sekunde() -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T_Z, ERL_BEI_TZ)
	var k: Kommando = _kommando(&"takt_setzen", {"linie": 1, "stufe": 0})
	_melden(k, ALT_TAKT_S, T_Z, _register(T_Z))
	var e: NachweisEintrag = _nachweis.eintrag_finden(k.eingriff_id)
	assert_int(e.erl_ti).is_equal(ERL_BEI_TZ)
	assert_bool(e.erl_ti_gueltig).is_true()


func test_spaeterer_eingriff_liest_erl_ti_in_seiner_sekunde() -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T_Z, ERL_BEI_TZ)
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T_2, ERL_BEI_TZ + ERL_SEIT_TZ)
	var e1: Kommando = _kommando(&"takt_setzen", {"linie": 1, "stufe": 0})
	var e2: Kommando = _kommando(&"takt_setzen", {"linie": 2, "stufe": 0})
	_melden(e1, ALT_TAKT_S, T_Z, _register(T_Z))
	_melden(e2, ALT_TAKT_S, T_2, _register(T_2))
	var n1: NachweisEintrag = _nachweis.eintrag_finden(e1.eingriff_id)
	var n2: NachweisEintrag = _nachweis.eintrag_finden(e2.eingriff_id)
	assert_int(n2.erl_ti - n1.erl_ti).is_equal(ERL_SEIT_TZ)
	assert_int(n2.t_i).is_equal(T_2)


func test_ohne_sichten_ist_erl_ti_ungueltig_und_nie_geschaetzt() -> void:
	var k: Kommando = _kommando(&"takt_setzen", {"linie": 1, "stufe": 0})
	_melden(k, ALT_TAKT_S, T_2, null)
	var e: NachweisEintrag = _nachweis.eintrag_finden(k.eingriff_id)
	assert_int(e.erl_ti).is_equal(0)
	assert_bool(e.erl_ti_gueltig).is_false()


func test_gesaettigter_erloes_macht_erl_ti_ungueltig() -> void:
	_wa.s_saettigen(Nw1.VERLAUF_HAUPT, &"erloes")
	var k: Kommando = _kommando(&"takt_setzen", {"linie": 1, "stufe": 0})
	_melden(k, ALT_TAKT_S, T_2, _register(T_2))
	var e: NachweisEintrag = _nachweis.eintrag_finden(k.eingriff_id)
	assert_bool(e.erl_ti_gueltig).is_false()
	assert_int(e.erl_ti).is_equal(0)


## Bewusst streng (Abweichung vom GDD): Ein gesättigter Betrieb macht auch `erl_ti` ungültig, obwohl der Erlös stimmt.
func test_nur_betrieb_gesaettigt_macht_erl_ti_ungueltig() -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T_2, ERL_SEIT_TZ)
	_wa.s_saettigen(Nw1.VERLAUF_HAUPT, &"betrieb")
	var k: Kommando = _kommando(&"takt_setzen", {"linie": 1, "stufe": 0})
	_melden(k, ALT_TAKT_S, T_2, _register(T_2))
	var e: NachweisEintrag = _nachweis.eintrag_finden(k.eingriff_id)
	assert_bool(e.erl_ti_gueltig).is_false()
	assert_int(e.erl_ti).is_equal(0)


## Bewusst streng (Abweichung vom GDD): Ohne Schiffe-Sicht gilt `erl_ti` nicht, obwohl der Erlös lesbar wäre.
func test_fehlende_schiffe_sicht_macht_erl_ti_ungueltig() -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T_2, ERL_SEIT_TZ)
	var systeme: Array[Fachsystem] = [NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(Nw1.VERLAUF_HAUPT))]
	var k: Kommando = _kommando(&"takt_setzen", {"linie": 1, "stufe": 0})
	_melden(k, ALT_TAKT_S, T_2, LesesichtRegister.new(Spielzeit.new(T_2), systeme))
	var e: NachweisEintrag = _nachweis.eintrag_finden(k.eingriff_id)
	assert_bool(e.erl_ti_gueltig).is_false()
	assert_int(e.erl_ti).is_equal(0)


func test_kauf_traegt_erl_ti_ebenfalls() -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, &"erloes", T_2, ERL_SEIT_TZ)
	var k: Kommando = _kommando(&"kai_kaufen", {"hafen": 2, "zahl": 2})
	_melden(k, 0, T_2, _register(T_2))
	assert_int(_nachweis.eintrag_finden(k.eingriff_id).erl_ti).is_equal(ERL_SEIT_TZ)
