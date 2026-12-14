## Prüft die Teilwirkung `kais_setzen` (Engpass Story 012; GDD Regel 6, AC-9 Teil 2, AC-14;
## ADR-0005 §4, §8: die Wirkung wiederholt die vollständige Prüfung).
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 2
const BESITZER: int = 1


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


var _zeit: ZeitRegister
var _double: EgSrDouble
var _e: Fehlerzaehler


func _quelle(laufnummer: int) -> int:
	return (BESITZER << 23) + laufnummer


# Hafen 1 bis 4 haben 1 Kai, Hafen 5 zwei (Mini-Welt); Schiffe sind über ein Double verdrahtet.
func _haus() -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3, 4, 5]:
		haefen.append({
			"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1",
			"start_kais": "2" if id == 5 else "1",
		})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, WeltLeser.aus_abschnitt(daten))
	haus.kais_max_setzen(4)
	_zeit = ZeitRegister.new()
	haus.lesesichten_setzen(_zeit)
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_double = EgSrDouble.new()
	var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _double}
	haus.apis_verdrahten(ApiRegister.new(&"engpass", angebot))
	return haus


func _sekunde(sekunde: int) -> void:
	_zeit.sekunde = sekunde
	_double.jetzt_s = sekunde


func _anfragen(haus: Engpass, schiff: int, sekunde: int) -> void:
	_sekunde(sekunde)
	haus.api().kai_anfragen(schiff, HAFEN)


func _stand(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# AC-9 Teil 2: zurück auf `start_kais` löscht die Abweichung; der Zustand ist bitgleich dem neuen.
func test_ac9_zurueck_auf_start_kais_ist_bitgleich_neuer_zustand() -> void:
	var haus: Engpass = _haus()
	var neu: Array = _stand(haus)
	haus.api().kais_setzen(BESITZER, 3, 2)
	assert_int(haus.kais_von(BESITZER, 3)).is_equal(2)
	assert_array(_stand(haus)).is_not_equal(neu)
	haus.api().kais_setzen(BESITZER, 3, 1)
	assert_array(_stand(haus)).is_equal(neu)
	assert_int(haus.zustand().paar_anzahl()).is_equal(0)
	assert_int(_e.wert).is_equal(0)


# AC-14 Teil 1: Hafen 2 mit 1 Kai, S1 am Kai, S2 bis S4 wartend; `kais_setzen(2, 3)` weist S2 und S3 zu.
func test_ac14_erhoehen_weist_sofort_zu() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _quelle(1), T - 10)
	_anfragen(haus, _quelle(2), T - 5)
	_anfragen(haus, _quelle(3), T - 4)
	_anfragen(haus, _quelle(4), T - 3)
	_sekunde(T)
	haus.api().kais_setzen(BESITZER, HAFEN, 3)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(2), _quelle(3)])
	assert_int(_double.zuweisungen[0].sekunde).is_equal(T)
	var p: EngpassZustand.EngpassPaar = haus.zustand().paar(BESITZER, HAFEN)
	assert_int(p.kais).is_equal(3)
	assert_int(p.belegt).is_equal(3)
	assert_int(p.warteschlange.size()).is_equal(1)
	assert_int(p.warteschlange[0].schiff).is_equal(_quelle(4))
	assert_int(_e.wert).is_equal(0)


# Wird die Warteschlange leer, endet der Stau.
func test_erhoehen_leert_warteschlange_und_beendet_stau() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _quelle(1), T)
	_anfragen(haus, _quelle(2), T + 1)
	haus.api().kais_setzen(BESITZER, HAFEN, 2)
	var p: EngpassZustand.EngpassPaar = haus.zustand().paar(BESITZER, HAFEN)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(2)])
	assert_int(p.stau_seit).is_equal(EngpassZustand.KEINE)


# AC-14 Teil 2: 2 Kais belegt, S3 wartet; Senken auf 1 lässt `belegt` bei 2, erst die zweite Freigabe weist zu.
func test_ac14_senken_unter_belegt_haelt_zuweisung_bis_zweite_freigabe() -> void:
	var haus: Engpass = _haus()
	haus.api().kais_setzen(BESITZER, HAFEN, 2)
	_anfragen(haus, _quelle(1), T)
	_anfragen(haus, _quelle(2), T)
	_anfragen(haus, _quelle(3), T + 1)
	var stau: int = haus.zustand().paar(BESITZER, HAFEN).stau_seit
	haus.api().kais_setzen(BESITZER, HAFEN, 1)
	var p: EngpassZustand.EngpassPaar = haus.zustand().paar(BESITZER, HAFEN)
	assert_int(p.belegt).is_equal(2)
	assert_int(p.kais).is_equal(EngpassZustand.KEINE)
	assert_int(p.stau_seit).is_equal(stau)
	assert_int(_double.zuweisungen.size()).is_equal(0)
	haus.api().kai_freigeben(_quelle(1), HAFEN)
	assert_int(p.belegt).is_equal(1)
	assert_int(_double.zuweisungen.size()).is_equal(0)
	haus.api().kai_freigeben(_quelle(2), HAFEN)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(3)])
	assert_int(p.belegt).is_equal(1)
	assert_int(_e.wert).is_equal(0)


# Dritte AC: gleiche Zahl wie die geltende; die wiederholte Prüfung weist ab, der Zustand bleibt, E steigt.
func test_gleiche_zahl_wie_abweichung_wird_abgewiesen_zustand_bleibt() -> void:
	var haus: Engpass = _haus()
	haus.api().kais_setzen(BESITZER, HAFEN, 3)
	var vorher: Array = _stand(haus)
	haus.api().kais_setzen(BESITZER, HAFEN, 3)
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(haus.kais_von(BESITZER, HAFEN)).is_equal(3)
	assert_int(_e.wert).is_equal(1)
	assert_int(_double.zuweisungen.size()).is_equal(0)


# Die gleiche Zahl wie `start_kais` ohne Abweichung wird ebenso abgewiesen und legt keinen Eintrag an.
func test_gleiche_zahl_wie_start_kais_legt_keinen_eintrag_an() -> void:
	var haus: Engpass = _haus()
	haus.api().kais_setzen(BESITZER, HAFEN, 1)
	assert_int(haus.zustand().paar_anzahl()).is_equal(0)
	assert_int(_e.wert).is_equal(1)


# Eine andere Ablehnung (ungültige Zahl, unbekannter Hafen) wirkt nicht und zählt in E.
func test_ungueltige_zahl_und_unbekannter_hafen_wirken_nicht() -> void:
	var haus: Engpass = _haus()
	var vorher: Array = _stand(haus)
	haus.api().kais_setzen(BESITZER, HAFEN, 5)
	haus.api().kais_setzen(BESITZER, 99, 2)
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(_e.wert).is_equal(2)


# Der Besitzer trennt die Zahlen: Besitzer 2 setzt seine Kais, die von Besitzer 1 bleiben.
func test_besitzer_setzt_nur_eigene_kais() -> void:
	var haus: Engpass = _haus()
	haus.api().kais_setzen(2, HAFEN, 3)
	assert_int(haus.kais_von(2, HAFEN)).is_equal(3)
	assert_int(haus.kais_von(1, HAFEN)).is_equal(1)
