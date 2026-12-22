## Engpass Story 038: Randfälle der Quelle [Engpass.RegisterOrdnung], ohne Host. Fehlt eine Lesesicht im Register, bleibt
## die Ordnung nach `anfrage_t` und `quelle`, und E steigt um 1. Die Werte selbst prüft
## `tests/integration/host/host_grundsatz_am_kai_test.gd`.
extends GdUnitTestSuite

const BESITZER: int = 1
const HAFEN: int = 1
const T: int = 100000

var _e: Fehlerzaehler = null


func _haus(wahl: StringName) -> Engpass:
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, WeltLeser.aus_abschnitt(WeltMini.daten()))
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	haus.lesesichten_setzen(LesesichtRegister.new())
	var g: EngpassZustand.EngpassGrundsaetze = EngpassZustand.EngpassGrundsaetze.new()
	g.am_kai = wahl
	haus.zustand().grundsaetze_setzen(BESITZER, g)
	return haus


# Schiff 1 fragte nach Schiff 2 an; je Zeile (Laufnummer, Anfrage).
func _paar(zeilen: Array) -> EngpassZustand.EngpassPaar:
	var paar: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	for z: Array in zeilen:
		var q: int = Kennungen.quelle_bilden(BESITZER, z[0])
		paar.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(q, q, z[1]))
	return paar


# AC-3: Ohne Lesesicht ordnet jede Wahl nach der Anfrage; nur die Wahlen, die lesen, melden den Fehler, je Wahl einmal.
func test_fehlende_lesesicht_meldet_einen_fehler_und_ordnet_nach_anfrage(wahl: StringName, fehler: int,
		_test_parameters := [[&"zuerst_da", 0], [&"dichter_takt", 1], [&"wenig_arbeit", 1]]) -> void:
	var haus: Engpass = _haus(wahl)
	var erstes: EngpassZustand.EngpassAnfrage = haus.naechstes_schiff(BESITZER, HAFEN, _paar([[1, T + 10], [2, T]]), T + 20)
	assert_int(erstes.schiff).is_equal(Kennungen.quelle_bilden(BESITZER, 2))
	assert_int(_e.wert).is_equal(fehler)


# AC-3: Wartet nur ein Schiff, liest die Wahl keine Lesesicht.
func test_ein_wartendes_schiff_liest_keine_lesesicht() -> void:
	var haus: Engpass = _haus(&"dichter_takt")
	var erstes: EngpassZustand.EngpassAnfrage = haus.naechstes_schiff(BESITZER, HAFEN, _paar([[1, T]]), T + 20)
	assert_int(erstes.schiff).is_equal(Kennungen.quelle_bilden(BESITZER, 1))
	assert_int(_e.wert).is_equal(0)
