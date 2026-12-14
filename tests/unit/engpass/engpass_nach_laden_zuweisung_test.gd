## Prüft die Zuweisung im Hook `nach_laden` bei gestiegenem `start_kais` (Engpass Story 023; GDD Edge Case
## „neue Regeldaten ändern `start_kais`“, Regel 4; ADR-0002 §9 Schritt 9, ADR-0005 §2).
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 2
const BESITZER: int = 1


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


var _double: EgSrDouble
var _zeit: ZeitRegister
var _e: Fehlerzaehler


func _quelle(laufnummer: int) -> int:
	return (BESITZER << 23) + laufnummer


# Mini-Welt mit Hafen 1 bis 4; `start_kais` von Hafen 2 und Hafen 3 sind Parameter.
func _haus(start_hafen2: int, start_hafen3: int = 1) -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3, 4]:
		var start: int = 1
		if id == HAFEN:
			start = start_hafen2
		elif id == 3:
			start = start_hafen3
		haefen.append({
			"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1",
			"start_kais": str(start),
		})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, WeltLeser.aus_abschnitt(daten))
	haus.kais_max_setzen(4)
	_zeit = ZeitRegister.new()
	_zeit.sekunde = T
	haus.lesesichten_setzen(_zeit)
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_double = EgSrDouble.new()
	_double.jetzt_s = T
	var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _double}
	haus.apis_verdrahten(ApiRegister.new(&"engpass", angebot))
	return haus


func _anfragen(haus: Engpass, schiff: int, hafen: int = HAFEN) -> void:
	haus.api().kai_anfragen(schiff, hafen)


# Schreibt den Zustand von `alt` und liest ihn in ein Haus mit anderem `start_kais`; dann läuft der Hook.
func _laden(alt: Engpass, start_hafen2: int, start_hafen3: int = 1) -> Engpass:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	alt.abschnitt_schreiben(s)
	var neu: Engpass = _haus(start_hafen2, start_hafen3)
	assert_bool(neu.abschnitt_lesen(AbschnittLeser.new(s.werte()), Engpass.VERSION)).is_true()
	neu.nach_laden_ableiten(_zeit)
	neu.nach_laden(Ladekontext.new())
	return neu


# AC-1: 1 Kai, S1 am Kai, S2 bis S4 wartend; `start_kais` 3 weist S2 und S3 im Hook zu.
func test_ac1_gestiegener_start_kais_weist_erste_wartende_zu() -> void:
	var alt: Engpass = _haus(1)
	for i: int in [1, 2, 3, 4]:
		_anfragen(alt, _quelle(i))
	var neu: Engpass = _laden(alt, 3)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(2), _quelle(3)])
	var p: EngpassZustand.EngpassPaar = neu.zustand().paar(BESITZER, HAFEN)
	assert_int(p.belegt).is_equal(3)
	assert_int(p.warteschlange.size()).is_equal(1)
	assert_int(p.warteschlange[0].schiff).is_equal(_quelle(4))
	assert_int(_e.wert).is_equal(0)


# AC-1, Ende des Staus: leert die Zuweisung die Warteschlange, gilt `stau_seit` gleich `KEINE`.
func test_ac1_leere_warteschlange_beendet_stau() -> void:
	var alt: Engpass = _haus(1)
	_anfragen(alt, _quelle(1))
	_anfragen(alt, _quelle(2))
	var neu: Engpass = _laden(alt, 2)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(2)])
	assert_int(neu.zustand().paar(BESITZER, HAFEN).stau_seit).is_equal(EngpassZustand.KEINE)


# AC-2: gespeicherte Abweichung (1, 2) gilt; ein höherer `start_kais` ändert nichts.
func test_ac2_abweichung_gilt_keine_zuweisung() -> void:
	var alt: Engpass = _haus(1)
	alt.api().kais_setzen(BESITZER, HAFEN, 2)
	for i: int in [1, 2, 3]:
		_anfragen(alt, _quelle(i))
	_double.zuweisungen.clear()
	var neu: Engpass = _laden(alt, 3)
	assert_int(neu.kais_von(BESITZER, HAFEN)).is_equal(2)
	assert_int(_double.zuweisungen.size()).is_equal(0)
	var p: EngpassZustand.EngpassPaar = neu.zustand().paar(BESITZER, HAFEN)
	assert_int(p.belegt).is_equal(2)
	assert_int(p.warteschlange.size()).is_equal(1)


# AC-3: `start_kais` sinkt unter `belegt`; die Schiffe bleiben, zugewiesen wird erst bei `belegt < kais`.
func test_ac3_sinkender_start_kais_laesst_schiffe_am_kai() -> void:
	var alt: Engpass = _haus(2)
	for i: int in [1, 2, 3]:
		_anfragen(alt, _quelle(i))
	_double.zuweisungen.clear()
	var neu: Engpass = _laden(alt, 1)
	var p: EngpassZustand.EngpassPaar = neu.zustand().paar(BESITZER, HAFEN)
	assert_int(_double.zuweisungen.size()).is_equal(0)
	assert_int(p.belegt).is_equal(2)
	assert_int(p.warteschlange.size()).is_equal(1)
	neu.api().kai_freigeben(_quelle(1), HAFEN)
	assert_int(_double.zuweisungen.size()).is_equal(0)
	neu.api().kai_freigeben(_quelle(2), HAFEN)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(3)])
	assert_int(_e.wert).is_equal(0)


# Leitplanke: gleicher `start_kais` ergibt keine Zuweisung und keine Zustandsänderung.
func test_unveraenderter_start_kais_weist_nicht_zu() -> void:
	var alt: Engpass = _haus(1)
	for i: int in [1, 2, 3]:
		_anfragen(alt, _quelle(i))
	var vorher: AbschnittSchreiber = AbschnittSchreiber.new()
	alt.abschnitt_schreiben(vorher)
	var neu: Engpass = _laden(alt, 1)
	var nachher: AbschnittSchreiber = AbschnittSchreiber.new()
	neu.abschnitt_schreiben(nachher)
	assert_array(nachher.werte()).is_equal(vorher.werte())
	assert_int(_double.zuweisungen.size()).is_equal(0)


# Mehrere Häfen: nur der Hafen mit gestiegener Zahl bekommt Zuweisungen, Hafen für Hafen in Schlüsselordnung.
func test_nur_gestiegener_hafen_wird_bedient() -> void:
	var alt: Engpass = _haus(1)
	for i: int in [1, 2]:
		_anfragen(alt, _quelle(i), HAFEN)
	for i: int in [3, 4]:
		_anfragen(alt, _quelle(i), 3)
	var neu: Engpass = _laden(alt, 1, 2)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(4)])
	assert_int(neu.zustand().paar(BESITZER, HAFEN).warteschlange.size()).is_equal(1)
	assert_int(neu.zustand().paar(BESITZER, 3).warteschlange.size()).is_equal(0)


# Ohne Paare ändert der Hook nichts.
func test_nach_laden_ohne_paare_ist_wirkungslos() -> void:
	var haus: Engpass = _haus(1)
	haus.nach_laden(Ladekontext.new())
	assert_int(_double.zuweisungen.size()).is_equal(0)
	assert_int(haus.zustand().paar_anzahl()).is_equal(0)
