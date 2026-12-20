## Prüft `schiff_kaufen` und den Kaufrahmen (Investitionen Story 005; GDD Regeln 1 bis 4, 8, 12; AC-7, AC-9, AC-21;
## ADR-0005 §4, §6, §8). Doubles und Aufrufprotokoll aus Story 004; kein Kern, keine Dateien.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const K: int = Szenario.KLASSE_K
const H: int = Szenario.KLASSE_H
const PREIS_K: int = 7_200_000
const PREIS_H: int = 24_000_000
const QUELLE: int = 8_388_608

var _g: Szenario.Geruest
var _huelle: Investitionen
var _zaehler: Fehlerzaehler


func before_test() -> void:
	_g = Szenario.geruest_bauen()
	var welt: WeltLeser = WeltLeser.aus_abschnitt({"schiffsklassen": [
		{"id": str(K), "kaufpreis": str(PREIS_K)},
		{"id": str(H), "kaufpreis": str(PREIS_H)},
	]})
	_huelle = Investitionen.new([1, 2], null, welt)
	_zaehler = Fehlerzaehler.new()
	_huelle.fehler_port_setzen(FehlerPort.new(_zaehler))
	_g.verdrahten(_huelle)


func _kauf(hafen: int, klasse: int, besitzer: int = 1, mit_quelle: bool = true) -> Kommando:
	var nutz: Dictionary = InvestitionenKauf.schiff_nutzdaten(hafen, klasse)
	if mit_quelle:
		nutz[InvestitionenKauf.NUTZ_NEUE_QUELLEN] = [QUELLE]
	return Szenario.kommando(Szenario.T_W, besitzer, &"schiff_kaufen", nutz)


# --- Hülle ---

func test_huelle_meldet_schiff_kaufen_an_und_lehnt_fremde_art_ab() -> void:
	assert_array(_huelle.kommandoarten()).is_equal([&"schiff_kaufen", &"linie_kaufen", &"region_erschliessen", &"kai_kaufen"])
	var fremd: Kommando = Szenario.kommando(1, 1, &"takt_setzen", {})
	assert_str(String(_huelle.kommando_pruefen(fremd).grund)).is_equal("unbekannte_art")


func test_ohne_verdrahtung_lehnt_die_pruefung_ab_ohne_abzustuerzen() -> void:
	var nackt: Investitionen = Investitionen.new([1])
	var e: PruefErgebnis = nackt.kommando_pruefen(_kauf(1, K))
	assert_bool(e.angenommen).is_false()
	assert_str(String(e.grund)).is_equal("nicht_verdrahtet")


# --- AC-7 ---

func test_ac7_pruefung_ruft_ziel_dann_kasse_und_aendert_nichts() -> void:
	var vorher: Array = _abschnitt(_huelle)
	var e: PruefErgebnis = _huelle.kommando_pruefen(_kauf(1, K, 1, false))
	assert_bool(e.angenommen).is_true()
	assert_array(_g.protokoll.namen()).is_equal([&"schiff_anlegen_pruefen", &"kauf_pruefen"])
	assert_array(_g.protokoll.argumente_von(&"schiff_anlegen_pruefen")).is_equal([1, 1, K])
	assert_array(_g.protokoll.argumente_von(&"kauf_pruefen")).is_equal([1, PREIS_K])
	assert_int(_zaehler.wert).is_equal(0)
	assert_int(_g.wirtschaft.kasse(1)).is_equal(10_000_000)
	assert_array(_g.wirtschaft.gebucht).is_empty()
	assert_array(_abschnitt(_huelle)).is_equal(vorher)


func test_ac7_flotte_max_gewinnt_vor_der_kasse_und_kauf_pruefen_bleibt_aus() -> void:
	_g.schiffe.pruefgrund = &"flotte_max"
	_g.wirtschaft.kassen[1] = 0
	var e: PruefErgebnis = _huelle.kommando_pruefen(_kauf(1, K, 1, false))
	assert_bool(e.angenommen).is_false()
	assert_str(String(e.grund)).is_equal("flotte_max")
	assert_int(_g.protokoll.anzahl(&"kauf_pruefen")).is_equal(0)
	assert_int(_zaehler.wert).is_equal(0)


func test_pruefkette_je_grund_ein_fall() -> void:
	var faelle: Array[Dictionary] = [
		{&"nutz": {InvestitionenKauf.NUTZ_HAFEN: 1}, &"grund": "nutzdaten_ungueltig"},
		{&"nutz": {InvestitionenKauf.NUTZ_HAFEN: "1", InvestitionenKauf.NUTZ_KLASSE: K}, &"grund": "nutzdaten_ungueltig"},
		{&"ziel": &"hafen_unbekannt", &"hafen": 99, &"klasse": K, &"grund": "hafen_unbekannt"},
		{&"ziel": &"klasse_unbekannt", &"hafen": 1, &"klasse": Szenario.UNBEKANNT, &"grund": "klasse_unbekannt"},
		{&"ziel": &"flotte_max", &"hafen": 1, &"klasse": K, &"grund": "flotte_max"},
		{&"kasse": PREIS_H - 1, &"hafen": 1, &"klasse": H, &"grund": "kasse_reicht_nicht"},
	]
	for fall: Dictionary in faelle:
		before_test()
		_g.schiffe.pruefgrund = fall.get(&"ziel", &"ok")
		_g.wirtschaft.kassen[1] = fall.get(&"kasse", 10_000_000)
		var nutz: Dictionary = fall.get(&"nutz", InvestitionenKauf.schiff_nutzdaten(fall.get(&"hafen", 1), fall.get(&"klasse", K)))
		var k: Kommando = Szenario.kommando(Szenario.T_W, 1, &"schiff_kaufen", nutz)
		var e: PruefErgebnis = _huelle.kommando_pruefen(k)
		assert_bool(e.angenommen).is_false()
		assert_str(String(e.grund)).is_equal(fall[&"grund"])
		assert_int(_zaehler.wert).is_equal(0)
		assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)


func test_ohne_quellenanforderung_lehnt_die_pruefung_ab() -> void:
	# Ohne "stammobjekte_neu" legt der Kern keine `quelle` vor; ein angenommenes Kommando würde in der Wirkung scheitern.
	for wert: Variant in [null, 0, 2, -1, "1", true]:
		var nutz: Dictionary = InvestitionenKauf.schiff_nutzdaten(1, K)
		if wert == null:
			nutz.erase(InvestitionenKauf.NUTZ_STAMM_NEU)
		else:
			nutz[InvestitionenKauf.NUTZ_STAMM_NEU] = wert
		var e: PruefErgebnis = _huelle.kommando_pruefen(Szenario.kommando(Szenario.T_W, 1, &"schiff_kaufen", nutz))
		assert_bool(e.angenommen).is_false()
		assert_str(String(e.grund)).is_equal("nutzdaten_ungueltig")
		assert_int(_g.protokoll.anzahl(&"kauf_pruefen")).is_equal(0)


func test_pruefkette_zwei_verstoesse_der_erste_gilt() -> void:
	# Hafen unbekannt und Kasse 0: die Ziel-Prüfung kommt vor der Kasse.
	_g.schiffe.pruefgrund = &"hafen_unbekannt"
	_g.wirtschaft.kassen[1] = 0
	assert_str(String(_huelle.kommando_pruefen(_kauf(99, K, 1, false)).grund)).is_equal("hafen_unbekannt")
	# Nutzdaten und Ziel: ungültige Nutzdaten kommen vor der Ziel-Prüfung, die dann nicht läuft.
	_g.protokoll.leeren()
	var kaputt: Kommando = Szenario.kommando(1, 1, &"schiff_kaufen", {InvestitionenKauf.NUTZ_KLASSE: K})
	assert_str(String(_huelle.kommando_pruefen(kaputt).grund)).is_equal("nutzdaten_ungueltig")
	assert_int(_g.protokoll.aufrufe.size()).is_equal(0)


# --- AC-9 und Wirkung ---

func test_ac9_kasse_gesunken_dann_keine_buchung_kein_schiff_und_e_plus_eins() -> void:
	_g.wirtschaft.kassen[1] = PREIS_K - 1
	_g.protokoll.leeren()
	var w: Wirkung = _huelle.kommando_anwenden(_kauf(1, K))
	assert_int(w.betrag).is_equal(0)
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
	assert_int(_g.protokoll.anzahl(&"schiff_anlegen")).is_equal(0)
	assert_array(_g.wirtschaft.gebucht).is_empty()
	assert_int(_g.wirtschaft.kasse(1)).is_equal(PREIS_K - 1)
	assert_int(_zaehler.wert).is_equal(1)


func test_ki_kauf_scheitert_still_ohne_e() -> void:
	_g.wirtschaft.kassen[2] = PREIS_K - 1
	var w: Wirkung = _huelle.kommando_anwenden(_kauf(5, K, 2))
	assert_int(w.betrag).is_equal(0)
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
	assert_int(_g.protokoll.anzahl(&"schiff_anlegen")).is_equal(0)
	assert_int(_zaehler.wert).is_equal(0)


func test_ziel_ablehnung_in_der_wirkung_zaehlt_nur_beim_spieler() -> void:
	_g.schiffe.pruefgrund = &"flotte_max"
	_huelle.kommando_anwenden(_kauf(1, K, 2))
	assert_int(_zaehler.wert).is_equal(0)
	_huelle.kommando_anwenden(_kauf(1, K, 1))
	assert_int(_zaehler.wert).is_equal(1)
	assert_int(_g.protokoll.anzahl(&"schiff_anlegen")).is_equal(0)


# --- AC-21 ---

func test_ac21_kauf_bucht_preis_dann_schiff_mit_der_vorgemerkten_quelle() -> void:
	_g.wirtschaft.kassen[1] = PREIS_H
	var w: Wirkung = _huelle.kommando_anwenden(_kauf(1, H))
	assert_int(w.betrag).is_equal(PREIS_H)
	assert_int(w.alter_wert).is_equal(0)
	assert_array(_g.protokoll.namen()).is_equal(
		[&"schiff_anlegen_pruefen", &"kauf_pruefen", &"kauf_buchen", &"schiff_anlegen"])
	assert_array(_g.protokoll.argumente_von(&"kauf_buchen")).is_equal([1, PREIS_H, InvestitionenKauf.KAUFART_SCHIFF, H])
	# Genau vier Argumente: kein Linienargument, das Schiff liegt unzugeteilt (Linie 0) an Hafen 1; keine Zuteilung.
	assert_array(_g.protokoll.argumente_von(&"schiff_anlegen")).is_equal([QUELLE, 1, 1, H])
	assert_int(Kennungen.bereich_von(Kennungen.laufnummer_von(QUELLE))).is_equal(Kennungen.BEREICH_SPIELER)
	assert_int(_g.wirtschaft.kasse(1)).is_equal(0)
	assert_int(_zaehler.wert).is_equal(0)


func test_ac21_kein_schiffszahl_setzen_und_nur_erlaubte_fachaufrufe() -> void:
	_huelle.kommando_anwenden(_kauf(1, K))
	assert_array(_g.protokoll.unerlaubte()).is_empty()
	assert_int(_g.protokoll.anzahl(&"schiffszahl_setzen")).is_equal(0)


func test_aufrufprotokoll_erkennt_unerlaubten_fachaufruf() -> void:
	_g.protokoll.eintragen(&"kasse_setzen", [1, 5])
	assert_array(_g.protokoll.unerlaubte()).is_equal([&"kasse_setzen"])


func test_fehlende_quelle_ist_ein_programmfehler_ohne_buchung_e_nur_beim_spieler() -> void:
	var w: Wirkung = _huelle.kommando_anwenden(_kauf(1, K, 2, false))
	assert_int(w.betrag).is_equal(0)
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
	assert_int(_zaehler.wert).is_equal(0)
	_huelle.kommando_anwenden(_kauf(1, K, 1, false))
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
	assert_int(_zaehler.wert).is_equal(1)


func test_buchung_scheitert_zaehlt_nur_beim_spieler() -> void:
	var bruch: BruchWirtschaft = BruchWirtschaft.new(_g.protokoll)
	var huelle: Investitionen = Investitionen.new([1, 2], null, _welt_k())
	huelle.fehler_port_setzen(FehlerPort.new(_zaehler))
	var register: ApiRegister = ApiRegister.new(&"investitionen", {
		ApiRegister.angebot_schluessel(&"wirtschaft", &"WirtschaftApi"): bruch,
		ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _g.schiffe,
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): _g.liniennetz.api,
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): _g.engpass,
	})
	huelle.apis_verdrahten(register)
	huelle.kommando_anwenden(_kauf(1, K, 2))
	assert_int(_zaehler.wert).is_equal(0)
	huelle.kommando_anwenden(_kauf(1, K, 1))
	assert_int(_zaehler.wert).is_equal(1)
	assert_int(_g.protokoll.anzahl(&"schiff_anlegen")).is_equal(0)


func test_nicht_verdrahtet_pruefung_und_anwendung_melden_dasselbe() -> void:
	var nackt: Investitionen = Investitionen.new([1, 2])
	nackt.fehler_port_setzen(FehlerPort.new(_zaehler))
	assert_str(String(nackt.kommando_pruefen(_kauf(1, K)).grund)).is_equal("nicht_verdrahtet")
	nackt.kommando_anwenden(_kauf(1, K, 1))
	assert_int(_zaehler.wert).is_equal(1)
	nackt.kommando_anwenden(_kauf(1, K, 2))
	assert_int(_zaehler.wert).is_equal(2)
	# Fremde Art: dieselbe Antwort in beiden Zuständen.
	assert_str(String(nackt.kommando_pruefen(Szenario.kommando(1, 1, &"x", {})).grund)).is_equal("unbekannte_art")


# Klasse ohne Preis in den Weltdaten: der eigene Preis-Pfad lehnt ab, das Ziel (Double) sagt ok; kauf_pruefen bleibt aus.
func test_klasse_ohne_preis_lehnt_im_eigenen_preispfad_ab() -> void:
	var e: PruefErgebnis = _huelle.kommando_pruefen(_kauf(1, Szenario.UNBEKANNT, 1, false))
	assert_str(String(e.grund)).is_equal("klasse_unbekannt")
	assert_int(_g.protokoll.anzahl(&"schiff_anlegen_pruefen")).is_equal(1)
	assert_int(_g.protokoll.anzahl(&"kauf_pruefen")).is_equal(0)
	var ohne_welt: Investitionen = Investitionen.new([1])
	_g.verdrahten(ohne_welt)
	assert_str(String(ohne_welt.kommando_pruefen(_kauf(1, K, 1, false)).grund)).is_equal("klasse_unbekannt")


func test_buchung_trotz_pruefung_abgelehnt_ist_ein_programmfehler_ohne_schiff() -> void:
	# Das Double lehnt kauf_buchen bei zu kleiner Kasse ab, obwohl kauf_pruefen wahr war: Kasse zwischen den Aufrufen senken.
	var bruch: BruchWirtschaft = BruchWirtschaft.new(_g.protokoll)
	var arten: Array[InvestitionenKauf.Kaufart] = [InvestitionenKauf.SchiffKaufen.new(_g.schiffe, _welt_k())]
	var rahmen: InvestitionenKauf = InvestitionenKauf.new(bruch, arten)
	var e: InvestitionenKauf.Ergebnis = rahmen.anwenden(_kauf(1, K))
	assert_str(String(e.grund)).is_equal("buchung_scheitert")
	assert_bool(e.programmfehler).is_true()
	assert_int(_g.protokoll.anzahl(&"schiff_anlegen")).is_equal(0)


func _abschnitt(huelle: Investitionen) -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	huelle.abschnitt_schreiben(schreiber)
	return schreiber.werte().duplicate(true)


func _welt_k() -> WeltLeser:
	return WeltLeser.aus_abschnitt({"schiffsklassen": [{"id": str(K), "kaufpreis": str(PREIS_K)}]})


## Wirtschaft, die die Prüfung bejaht und die Buchung ablehnt.
class BruchWirtschaft:
	extends WirtschaftApi
	var _protokoll: RefCounted

	func _init(protokoll: RefCounted) -> void:
		_protokoll = protokoll

	func kauf_pruefen(_besitzer: int, _betrag: int) -> bool:
		return true

	func kauf_buchen(_besitzer: int, _betrag: int, _art: int, _klasse: int) -> bool:
		return false

	func erloes_je_teu(_herkunft: int, _ziel: int) -> int:
		return 0

	func fracht_abgeliefert(_besitzer: int, _herkunft: int, _ziel: int, _menge: int) -> int:
		return 0
