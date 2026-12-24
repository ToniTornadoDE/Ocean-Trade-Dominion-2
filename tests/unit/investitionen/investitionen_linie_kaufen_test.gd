## Prüft `linie_kaufen` mit Kaufpreis in den Nutzdaten (Investitionen Story 008; GDD Regeln 2 bis 4, 7, Kommandotabelle;
## AC-8, AC-11 (Teil Hülle), AC-27 Zeilen `linie_kaufen`; ADR-0005 §4, §6, §8). Doubles aus Story 004, kein Kern, keine Dateien.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const IN0: Dictionary = {
	&"linie_preis": 2000000, &"kai_preis": 3000000, &"region_basis": 6000000, &"region_faktor_pm": 1800,
	&"start_takt_stufe": 0, &"stil_min_linien": 4, &"stil_min_haefen": 4, &"stil_direkt_max_pm": 400,
	&"stil_hub_min_pm": 650, &"kais_max": 4, &"startladung_teu": 0,
}
const PREIS: int = 2_000_000
const QUELLE: int = 8_388_609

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


func _kauf(haefen: Array[int], preis: int = PREIS, stufe: int = 0, besitzer: int = 1, mit_quelle: bool = true) -> Kommando:
	var nutz: Dictionary = Investitionen.linie_nutzdaten(haefen, stufe, preis)
	if mit_quelle:
		nutz[InvestitionenKauf.NUTZ_NEUE_QUELLEN] = [QUELLE]
	return Szenario.kommando(Szenario.T_W + 7200, besitzer, &"linie_kaufen", nutz)


func test_huelle_meldet_linie_kaufen_an() -> void:
	assert_array(_huelle.kommandoarten()).contains([&"linie_kaufen"])


func test_nutzdaten_tragen_eine_quellenanforderung_aber_keine_eingriffs_id() -> void:
	var nutz: Dictionary = Investitionen.linie_nutzdaten([1, 3], 2, PREIS)
	assert_int(nutz[InvestitionenKauf.NUTZ_STAMM_NEU] as int).is_equal(1)
	assert_int(nutz[Investitionen.NUTZ_KAUFPREIS] as int).is_equal(PREIS)
	assert_int(nutz[Investitionen.NUTZ_STUFE] as int).is_equal(2)
	assert_array(nutz[Investitionen.NUTZ_HAEFEN] as Array).is_equal([1, 3])
	assert_bool(nutz.has(KommandoDienst.NUTZ_EINGRIFF)).is_false()


# --- AC-8 ---

func test_ac8_wirkung_ruft_ziel_kauf_pruefen_kauf_buchen_dann_linie_anlegen() -> void:
	var w: Wirkung = _huelle.kommando_anwenden(_kauf([1, 2, 3]))
	assert_int(w.betrag).is_equal(PREIS)
	assert_array(_g.protokoll.namen()).is_equal([&"linie_anlegen_pruefen", &"kauf_pruefen", &"kauf_buchen", &"linie_anlegen"])
	assert_array(_g.protokoll.argumente_von(&"linie_anlegen_pruefen")).is_equal([1, [1, 2, 3], 0])
	assert_array(_g.protokoll.argumente_von(&"kauf_pruefen")).is_equal([1, PREIS])
	assert_array(_g.protokoll.argumente_von(&"kauf_buchen")).is_equal([1, PREIS, Investitionen.KAUFART_LINIE, 0])
	assert_array(_g.protokoll.argumente_von(&"linie_anlegen")).is_equal([QUELLE, 1, [1, 2, 3], 0, Szenario.T_W + 7200])
	assert_int(_g.wirtschaft.kasse(1)).is_equal(8_000_000)
	assert_int(_zaehler.wert).is_equal(0)


func test_pruefung_ist_wirkungsfrei() -> void:
	var vorher: Array = _abschnitt(_huelle)
	var e: PruefErgebnis = _huelle.kommando_pruefen(_kauf([1, 3], PREIS, 0, 1, false))
	assert_bool(e.angenommen).is_true()
	assert_array(_g.protokoll.namen()).is_equal([&"linie_anlegen_pruefen", &"kauf_pruefen"])
	assert_int(_g.wirtschaft.kasse(1)).is_equal(10_000_000)
	assert_array(_g.wirtschaft.gebucht).is_empty()
	assert_array(_abschnitt(_huelle)).is_equal(vorher)
	assert_int(_zaehler.wert).is_equal(0)


func test_erschlossen_prueft_das_kommando_nicht() -> void:
	# Ohne Weltdaten und ohne Erschließung: die Prüfung nennt keinen Erschließungsgrund (GDD Regel 11).
	assert_bool(_huelle.kommando_pruefen(_kauf([1, 3], PREIS, 0, 1, false)).angenommen).is_true()


# --- AC-27, Zeilen linie_kaufen ---

func test_pruefkette_je_grund_ein_fall() -> void:
	var faelle: Array[Dictionary] = [
		{&"nutz": {Investitionen.NUTZ_STUFE: 0, Investitionen.NUTZ_KAUFPREIS: PREIS}, &"grund": "nutzdaten_ungueltig"},
		{&"nutz": {Investitionen.NUTZ_HAEFEN: "1", Investitionen.NUTZ_STUFE: 0, Investitionen.NUTZ_KAUFPREIS: PREIS},
				&"grund": "nutzdaten_ungueltig"},
		{&"nutz": {Investitionen.NUTZ_HAEFEN: [1, "3"], Investitionen.NUTZ_STUFE: 0, Investitionen.NUTZ_KAUFPREIS: PREIS},
				&"grund": "nutzdaten_ungueltig"},
		{&"nutz": {Investitionen.NUTZ_HAEFEN: [1, 3], Investitionen.NUTZ_KAUFPREIS: PREIS}, &"grund": "nutzdaten_ungueltig"},
		{&"nutz": {Investitionen.NUTZ_HAEFEN: [1, 3], Investitionen.NUTZ_STUFE: 0}, &"grund": "nutzdaten_ungueltig"},
		{&"ziel": &"haefen_zahl", &"haefen": [1], &"grund": "haefen_zahl"},
		{&"ziel": &"hafen_unbekannt", &"haefen": [1, 99], &"grund": "hafen_unbekannt"},
		{&"ziel": &"linie_doppelt", &"haefen": [2, 1], &"kasse": 0, &"grund": "linie_doppelt"},
		{&"ziel": &"linien_max", &"haefen": [1, 3], &"kasse": 0, &"grund": "linien_max"},
		{&"ziel": &"takt_ungueltig", &"haefen": [1, 2, 3], &"stufe": 4, &"grund": "takt_ungueltig"},
		{&"haefen": [1, 3], &"preis": PREIS - 1, &"kasse": 0, &"grund": "preis_abweichend"},
		{&"haefen": [1, 3], &"kasse": PREIS - 1, &"grund": "kasse_reicht_nicht"},
	]
	for fall: Dictionary in faelle:
		before_test()
		_g.liniennetz.pruefgrund = fall.get(&"ziel", &"ok")
		_g.wirtschaft.kassen[1] = fall.get(&"kasse", 10_000_000)
		var nutz: Dictionary = fall.get(&"nutz", Investitionen.linie_nutzdaten(
				fall.get(&"haefen", [1, 3]) as Array, fall.get(&"stufe", 0) as int, fall.get(&"preis", PREIS) as int))
		var k: Kommando = Szenario.kommando(Szenario.T_W, 1, &"linie_kaufen", nutz)
		var vorher: Array = _abschnitt(_huelle)
		var e: PruefErgebnis = _huelle.kommando_pruefen(k)
		assert_bool(e.angenommen).is_false()
		assert_str(String(e.grund)).is_equal(fall[&"grund"])
		assert_int(_zaehler.wert).is_equal(0)
		assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
		assert_int(_g.wirtschaft.kasse(1)).is_equal(fall.get(&"kasse", 10_000_000))
		assert_array(_abschnitt(_huelle)).is_equal(vorher)


func test_ohne_quellenanforderung_lehnt_die_pruefung_ab_statt_in_der_wirkung_zu_scheitern() -> void:
	# Befund aus investitionen/016: ohne "stammobjekte_neu" legt der Kern keine `quelle` vor; die Prüfung muss das ablehnen
	# (ADR-0001, ADR-0005 §4: ein angenommenes Kommando scheitert in der Anwendung nicht).
	var falsche: Array = [null, 0, 2, -1, "1", true]
	for wert: Variant in falsche:
		var nutz: Dictionary = Investitionen.linie_nutzdaten([1, 3], 0, PREIS)
		if wert == null:
			nutz.erase(InvestitionenKauf.NUTZ_STAMM_NEU)
		else:
			nutz[InvestitionenKauf.NUTZ_STAMM_NEU] = wert
		var k: Kommando = Szenario.kommando(Szenario.T_W + 7200, 1, &"linie_kaufen", nutz)
		var vorher: Array = _abschnitt(_huelle)
		var e: PruefErgebnis = _huelle.kommando_pruefen(k)
		assert_bool(e.angenommen).is_false()
		assert_str(String(e.grund)).is_equal("nutzdaten_ungueltig")
		assert_int(_g.protokoll.anzahl(&"kauf_pruefen")).is_equal(0)
		assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
		assert_array(_abschnitt(_huelle)).is_equal(vorher)


func test_zwei_verstoesse_liniennetz_vor_preis_vor_kasse() -> void:
	# Ziel-Grund und falscher Preis: der Grund von Liniennetz gilt, kauf_pruefen läuft nicht.
	_g.liniennetz.pruefgrund = &"linie_doppelt"
	_g.wirtschaft.kassen[1] = 0
	assert_str(String(_huelle.kommando_pruefen(_kauf([2, 1], PREIS - 1, 0, 1, false)).grund)).is_equal("linie_doppelt")
	assert_int(_g.protokoll.anzahl(&"kauf_pruefen")).is_equal(0)
	# Falscher Preis und Kasse 0: preis_abweichend vor der Kasse, kauf_pruefen läuft nicht.
	_g.liniennetz.pruefgrund = &"ok"
	_g.protokoll.leeren()
	assert_str(String(_huelle.kommando_pruefen(_kauf([1, 3], PREIS - 1, 0, 1, false)).grund)).is_equal("preis_abweichend")
	assert_int(_g.protokoll.anzahl(&"kauf_pruefen")).is_equal(0)
	# Ungültige Nutzdaten vor Liniennetz: dessen Teilprüfung läuft nicht.
	_g.protokoll.leeren()
	var kaputt: Kommando = Szenario.kommando(1, 1, &"linie_kaufen", {Investitionen.NUTZ_STUFE: 0})
	assert_str(String(_huelle.kommando_pruefen(kaputt).grund)).is_equal("nutzdaten_ungueltig")
	assert_int(_g.protokoll.aufrufe.size()).is_equal(0)


func test_ablehnung_in_der_wirkung_aendert_nichts_und_zaehlt_e_nur_beim_spieler() -> void:
	_g.wirtschaft.kassen[1] = PREIS - 1
	_g.wirtschaft.kassen[2] = PREIS - 1
	_g.protokoll.leeren()
	var vorher: Array = _abschnitt(_huelle)
	assert_int(_huelle.kommando_anwenden(_kauf([1, 3], PREIS, 0, 2)).betrag).is_equal(0)
	assert_int(_zaehler.wert).is_equal(0)
	assert_int(_huelle.kommando_anwenden(_kauf([1, 3])).betrag).is_equal(0)
	assert_int(_zaehler.wert).is_equal(1)
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
	assert_int(_g.protokoll.anzahl(&"linie_anlegen")).is_equal(0)
	assert_int(_g.wirtschaft.kasse(1)).is_equal(PREIS - 1)
	assert_array(_abschnitt(_huelle)).is_equal(vorher)


func test_abweichender_preis_wird_in_der_wirkung_nie_gebucht() -> void:
	var w: Wirkung = _huelle.kommando_anwenden(_kauf([1, 3], PREIS + 1))
	assert_int(w.betrag).is_equal(0)
	assert_array(_g.wirtschaft.gebucht).is_empty()
	assert_int(_g.protokoll.anzahl(&"linie_anlegen")).is_equal(0)
	assert_int(_zaehler.wert).is_equal(1)


func test_fehlende_quelle_ist_programmfehler_ohne_buchung() -> void:
	var w: Wirkung = _huelle.kommando_anwenden(_kauf([1, 3], PREIS, 0, 1, false))
	assert_int(w.betrag).is_equal(0)
	assert_array(_g.wirtschaft.gebucht).is_empty()
	assert_int(_g.protokoll.anzahl(&"linie_anlegen")).is_equal(0)
	assert_int(_zaehler.wert).is_equal(1)


func test_ki_kauf_mit_eingriffs_id_null_wirkt_wie_der_des_spielers() -> void:
	var w: Wirkung = _huelle.kommando_anwenden(_kauf([5, 6], PREIS, 0, 2))
	assert_int(w.betrag).is_equal(PREIS)
	assert_int(_g.wirtschaft.kasse(2)).is_equal(8_000_000)
	assert_array(_g.protokoll.argumente_von(&"linie_anlegen")).is_equal([QUELLE, 2, [5, 6], 0, Szenario.T_W + 7200])


func test_ohne_liniennetz_im_register_bleibt_der_rahmen_aus_und_das_register_merkt_den_fehler() -> void:
	var g: Szenario.Geruest = Szenario.geruest_bauen()
	var angebot: Dictionary = g.angebot()
	angebot.erase(ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"))
	var register: ApiRegister = ApiRegister.new(&"investitionen", angebot)
	var huelle: Investitionen = Investitionen.new([1])
	var zaehler: Fehlerzaehler = Fehlerzaehler.new()
	huelle.fehler_port_setzen(FehlerPort.new(zaehler))
	huelle.apis_verdrahten(register)
	assert_str(register.fehler()).contains("LiniennetzApi")
	var e: PruefErgebnis = huelle.kommando_pruefen(_kauf([1, 3], PREIS, 0, 1, false))
	assert_bool(e.angenommen).is_false()
	assert_str(String(e.grund)).is_equal("nicht_verdrahtet")
	assert_int(huelle.kommando_anwenden(_kauf([1, 3])).betrag).is_equal(0)
	assert_int(zaehler.wert).is_equal(1)


func test_ohne_regeldaten_lautet_der_grund_regeldaten_fehlen() -> void:
	var huelle: Investitionen = Investitionen.new([1])
	_g.verdrahten(huelle)
	assert_str(String(huelle.kommando_pruefen(_kauf([1, 3], PREIS, 0, 1, false)).grund)).is_equal("regeldaten_fehlen")


func test_wirkung_traegt_keinen_alten_wert() -> void:
	var w: Wirkung = _huelle.kommando_anwenden(_kauf([1, 3]))
	assert_int(w.betrag).is_equal(PREIS)
	assert_int(w.alter_wert).is_equal(0)
