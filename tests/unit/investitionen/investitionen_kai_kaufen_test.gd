## Prüft `kai_kaufen` mit Zielzahl, Kaufpreis und ohne Rückbau (Investitionen Story 009; GDD Regeln 2, 7, 13,
## Kommandotabelle; AC-20, AC-27 Zeilen `kai_kaufen`; ADR-0005 §4, §8). Doubles aus Story 004, kein Kern, keine Dateien.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const IN0: Dictionary = {
	&"linie_preis": 2000000, &"kai_preis": 3000000, &"region_basis": 6000000, &"region_faktor_pm": 1800,
	&"start_takt_stufe": 0, &"stil_min_linien": 4, &"stil_min_haefen": 4, &"stil_direkt_max_pm": 400,
	&"stil_hub_min_pm": 650, &"kais_max": 4, &"startladung_teu": 0,
}
const KAI: int = 3_000_000

var _g: Szenario.Geruest
var _huelle: Investitionen
var _zaehler: Fehlerzaehler


func before_test() -> void:
	_g = Szenario.geruest_bauen()
	var start_kais: Array[int] = [1, 1, 1, 1]
	var p: InvestitionenRegeldaten.Pruefung = InvestitionenRegeldaten.pruefen(IN0, 6, start_kais, 4, 12, 120)
	assert_array(p.fehler).is_empty()
	_huelle = Investitionen.new([1, 2], p.regeldaten, null)
	_zaehler = Fehlerzaehler.new()
	_huelle.fehler_port_setzen(FehlerPort.new(_zaehler))
	_g.verdrahten(_huelle)


func _abschnitt(huelle: Investitionen) -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	huelle.abschnitt_schreiben(schreiber)
	return schreiber.werte().duplicate(true)


func _kauf(hafen: int, zahl: int, preis: int = -1, besitzer: int = 1) -> Kommando:
	var aktuell: int = _g.engpass.kais_von(hafen)  # nur für den Sollpreis des Tests
	var soll: int = preis if preis >= 0 else KAI * (zahl - aktuell)
	return Szenario.kommando(Szenario.T_W + 10_800, besitzer, &"kai_kaufen", Investitionen.kai_nutzdaten(hafen, zahl, soll))


func test_huelle_meldet_kai_kaufen_an() -> void:
	assert_array(_huelle.kommandoarten()).is_equal([&"schiff_kaufen", &"linie_kaufen", &"region_erschliessen", &"kai_kaufen"])


func test_nutzdaten_tragen_weder_quelle_noch_eingriffs_id() -> void:
	var nutz: Dictionary = Investitionen.kai_nutzdaten(3, 2, KAI)
	assert_int(nutz[Investitionen.NUTZ_HAFEN] as int).is_equal(3)
	assert_int(nutz[Investitionen.NUTZ_ZAHL] as int).is_equal(2)
	assert_int(nutz[Investitionen.NUTZ_KAUFPREIS] as int).is_equal(KAI)
	assert_bool(nutz.has(InvestitionenKauf.NUTZ_STAMM_NEU)).is_false()
	assert_bool(nutz.has(KommandoDienst.NUTZ_EINGRIFF)).is_false()


# --- AC-20 ---

func test_ac20_kauf_von_eins_auf_drei_kais_zahlt_sechs_millionen() -> void:
	var w: Wirkung = _huelle.kommando_anwenden(_kauf(3, 3))
	assert_int(w.betrag).is_equal(6_000_000)
	assert_int(w.alter_wert).is_equal(0)
	assert_int(_g.wirtschaft.kasse(1)).is_equal(4_000_000)
	assert_array(_g.protokoll.namen()).is_equal([&"kais_setzen_pruefen", &"kais_setzen_zuwachs", &"kais_setzen_zuwachs", &"kauf_pruefen", &"kais_setzen_zuwachs", &"kauf_buchen", &"kais_setzen"])
	assert_array(_g.protokoll.argumente_von(&"kauf_buchen")).is_equal([1, 6_000_000, Investitionen.KAUFART_KAI, 0])
	assert_array(_g.protokoll.argumente_von(&"kais_setzen")).is_equal([1, 3, 3])
	assert_int(_zaehler.wert).is_equal(0)


func test_ac20_danach_lehnen_gleiche_oder_kleinere_zahlen_ab_und_fuenf_ist_ungueltig() -> void:
	_g.engpass.kais[3] = 3
	for zahl: int in [3, 2, 0]:
		assert_str(String(_huelle.kommando_pruefen(_kauf(3, zahl, KAI)).grund)).is_equal("kein_rueckbau")
	_g.engpass.pruefgrund = &"kais_ungueltig"
	assert_str(String(_huelle.kommando_pruefen(_kauf(3, 5, KAI)).grund)).is_equal("kais_ungueltig")


func test_ac20_kasse_genau_am_preis_reicht_eine_unter_dem_preis_nicht() -> void:
	_g.engpass.kais[3] = 3
	_g.wirtschaft.kassen[1] = 2_999_999
	assert_str(String(_huelle.kommando_pruefen(_kauf(3, 4)).grund)).is_equal("kasse_reicht_nicht")
	_g.wirtschaft.kassen[1] = 3_000_000
	assert_bool(_huelle.kommando_pruefen(_kauf(3, 4)).angenommen).is_true()
	assert_int(_huelle.kommando_anwenden(_kauf(3, 4)).betrag).is_equal(KAI)
	assert_int(_g.wirtschaft.kasse(1)).is_equal(0)


func test_ac20_kais_max_gesenkt_bestand_bleibt_und_fuenf_ist_ungueltig() -> void:
	# Bestand 4 über der neuen Grenze 3: nichts wird zurückgebaut; Engpass nennt für 5 `kais_ungueltig`.
	_g.engpass.kais[3] = 4
	_g.engpass.pruefgrund = &"kais_ungueltig"
	assert_str(String(_huelle.kommando_pruefen(_kauf(3, 5, KAI)).grund)).is_equal("kais_ungueltig")
	assert_str(String(_huelle.kommando_pruefen(_kauf(3, 4, KAI)).grund)).is_equal("kein_rueckbau")
	assert_int(_g.protokoll.anzahl(&"kais_setzen")).is_equal(0)


# --- AC-27, Zeilen kai_kaufen ---

func test_ac27_pruefkette_je_grund_ein_fall() -> void:
	var faelle: Array[Dictionary] = [
		{&"nutz": {Investitionen.NUTZ_ZAHL: 2, Investitionen.NUTZ_KAUFPREIS: KAI}, &"grund": "nutzdaten_ungueltig"},
		{&"nutz": {Investitionen.NUTZ_HAFEN: "1", Investitionen.NUTZ_ZAHL: 2, Investitionen.NUTZ_KAUFPREIS: KAI},
				&"grund": "nutzdaten_ungueltig"},
		{&"nutz": {Investitionen.NUTZ_HAFEN: 1, Investitionen.NUTZ_KAUFPREIS: KAI}, &"grund": "nutzdaten_ungueltig"},
		{&"nutz": {Investitionen.NUTZ_HAFEN: 1, Investitionen.NUTZ_ZAHL: 2}, &"grund": "nutzdaten_ungueltig"},
		{&"ziel": &"hafen_unbekannt", &"hafen": 99, &"zahl": 2, &"kasse": 0, &"grund": "hafen_unbekannt"},
		{&"hafen": 1, &"zahl": 1, &"kasse": 0, &"grund": "kein_rueckbau"},
		{&"ziel": &"kais_ungueltig", &"hafen": 1, &"zahl": 5, &"kasse": 0, &"grund": "kais_ungueltig"},
		{&"hafen": 1, &"zahl": 2, &"preis": KAI - 1, &"kasse": 0, &"grund": "preis_abweichend"},
		{&"hafen": 1, &"zahl": 2, &"kasse": KAI - 1, &"grund": "kasse_reicht_nicht"},
	]
	for fall: Dictionary in faelle:
		before_test()
		_g.engpass.pruefgrund = fall.get(&"ziel", &"ok")
		_g.wirtschaft.kassen[1] = fall.get(&"kasse", 10_000_000)
		var nutz: Dictionary = fall.get(&"nutz", Investitionen.kai_nutzdaten(
				fall.get(&"hafen", 1) as int, fall.get(&"zahl", 2) as int, fall.get(&"preis", KAI) as int))
		var k: Kommando = Szenario.kommando(Szenario.T_W, 1, &"kai_kaufen", nutz)
		var vorher: Array = _abschnitt(_huelle)
		var e: PruefErgebnis = _huelle.kommando_pruefen(k)
		assert_bool(e.angenommen).is_false()
		assert_str(String(e.grund)).is_equal(fall[&"grund"])
		assert_int(_zaehler.wert).is_equal(0)
		assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
		assert_int(_g.protokoll.anzahl(&"kais_setzen")).is_equal(0)
		assert_int(_g.wirtschaft.kasse(1)).is_equal(fall.get(&"kasse", 10_000_000))
		assert_array(_abschnitt(_huelle)).is_equal(vorher)


func test_zwei_verstoesse_hafen_vor_rueckbau_vor_engpass_vor_preis_vor_kasse() -> void:
	# Hafen unbekannt und Zahl nicht über dem Bestand: hafen_unbekannt gilt.
	_g.engpass.pruefgrund = &"hafen_unbekannt"
	_g.wirtschaft.kassen[1] = 0
	assert_str(String(_huelle.kommando_pruefen(_kauf(99, 1, 7)).grund)).is_equal("hafen_unbekannt")
	# Rückbau und ungültige Zahl: kein_rueckbau gilt, weil es vor den übrigen Gründen von Engpass kommt.
	_g.engpass.pruefgrund = &"kais_ungueltig"
	assert_str(String(_huelle.kommando_pruefen(_kauf(1, 0, 7)).grund)).is_equal("kein_rueckbau")
	# Ungültige Zahl und falscher Preis: Engpass vor dem Preis.
	assert_str(String(_huelle.kommando_pruefen(_kauf(1, 5, 7)).grund)).is_equal("kais_ungueltig")
	# Falscher Preis und Kasse 0: preis_abweichend vor der Kasse, kauf_pruefen läuft nicht.
	_g.engpass.pruefgrund = &"ok"
	_g.protokoll.leeren()
	assert_str(String(_huelle.kommando_pruefen(_kauf(1, 2, 7)).grund)).is_equal("preis_abweichend")
	assert_int(_g.protokoll.anzahl(&"kauf_pruefen")).is_equal(0)
	# Ungültige Nutzdaten vor Engpass: dessen Teilprüfung läuft nicht.
	_g.protokoll.leeren()
	var kaputt: Kommando = Szenario.kommando(1, 1, &"kai_kaufen", {Investitionen.NUTZ_HAFEN: 1})
	assert_str(String(_huelle.kommando_pruefen(kaputt).grund)).is_equal("nutzdaten_ungueltig")
	assert_int(_g.protokoll.aufrufe.size()).is_equal(0)


func test_pruefung_ist_wirkungsfrei() -> void:
	var vorher: Array = _abschnitt(_huelle)
	assert_bool(_huelle.kommando_pruefen(_kauf(1, 2)).angenommen).is_true()
	assert_array(_g.protokoll.namen()).is_equal([&"kais_setzen_pruefen", &"kais_setzen_zuwachs", &"kais_setzen_zuwachs", &"kauf_pruefen"])
	assert_int(_g.wirtschaft.kasse(1)).is_equal(10_000_000)
	assert_array(_g.wirtschaft.gebucht).is_empty()
	assert_array(_abschnitt(_huelle)).is_equal(vorher)
	assert_int(_zaehler.wert).is_equal(0)


func test_ablehnung_in_der_wirkung_aendert_nichts_und_zaehlt_e_nur_beim_spieler() -> void:
	_g.wirtschaft.kassen[1] = KAI - 1
	_g.wirtschaft.kassen[2] = KAI - 1
	var vorher: Array = _abschnitt(_huelle)
	assert_int(_huelle.kommando_anwenden(_kauf(1, 2, KAI, 2)).betrag).is_equal(0)
	assert_int(_zaehler.wert).is_equal(0)
	assert_int(_huelle.kommando_anwenden(_kauf(1, 2)).betrag).is_equal(0)
	assert_int(_zaehler.wert).is_equal(1)
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
	assert_int(_g.protokoll.anzahl(&"kais_setzen")).is_equal(0)
	assert_int(_g.wirtschaft.kasse(1)).is_equal(KAI - 1)
	assert_array(_abschnitt(_huelle)).is_equal(vorher)


func test_abweichender_preis_wird_nie_gebucht() -> void:
	assert_int(_huelle.kommando_anwenden(_kauf(1, 2, KAI + 1)).betrag).is_equal(0)
	assert_array(_g.wirtschaft.gebucht).is_empty()
	assert_int(_g.protokoll.anzahl(&"kais_setzen")).is_equal(0)
	assert_int(_zaehler.wert).is_equal(1)


func test_ki_kauf_wirkt_wie_der_des_spielers_ohne_quelle() -> void:
	var w: Wirkung = _huelle.kommando_anwenden(_kauf(3, 2, KAI, 2))
	assert_int(w.betrag).is_equal(KAI)
	assert_int(_g.wirtschaft.kasse(2)).is_equal(7_000_000)
	assert_array(_g.protokoll.argumente_von(&"kais_setzen")).is_equal([2, 3, 2])


func test_ohne_regeldaten_lautet_der_grund_regeldaten_fehlen() -> void:
	var huelle: Investitionen = Investitionen.new([1])
	_g.verdrahten(huelle)
	assert_str(String(huelle.kommando_pruefen(_kauf(1, 2)).grund)).is_equal("regeldaten_fehlen")


func test_ohne_engpass_im_register_bleibt_der_rahmen_aus() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	var angebot: Dictionary = g.angebot()
	angebot.erase(ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"))
	var register: ApiRegister = ApiRegister.new(&"investitionen", angebot)
	var huelle: Investitionen = Investitionen.new([1])
	var zaehler: Fehlerzaehler = Fehlerzaehler.new()
	huelle.fehler_port_setzen(FehlerPort.new(zaehler))
	huelle.apis_verdrahten(register)
	assert_str(register.fehler()).contains("EngpassApi")
	assert_str(String(huelle.kommando_pruefen(_kauf(1, 2)).grund)).is_equal("nicht_verdrahtet")
	assert_int(huelle.kommando_anwenden(_kauf(1, 2)).betrag).is_equal(0)
	assert_int(zaehler.wert).is_equal(1)
