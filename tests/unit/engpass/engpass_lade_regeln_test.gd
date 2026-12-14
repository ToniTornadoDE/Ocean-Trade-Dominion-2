## Prüft `lade_regeln` (Engpass Story 017; GDD Regeln 10 bis 12, AC-20 Teil `lade_regeln`, TR-engpass-004):
## Wahl, Höchstmenge und Grenze, wirkungsfrei, je Besitzer getrennt.
extends GdUnitTestSuite

const HAFEN: int = 2
const BESITZER: int = 1
const STAU_DAUER_S: int = 7200
const UMSTIEG_GRENZE: int = 600
const KURZ_TEU: int = 60


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


var _double: EgSrDouble
var _e: Fehlerzaehler


func _q(besitzer: int, laufnummer: int) -> int:
	return (besitzer << 23) + laufnummer


func _haus() -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3]:
		haefen.append({"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1", "start_kais": "1"})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(
			STAU_DAUER_S, UMSTIEG_GRENZE, KURZ_TEU, 1200, 6, 300, 120).regeldaten
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), regeldaten, WeltLeser.aus_abschnitt(daten))
	haus.lesesichten_setzen(ZeitRegister.new())
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_double = EgSrDouble.new()
	haus.apis_verdrahten(ApiRegister.new(&"engpass", {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _double}))
	return haus


func _wahl(haus: Engpass, fach: String, wahl: String, besitzer: int = BESITZER) -> void:
	var k: Kommando = Kommando.new()
	k.art = &"grundsatz_setzen"
	k.besitzer = besitzer
	k.nutzdaten = {"fach": fach, "wahl": wahl}
	haus.kommando_anwenden(k)


# Das erste Schiff liegt am Kai, das zweite wartet (ein Kai).
func _warten_lassen(haus: Engpass, besitzer: int) -> void:
	for n: int in [1, 2]:
		_double.schiff_eintragen(_q(besitzer, n), besitzer, 1, 6, 0)
		haus.api().kai_anfragen(_q(besitzer, n), HAFEN)


func _stand(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# AC-20: kurz_laden und ein Wartender desselben Besitzers: Höchstmenge kurz_teu.
func test_ac20_kurz_laden_mit_wartendem_gibt_kurz_teu() -> void:
	var haus: Engpass = _haus()
	_wahl(haus, "bei_stau", "kurz_laden")
	_warten_lassen(haus, BESITZER)
	var r: LadeRegeln = haus.api().lade_regeln(BESITZER, HAFEN)
	assert_int(r.hoechstmenge_teu).is_equal(60)


# AC-20: voll_laden oder niemand wartet: KEINE.
func test_ac20_voll_laden_oder_ohne_wartende_gibt_keine() -> void:
	var haus: Engpass = _haus()
	_warten_lassen(haus, BESITZER)
	assert_int(haus.api().lade_regeln(BESITZER, HAFEN).hoechstmenge_teu).is_equal(LadeRegeln.KEINE)
	var leer: Engpass = _haus()
	_wahl(leer, "bei_stau", "kurz_laden")
	assert_int(leer.api().lade_regeln(BESITZER, HAFEN).hoechstmenge_teu).is_equal(LadeRegeln.KEINE)
	# Nur ein Schiff am Kai, keiner wartet.
	_double.schiff_eintragen(_q(BESITZER, 1), BESITZER, 1, 6, 0)
	leer.api().kai_anfragen(_q(BESITZER, 1), HAFEN)
	assert_int(leer.api().lade_regeln(BESITZER, HAFEN).hoechstmenge_teu).is_equal(LadeRegeln.KEINE)


# Wahl wertvoll oder direkt steht im Feld; die Grenze ist der Wert der Regeldaten.
func test_wahl_und_grenze_kommen_aus_grundsatz_und_regeldaten() -> void:
	var haus: Engpass = _haus()
	assert_int(haus.api().lade_regeln(BESITZER, HAFEN).wahl).is_equal(LadeRegeln.Wahl.AELTESTE)
	_wahl(haus, "beim_laden", "wertvoll")
	var r: LadeRegeln = haus.api().lade_regeln(BESITZER, HAFEN)
	assert_int(r.wahl).is_equal(LadeRegeln.Wahl.WERTVOLL)
	assert_int(r.umstieg_grenze_teu).is_equal(UMSTIEG_GRENZE)
	_wahl(haus, "beim_laden", "direkt")
	assert_int(haus.api().lade_regeln(BESITZER, HAFEN).wahl).is_equal(LadeRegeln.Wahl.DIREKT)


# Der Aufruf ändert weder P noch E noch die Zuweisungen; ein Besitzer ohne Eintrag bekommt keinen.
func test_aufruf_ist_wirkungsfrei_und_liefert_neuen_wert_nach_aenderung() -> void:
	var haus: Engpass = _haus()
	_wahl(haus, "bei_stau", "kurz_laden")
	_double.schiff_eintragen(_q(BESITZER, 1), BESITZER, 1, 6, 0)
	haus.api().kai_anfragen(_q(BESITZER, 1), HAFEN)
	var vorher: Array = _stand(haus)
	var zuweisungen: int = _double.zuweisungen.size()
	assert_int(haus.api().lade_regeln(BESITZER, HAFEN).hoechstmenge_teu).is_equal(LadeRegeln.KEINE)
	haus.api().lade_regeln(3, 1)
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(_double.zuweisungen.size()).is_equal(zuweisungen)
	assert_int(_e.wert).is_equal(0)
	# Ein Schiff reiht sich ein: der zweite Aufruf liefert den neuen Wert.
	_double.schiff_eintragen(_q(BESITZER, 2), BESITZER, 1, 6, 0)
	haus.api().kai_anfragen(_q(BESITZER, 2), HAFEN)
	assert_int(haus.api().lade_regeln(BESITZER, HAFEN).hoechstmenge_teu).is_equal(60)


# Ein Wartender von Besitzer 2 zählt nicht für Besitzer 1.
func test_wartender_eines_anderen_besitzers_zaehlt_nicht() -> void:
	var haus: Engpass = _haus()
	_wahl(haus, "bei_stau", "kurz_laden")
	_wahl(haus, "bei_stau", "kurz_laden", 2)
	_warten_lassen(haus, 2)
	assert_int(haus.api().lade_regeln(1, HAFEN).hoechstmenge_teu).is_equal(LadeRegeln.KEINE)
	assert_int(haus.api().lade_regeln(2, HAFEN).hoechstmenge_teu).is_equal(60)
