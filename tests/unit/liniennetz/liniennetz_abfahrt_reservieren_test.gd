## Prüft `abfahrt_reservieren` (Liniennetz Story 011, AC-8, AC-9, AC-10, AC-13, TR-liniennetz-003
## und 009). Takt von Stufe 3 der Regeldaten R1: 21600 s.
extends GdUnitTestSuite

const SPIELER: int = 1
const QUELLE: int = 100
const T0: int = 1794090000
const TAKT: int = 21600


func _haus() -> Liniennetz:
	var regeln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(
			[86400, 43200, 28800, 21600] as Array[int], 4, 12, 6, 250)
	var haus: Liniennetz = Liniennetz.new(
			KernEinstellungen.new(), regeln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	haus.zustand().setzen(Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], 3))
	return haus


func _linie(haus: Liniennetz) -> Linie:
	return haus.zustand().linie(QUELLE)


func test_ac8_richtungen_sind_unabhaengig() -> void:
	var haus: Liniennetz = _haus()
	var hin: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	var zurueck: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.ZURUECK, T0)
	assert_int(hin.t_abfahrt).is_equal(T0)
	assert_int(zurueck.t_abfahrt).is_equal(T0)
	assert_int(_linie(haus).hin.letzte_abfahrt).is_equal(T0)
	assert_int(_linie(haus).zurueck.letzte_abfahrt).is_equal(T0)
	# Eine zweite Reservierung HIN lässt ZURUECK unberührt.
	haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	assert_int(_linie(haus).hin.letzte_abfahrt).is_equal(T0 + TAKT)
	assert_int(_linie(haus).zurueck.letzte_abfahrt).is_equal(T0)
	assert_array(_linie(haus).zurueck.abstaende).is_empty()
	assert_array(_linie(haus).hin.abstaende).is_empty()


func test_ac9_erste_reservierung_gilt_sofort() -> void:
	var haus: Liniennetz = _haus()
	assert_int(_linie(haus).hin.letzte_abfahrt).is_equal(-1)
	var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	assert_int(r.t_abfahrt).is_equal(T0)
	assert_int(_linie(haus).hin.letzte_abfahrt).is_equal(T0)
	assert_int(_linie(haus).hin.letzte_gefahren).is_equal(-1)
	assert_array(_linie(haus).hin.abstaende).is_empty()


func test_ac10_wartezeit_und_freie_zeit() -> void:
	var haus: Liniennetz = _haus()
	_linie(haus).hin.letzte_abfahrt = 1794100000
	var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	assert_int(r.t_abfahrt).is_equal(1794121600)
	assert_int(r.t_abfahrt - T0).is_equal(31600)
	assert_array(_linie(haus).hin.abstaende).is_empty()
	var frei: Liniennetz = _haus()
	_linie(frei).hin.letzte_abfahrt = 1794100000
	assert_int(frei.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, 1794130000).t_abfahrt).is_equal(1794130000)


func test_ac13_fuenf_schiffe_in_einer_sekunde() -> void:
	var haus: Liniennetz = _haus()
	var fehler: FehlerPort = FehlerPort.new()
	haus.fehler_port_setzen(fehler)
	var zeiten: Array[int] = []
	for i: int in 5:
		zeiten.append(haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.ZURUECK, T0).t_abfahrt)
	for i: int in 5:
		assert_int(zeiten[i]).is_equal(T0 + i * TAKT)
	assert_int(fehler.wert()).is_equal(0)


func test_formel_ohne_zustand() -> void:
	assert_int(AbfahrtReservierung.abfahrtszeit(-1, TAKT, 5)).is_equal(5)
	assert_int(AbfahrtReservierung.abfahrtszeit(10, TAKT, 5)).is_equal(10 + TAKT)
	assert_int(AbfahrtReservierung.abfahrtszeit(0, TAKT, 5)).is_equal(TAKT)
	# Nahe der Grenze 2^33-1 Sekunden bleibt die Summe exakt.
	assert_int(AbfahrtReservierung.abfahrtszeit(8589934591, TAKT, 1)).is_equal(8589934591 + TAKT)


func test_unbekannte_linie_aendert_keine_zeit() -> void:
	var haus: Liniennetz = _haus()
	haus.api().abfahrt_reservieren(999, Linie.Richtung.HIN, T0)
	assert_int(_linie(haus).hin.letzte_abfahrt).is_equal(-1)
