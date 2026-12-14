## Prüft die Ordnungen des Grundsatzes Am Kai (Engpass Story 013; GDD Regeln 7 und 8, AC-16):
## `zuerst_da`, `dichter_takt`, `wenig_arbeit`, jeweils mit `quelle` als letztem Schlüssel.
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 2
const BESITZER: int = 1


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


## Verbindet das `SR-Double` mit der Quelle der Ordnungen (Takt und Lösch-Menge je Schiff).
class DoubleQuelle extends EngpassOrdnung.Quelle:
	var double: EgSrDouble

	func takt_h_von(schiff: int) -> int:
		return double.takt_h_von(schiff)

	func loesch_menge_von(schiff: int, _hafen: int) -> int:
		return double.loesch_menge_von(schiff)


var _zeit: ZeitRegister
var _double: EgSrDouble
var _e: Fehlerzaehler


func _q(laufnummer: int) -> int:
	return (BESITZER << 23) + laufnummer


func _haus(wahl: StringName) -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3]:
		haefen.append({"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1", "start_kais": "1"})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, WeltLeser.aus_abschnitt(daten))
	_zeit = ZeitRegister.new()
	haus.lesesichten_setzen(_zeit)
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_double = EgSrDouble.new()
	haus.apis_verdrahten(ApiRegister.new(&"engpass", {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _double}))
	var quelle: DoubleQuelle = DoubleQuelle.new()
	quelle.double = _double
	haus.ordnung_quelle_setzen(quelle)
	var g: EngpassZustand.EngpassGrundsaetze = EngpassZustand.EngpassGrundsaetze.new()
	g.am_kai = wahl
	haus.zustand().grundsaetze_setzen(BESITZER, g)
	return haus


func _anfragen(haus: Engpass, schiff: int, sekunde: int) -> void:
	_zeit.sekunde = sekunde
	_double.jetzt_s = sekunde
	haus.api().kai_anfragen(schiff, HAFEN)


# S0 am Kai (belegt), S1/S2/S3 warten wie in AC-16; je Freigabe kommt ein Schiff.
func _folge(wahl: StringName, reihenfolge: Array[int] = [1, 2, 3]) -> Array[int]:
	var haus: Engpass = _haus(wahl)
	_double.schiff_eintragen(_q(1), BESITZER, 1, 24, 120)
	_double.schiff_eintragen(_q(2), BESITZER, 2, 6, 0)
	_double.schiff_eintragen(_q(3), BESITZER, 2, 6, 40)
	_double.schiff_eintragen(_q(9), BESITZER, 3, 1, 0)
	_anfragen(haus, _q(9), T - 100)
	var t_anfrage: Dictionary[int, int] = {1: T, 2: T + 100, 3: T + 50}
	for n: int in reihenfolge:
		_anfragen(haus, _q(n), t_anfrage[n])
	var gelaufen: int = 0
	var haltend: int = _q(9)
	for sekunde: int in [T + 1000, T + 2000, T + 3000]:
		_zeit.sekunde = sekunde
		_double.jetzt_s = sekunde
		haus.api().kai_freigeben(haltend, HAFEN)
		haltend = _double.zuweisungen[gelaufen].schiff
		gelaufen += 1
	return _double.zugewiesene_schiffe()


# AC-16: zuerst_da ergibt S1, S3, S2.
func test_ac16_zuerst_da_folge() -> void:
	assert_array(_folge(&"zuerst_da")).is_equal([_q(1), _q(3), _q(2)])


# AC-16: dichter_takt ergibt S3, S2, S1 (S2 und S3 gleicher Takt, S3 früher).
func test_ac16_dichter_takt_folge() -> void:
	assert_array(_folge(&"dichter_takt")).is_equal([_q(3), _q(2), _q(1)])


# AC-16: wenig_arbeit ergibt S2, S3, S1.
func test_ac16_wenig_arbeit_folge() -> void:
	assert_array(_folge(&"wenig_arbeit")).is_equal([_q(2), _q(3), _q(1)])


# Die Einfügefolge ändert das Ergebnis nicht.
func test_einfuegefolge_aendert_folge_nicht() -> void:
	for wahl: StringName in EngpassZustand.AM_KAI_WAHLEN:
		var vorwaerts: Array[int] = _folge(wahl, [1, 2, 3])
		var rueckwaerts: Array[int] = _folge(wahl, [3, 2, 1])
		assert_array(rueckwaerts).is_equal(vorwaerts)


# Gleicher Schlüssel und gleiche `anfrage_t`: die kleinere `quelle` geht vor, egal wer zuerst anfragt.
func test_gleiche_schluessel_kleinere_quelle_zuerst() -> void:
	for wahl: StringName in EngpassZustand.AM_KAI_WAHLEN:
		for ordnung: Array in [[5, 4], [4, 5]]:
			var haus: Engpass = _haus(wahl)
			_double.schiff_eintragen(_q(4), BESITZER, 1, 6, 10)
			_double.schiff_eintragen(_q(5), BESITZER, 1, 6, 10)
			_double.schiff_eintragen(_q(9), BESITZER, 3, 1, 0)
			_anfragen(haus, _q(9), T - 1)
			_zeit.sekunde = T
			_double.jetzt_s = T
			for n: int in ordnung:
				haus.api().kai_anfragen(_q(n), HAFEN)
			haus.api().kai_freigeben(_q(9), HAFEN)
			assert_array(_double.zugewiesene_schiffe()).is_equal([_q(4)])


# Der Takt zählt im Moment der Zuweisung: wechselt er, ändert sich die Folge.
func test_takt_zaehlt_im_moment_der_zuweisung() -> void:
	var haus: Engpass = _haus(&"dichter_takt")
	_double.schiff_eintragen(_q(1), BESITZER, 1, 24, 0)
	_double.schiff_eintragen(_q(2), BESITZER, 2, 6, 0)
	_double.schiff_eintragen(_q(9), BESITZER, 3, 1, 0)
	_anfragen(haus, _q(9), T - 1)
	_anfragen(haus, _q(1), T)
	_anfragen(haus, _q(2), T + 1)
	_double.schiff_eintragen(_q(1), BESITZER, 1, 3, 0)
	haus.api().kai_freigeben(_q(9), HAFEN)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_q(1)])


# Ein leer überführtes Schiff (Lösch-Menge 0) geht bei wenig_arbeit zuerst, trotz späterer Anfrage.
func test_leeres_schiff_geht_bei_wenig_arbeit_zuerst() -> void:
	var haus: Engpass = _haus(&"wenig_arbeit")
	_double.schiff_eintragen(_q(1), BESITZER, 1, 6, 80)
	_double.schiff_eintragen(_q(2), BESITZER, 1, 6, 0)
	_double.schiff_eintragen(_q(9), BESITZER, 3, 1, 0)
	_anfragen(haus, _q(9), T - 1)
	_anfragen(haus, _q(1), T)
	_anfragen(haus, _q(2), T + 500)
	haus.api().kai_freigeben(_q(9), HAFEN)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_q(2)])


# Bei `zuerst_da` zählen Takt und Lösch-Menge nicht, auch wenn S2 den dichteren Takt hat.
func test_zuerst_da_ignoriert_takt() -> void:
	var haus: Engpass = _haus(&"zuerst_da")
	_double.schiff_eintragen(_q(1), BESITZER, 1, 24, 0)
	_double.schiff_eintragen(_q(2), BESITZER, 2, 1, 0)
	_double.schiff_eintragen(_q(9), BESITZER, 3, 1, 0)
	_anfragen(haus, _q(9), T - 1)
	_anfragen(haus, _q(1), T)
	_anfragen(haus, _q(2), T + 1)
	haus.api().kai_freigeben(_q(9), HAFEN)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_q(1)])
