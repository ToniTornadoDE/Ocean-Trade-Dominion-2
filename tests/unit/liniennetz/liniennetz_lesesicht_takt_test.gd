## Prüft die Taktdaten der Lesesicht je Linie für die Takt-Teile der Brennpunkte (Liniennetz Story 030, AC-1, Befund B29).
## Werte: Stufen 86400, 43200, 28800, 21600; N = 6; Schwelle 250 pm; Stufe 3 gibt `takt_s` 21600.
extends GdUnitTestSuite

const SPIELER: int = 1
const QUELLE: int = 100
const T_JETZT: int = 1794200000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const T6: int = 21600
const FENSTER: Array[int] = [21600, 21600, 43200, 21600, 21600, 21600]


class FakeQuelle extends UmlaufQuelle:
	func umlauf_s(haefen: Array[int], _bezugsklasse: int) -> int:
		return 204840 if haefen.size() >= 2 else UmlaufQuelle.KEINE


func _regeldaten() -> LiniennetzRegeldaten:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _haus() -> Liniennetz:
	var haus: Liniennetz = Liniennetz.new(KernEinstellungen.new(), _regeldaten(),
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	return haus


func _sicht(haus: Liniennetz) -> LiniennetzLesesicht:
	var z: Dictionary[int, int] = {QUELLE: 1}
	return LiniennetzLesesicht.aufbauen(haus.zustand(), _regeldaten(), FakeQuelle.new(), z, T_JETZT)


func _linie(haus: Liniennetz, stufe: int) -> Linie:
	var l: Linie = Linie.new(QUELLE, SPIELER, [1, 2, 3] as Array[int], stufe)
	haus.zustand().setzen(l)
	return l


# AC-1: Summe, Anzahl, Fenster, kleinster Abstand und letzte Abfahrt je Richtung
func test_taktdaten_je_richtung_aus_dem_fenster() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, 3)
	l.hin.abstaende.assign(FENSTER)
	l.hin.letzte_abfahrt = T_JETZT - 100
	l.zurueck.abstaende.assign([30000, 40000] as Array[int])
	l.zurueck.letzte_abfahrt = T_JETZT - 5

	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE)

	assert_int(s.takt_s).is_equal(T6)
	assert_int(s.abstaende_fenster_n).is_equal(6)
	assert_int(s.lage_schwelle_pm).is_equal(250)
	assert_int(s.abstaende_summe_hin).is_equal(151200)
	assert_int(s.abstaende_anzahl_hin).is_equal(6)
	assert_array(s.abstaende_hin).is_equal(FENSTER)
	assert_int(s.abstand_kleinster_hin).is_equal(21600)
	assert_int(s.letzte_abfahrt_hin).is_equal(T_JETZT - 100)
	assert_int(s.abstaende_summe_zurueck).is_equal(70000)
	assert_int(s.abstaende_anzahl_zurueck).is_equal(2)
	assert_int(s.abstand_kleinster_zurueck).is_equal(30000)
	assert_int(s.letzte_abfahrt_zurueck).is_equal(T_JETZT - 5)
	assert_int(_sicht(haus).gueltig_ab_s).is_equal(T_JETZT)


func test_leeres_fenster_und_keine_abfahrt_ergeben_keine() -> void:
	var haus: Liniennetz = _haus()
	_linie(haus, 3)

	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE)

	assert_int(s.abstaende_summe_hin).is_equal(0)
	assert_int(s.abstaende_anzahl_hin).is_equal(0)
	assert_int(s.abstand_kleinster_hin).is_equal(LiniennetzLesesicht.KEINE)
	assert_int(s.letzte_abfahrt_hin).is_equal(LiniennetzLesesicht.KEINE)


func test_unbekannte_stufe_laesst_takt_s_auf_keine() -> void:
	var haus: Liniennetz = _haus()
	_linie(haus, 99)

	assert_int(_sicht(haus).linie(QUELLE).takt_s).is_equal(LiniennetzLesesicht.KEINE)


func test_sicht_haelt_kopien_des_fensters() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, 3)
	l.hin.abstaende.assign(FENSTER)
	var sicht: LiniennetzLesesicht = _sicht(haus)

	# Ändert der Zustand sich nach dem Bau, ändert sich die Sicht nicht.
	l.hin.abstaende.append(1)
	l.hin.letzte_abfahrt = T_JETZT
	assert_int(sicht.linie(QUELLE).abstaende_hin.size()).is_equal(6)
	assert_int(sicht.linie(QUELLE).abstaende_summe_hin).is_equal(151200)
	assert_int(sicht.linie(QUELLE).letzte_abfahrt_hin).is_equal(LiniennetzLesesicht.KEINE)
	# Ändert der Aufrufer eine Kopie, ändert sich weder die Sicht noch der Zustand.
	sicht.linie(QUELLE).abstaende_hin.append(1)
	assert_int(sicht.linie(QUELLE).abstaende_hin.size()).is_equal(6)


func test_kleinster_abstand_ist_das_minimum_des_fensters() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, 3)
	l.hin.abstaende.assign([30000, 25799, 40000] as Array[int])

	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE)

	assert_int(s.abstand_kleinster_hin).is_equal(s.abstaende_hin.min())
	assert_int(s.abstand_kleinster_hin).is_equal(25799)


func test_bestehende_felder_bleiben() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, 3)
	l.hin.abstaende.assign(FENSTER)

	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE)

	assert_int(s.takt_h).is_equal(6)
	assert_int(s.ist_abstand_h_hin).is_equal(7)
