## Prüft die Warteschlange in der Reihenfolge der nächsten Zuweisung und die wartenden Schiffe je
## Linie in der Lesesicht von Engpass (Engpass Story 020; GDD Regel 15, Edge Case „Alterssicherung
## erfasst alle“, AC-25 Teil Warteschlange und Linien; ADR-0005 §3 und §7).
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 3
const BESITZER: int = 1
const LINIE_Z: int = 7
const LINIE_Y: int = 8


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


## Linie je Schiff aus festen Werten.
class FesteQuelle extends EngpassPaarSicht.Quelle:
	var linien: Dictionary[int, int] = {}

	func linie_von(schiff: int) -> int:
		return linien.get(schiff, 0)


## Lösch-Menge je Schiff aus festen Werten (Ordnung `wenig_arbeit`).
class FesteOrdnung extends EngpassOrdnung.Quelle:
	var menge: Dictionary[int, int] = {}

	func loesch_menge_von(schiff: int, _hafen: int) -> int:
		return menge.get(schiff, 0)


var _zeit: ZeitRegister
var _quelle: FesteQuelle
var _e: Fehlerzaehler


func _schiff(laufnummer: int) -> int:
	return (BESITZER << 23) + laufnummer


# Hafen 3 hat 1 Kai (Mini-Welt).
func _haus(wahl: StringName = &"zuerst_da") -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3]:
		haefen.append({"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1", "start_kais": "1"})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(21600, 600, 60, 1200, 6, 300, 120).regeldaten
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), regeldaten, WeltLeser.aus_abschnitt(daten))
	_zeit = ZeitRegister.new()
	haus.lesesichten_setzen(_zeit)
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_quelle = FesteQuelle.new()
	haus.sicht_quelle_setzen(_quelle)
	var g: EngpassZustand.EngpassGrundsaetze = EngpassZustand.EngpassGrundsaetze.new()
	g.am_kai = wahl
	haus.zustand().grundsaetze_setzen(BESITZER, g)
	return haus


func _anfragen(haus: Engpass, schiff: int, sekunde: int) -> void:
	_zeit.sekunde = sekunde
	haus.api().kai_anfragen(schiff, HAFEN)


func _stand(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# S9 liegt am Kai, S1 (Z) wartet seit T, S2 (Y) seit T + 20000.
func _beispiel() -> Engpass:
	var haus: Engpass = _haus()
	_quelle.linien = {_schiff(1): LINIE_Z, _schiff(2): LINIE_Y}
	_anfragen(haus, _schiff(9), T - 100)
	_anfragen(haus, _schiff(1), T)
	_anfragen(haus, _schiff(2), T + 20000)
	_zeit.sekunde = T + 32400
	return haus


# AC-25 Teil Warteschlange und Linien.
func test_ac25_folge_markierung_und_linien() -> void:
	var haus: Engpass = _beispiel()
	var s: EngpassPaarSicht = haus.paar_sicht(BESITZER, HAFEN)
	assert_array(s.warteschlange).is_equal([_schiff(1), _schiff(2)])
	assert_array(s.vorgehend).is_equal([_schiff(1)])
	assert_int(haus.wartende_auf_linie(BESITZER, LINIE_Z)).is_equal(1)
	assert_int(haus.wartende_auf_linie(BESITZER, LINIE_Y)).is_equal(1)
	var je_linie: Dictionary[int, int] = haus.wartende_je_linie(BESITZER)
	assert_int(je_linie.size()).is_equal(2)
	assert_int(je_linie[LINIE_Z]).is_equal(1)


func test_ac25_tausend_lesungen_aendern_nichts() -> void:
	var haus: Engpass = _beispiel()
	var vorher: Array = _stand(haus)
	for i: int in 1000:
		haus.paar_sicht(BESITZER, HAFEN)
		haus.wartende_je_linie(BESITZER)
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(_e.wert).is_equal(0)


# Linie ohne Schiffe in Warteschlangen: 0, damit Leser Schiffsmangel von Stau unterscheiden.
func test_linie_ohne_wartende_meldet_null() -> void:
	var haus: Engpass = _beispiel()
	assert_int(haus.wartende_auf_linie(BESITZER, 99)).is_equal(0)
	assert_bool(haus.wartende_je_linie(BESITZER).has(99)).is_false()
	var leer: Engpass = _haus()
	assert_int(leer.wartende_auf_linie(BESITZER, LINIE_Z)).is_equal(0)
	assert_bool(leer.wartende_je_linie(BESITZER).is_empty()).is_true()
	var s: EngpassPaarSicht = leer.paar_sicht(BESITZER, HAFEN)
	assert_array(s.warteschlange).is_empty()
	assert_array(s.vorgehend).is_empty()


# Die Zahl je Linie zählt alle Häfen des Besitzers, nicht fremde Besitzer und nicht Schiffe ohne Linie.
func test_je_linie_zaehlt_alle_haefen_des_besitzers() -> void:
	var haus: Engpass = _beispiel()
	_quelle.linien[_schiff(5)] = LINIE_Z
	_zeit.sekunde = T + 100
	haus.api().kai_anfragen(_schiff(8), 2)
	haus.api().kai_anfragen(_schiff(5), 2)
	assert_int(haus.wartende_auf_linie(BESITZER, LINIE_Z)).is_equal(2)
	assert_int(haus.wartende_auf_linie(BESITZER + 1, LINIE_Z)).is_equal(0)
	# S8 hat keine Linie (0) und zählt nirgends.
	assert_bool(haus.wartende_je_linie(BESITZER).has(0)).is_false()


# Ohne Alte: Folge in der Reihenfolge der nächsten Zuweisungen (wenig_arbeit), keine Markierung.
func test_wenig_arbeit_ohne_alte_ordnet_nach_loeschmenge_ohne_markierung() -> void:
	var haus: Engpass = _haus(&"wenig_arbeit")
	var ordnung: FesteOrdnung = FesteOrdnung.new()
	ordnung.menge = {_schiff(1): 300, _schiff(2): 100, _schiff(3): 200}
	haus.ordnung_quelle_setzen(ordnung)
	_anfragen(haus, _schiff(9), T - 100)
	_anfragen(haus, _schiff(1), T)
	_anfragen(haus, _schiff(2), T + 10)
	_anfragen(haus, _schiff(3), T + 20)
	_zeit.sekunde = T + 600
	var s: EngpassPaarSicht = haus.paar_sicht(BESITZER, HAFEN)
	assert_array(s.warteschlange).is_equal([_schiff(2), _schiff(3), _schiff(1)])
	assert_array(s.vorgehend).is_empty()


# Alte gehen vor der Ordnung: erst die Alten (anfrage_t), dann der Rest nach Ordnung.
func test_alte_stehen_vor_dem_rest_der_ordnung() -> void:
	var haus: Engpass = _haus(&"wenig_arbeit")
	var ordnung: FesteOrdnung = FesteOrdnung.new()
	ordnung.menge = {_schiff(1): 300, _schiff(2): 100, _schiff(3): 200}
	haus.ordnung_quelle_setzen(ordnung)
	_anfragen(haus, _schiff(9), T - 100)
	_anfragen(haus, _schiff(1), T)
	_anfragen(haus, _schiff(2), T + 10000)
	_anfragen(haus, _schiff(3), T + 20000)
	_zeit.sekunde = T + 21600
	var s: EngpassPaarSicht = haus.paar_sicht(BESITZER, HAFEN)
	assert_array(s.vorgehend).is_equal([_schiff(1)])
	assert_array(s.warteschlange).is_equal([_schiff(1), _schiff(2), _schiff(3)])
