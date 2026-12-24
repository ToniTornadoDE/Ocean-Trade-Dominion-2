## Prüft `linie_kaufen` gegen den echten Kommando-Dienst und das Journal (Investitionen Story 008; AC-11 Teil `quelle`,
## AC-8 Kaufpreis in den Nutzdaten): die Ablehnung verbraucht keinen Zähler, Schiff und Linie bekommen aufeinanderfolgende
## `quelle` aus Bereich 0, die Eingriffs-ID gehört dem Kern und steht nicht in der Linie. Integrationstest, weil er den
## echten Kern-Ablauf (Besitz, Log, Lauf, Dienst) benutzt.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const T: int = 100
const PREIS_K: int = 7_200_000
const PREIS_LINIE: int = 2_000_000

var _g: Szenario.Geruest
var _huelle: Investitionen
var _fehler: Fehlerzaehler
var _besitz: Besitz
var _log: KommandoLog
var _schlange: EreignisWarteschlange
var _zeit: Spielzeit
var _lauf: EreignisLauf
var _dienst: KommandoDienst
var _speicher: FakeSpeicher
var _entschieden: Array[PruefErgebnis] = []


func before_test() -> void:
	_g = Szenario.geruest_bauen()
	var welt: WeltLeser = WeltLeser.aus_abschnitt({"schiffsklassen": [
		{"id": str(Szenario.KLASSE_K), "kaufpreis": str(PREIS_K)}]})
	var start_kais: Array[int] = [1, 1, 1, 1]
	var regel: Dictionary = {&"linie_preis": PREIS_LINIE, &"kai_preis": 3000000, &"region_basis": 6000000,
			&"region_faktor_pm": 1800, &"start_takt_stufe": 0, &"stil_min_linien": 4, &"stil_min_haefen": 4,
			&"stil_direkt_max_pm": 400, &"stil_hub_min_pm": 650, &"kais_max": 4, &"startladung_teu": 0}
	var p: InvestitionenRegeldaten.Pruefung = InvestitionenRegeldaten.pruefen(regel, 6, start_kais, 4, 12, 120)
	_huelle = Investitionen.new([1, 2], p.regeldaten, welt)
	_fehler = Fehlerzaehler.new()
	_huelle.fehler_port_setzen(FehlerPort.new(_fehler))
	_g.verdrahten(_huelle)
	_schlange = EreignisWarteschlange.new()
	_zeit = Spielzeit.new(T)
	_besitz = Besitz.new()
	_log = KommandoLog.new()
	_speicher = FakeSpeicher.new()
	var systeme: Array[Fachsystem] = [_huelle]
	_lauf = EreignisLauf.new(_schlange, _zeit, _fehler, systeme, 10)
	_dienst = KommandoDienst.new(systeme, _lauf, _zeit, _besitz, _log, _fehler, null, null, 0, JournalWeg.new(_speicher))
	_entschieden.clear()
	_dienst.kommando_entschieden.connect(func(e: PruefErgebnis) -> void: _entschieden.append(e))


func _schiff(besitzer: int = 1) -> Kommando:
	return Szenario.kommando(T, besitzer, &"schiff_kaufen",
			InvestitionenKauf.schiff_nutzdaten(1, Szenario.KLASSE_K))


func _linie(haefen: Array[int], besitzer: int = 1, eingriff: bool = true) -> Kommando:
	var nutz: Dictionary = Investitionen.linie_nutzdaten(haefen, 0, PREIS_LINIE)
	if eingriff:
		nutz[KommandoDienst.NUTZ_EINGRIFF] = true
	return Szenario.kommando(T, besitzer, &"linie_kaufen", nutz)


# AC-11 (Teil `quelle`) und AC-8
func test_ac11_ablehnung_verbraucht_keinen_zaehler_quellen_folgen_je_besitzer() -> void:
	_g.liniennetz.pruefgrund = &"linie_doppelt"
	var abgelehnt: PruefErgebnis = _dienst.kommando_senden(_linie([2, 1]))
	assert_bool(abgelehnt.angenommen).is_false()
	assert_str(String(abgelehnt.grund)).is_equal("linie_doppelt")
	assert_int(_log.groesse()).is_equal(0)
	_g.liniennetz.pruefgrund = &"ok"
	assert_bool(_dienst.kommando_senden(_schiff()).angenommen).is_true()
	var linie: PruefErgebnis = _dienst.kommando_senden(_linie([1, 2, 3, 4]))
	assert_bool(linie.angenommen).is_true()
	assert_int(linie.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	var ki: PruefErgebnis = _dienst.kommando_senden(_schiff(2))
	assert_bool(ki.angenommen).is_true()
	_lauf.bis(T + 1)
	assert_int(_log.groesse()).is_equal(3)
	var schiff_q: int = _g.protokoll.argumente_von(&"schiff_anlegen", 0)[0]
	var linie_q: int = _g.protokoll.argumente_von(&"linie_anlegen")[0]
	var ki_q: int = _g.protokoll.argumente_von(&"schiff_anlegen", 1)[0]
	assert_int(Kennungen.besitzer_von(schiff_q)).is_equal(1)
	assert_int(Kennungen.laufnummer_von(linie_q)).is_equal(Kennungen.laufnummer_von(schiff_q) + 1)
	assert_int(Kennungen.besitzer_von(linie_q)).is_equal(1)
	assert_int(Kennungen.besitzer_von(ki_q)).is_equal(2)
	assert_int(_g.wirtschaft.kasse(1)).is_equal(10_000_000 - PREIS_K - PREIS_LINIE)
	assert_int(_fehler.wert).is_equal(0)
	assert_array(_g.protokoll.unerlaubte()).is_empty()


func test_linie_kaufen_traegt_die_eingriffs_id_im_log_und_nicht_in_den_nutzdaten() -> void:
	var e: PruefErgebnis = _dienst.kommando_senden(_linie([1, 3]))
	assert_bool(e.angenommen).is_true()
	assert_int(e.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	_lauf.bis(T + 1)
	var args: Array = _g.protokoll.argumente_von(&"linie_anlegen")
	assert_int(args.size()).is_equal(5)
	var ki: PruefErgebnis = _dienst.kommando_senden(_linie([5, 6], 2, false))
	assert_bool(ki.angenommen).is_true()
	assert_int(ki.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)


func test_kaufart_linie_ist_eins() -> void:
	assert_int(Investitionen.KAUFART_LINIE).is_equal(1)
