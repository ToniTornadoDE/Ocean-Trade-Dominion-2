## Prüft `schiff_kaufen` gegen den echten Kommando-Dienst und das Journal (Investitionen Story 005; AC-9, AC-21, AC-11
## Teil `quelle`): verzögerte Bestätigung, Kasse sinkt dazwischen, Wirkung in Phase 255, vorgemerkte `quelle` in
## Bereich 0. Integrationstest, weil er den echten Kern-Ablauf (Besitz, Log, Lauf, Dienst) benutzt.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const T: int = 100
const PREIS_K: int = 7_200_000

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
	_huelle = Investitionen.new([1, 2], null, welt)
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


func _kauf(besitzer: int = 1) -> Kommando:
	return Szenario.kommando(T, besitzer, &"schiff_kaufen",
			InvestitionenKauf.schiff_nutzdaten(1, Szenario.KLASSE_K))


# AC-9
func test_ac9_kasse_sinkt_waehrend_der_verzoegerung_kommando_im_log_ohne_wirkung() -> void:
	_speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.VERSPAETET)
	var e: PruefErgebnis = _dienst.kommando_senden(_kauf())
	assert_bool(e.offen).is_true()
	_g.wirtschaft.kassen[1] = PREIS_K - 1
	_speicher.ausliefern()
	assert_int(_entschieden.size()).is_equal(1)
	assert_bool(_entschieden[0].angenommen).is_true()
	assert_int(_log.groesse()).is_equal(1)
	_lauf.bis(T + 1)
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(0)
	assert_int(_g.protokoll.anzahl(&"schiff_anlegen")).is_equal(0)
	assert_array(_g.wirtschaft.gebucht).is_empty()
	assert_int(_g.wirtschaft.kasse(1)).is_equal(PREIS_K - 1)
	assert_int(_fehler.wert).is_equal(1)


# AC-21 und quelle (AC-11 Teil)
func test_kauf_wirkt_in_phase_255_mit_quelle_aus_bereich_0() -> void:
	var e: PruefErgebnis = _dienst.kommando_senden(_kauf())
	assert_bool(e.angenommen).is_true()
	assert_int(e.eingriff_id).is_equal(0)
	_lauf.bis(T + 1)
	assert_int(_g.protokoll.anzahl(&"kauf_buchen")).is_equal(1)
	var quelle: int = _g.protokoll.argumente_von(&"schiff_anlegen")[0]
	assert_int(Kennungen.besitzer_von(quelle)).is_equal(1)
	assert_int(Kennungen.bereich_von(Kennungen.laufnummer_von(quelle))).is_equal(Kennungen.BEREICH_SPIELER)
	assert_int(_g.wirtschaft.kasse(1)).is_equal(10_000_000 - PREIS_K)
	assert_int(_fehler.wert).is_equal(0)
	assert_array(_g.protokoll.unerlaubte()).is_empty()


# AC-7: Die Prüfung über den Dienst ändert weder Log, Warteschlange, E noch die Zähler für `quelle` und Eingriffs-ID.
func test_ac7_pruefung_aendert_log_zaehler_und_e_nicht() -> void:
	var vorher: Array = _zustand()
	var e: PruefErgebnis = _dienst.kommando_pruefen(_kauf())
	assert_bool(e.angenommen).is_true()
	assert_array(_zustand()).is_equal(vorher)
	assert_array(_g.protokoll.namen()).is_equal([&"schiff_anlegen_pruefen", &"kauf_pruefen"])


func _zustand() -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	_besitz.abschnitt_schreiben(schreiber)
	return [schreiber.werte().duplicate(true), _schlange.groesse(), _log.groesse(), _fehler.wert,
			_log.naechster_index(), _besitz.naechster_eingriff(), _besitz.naechste_laufnummer(1, Kennungen.BEREICH_SPIELER)]
