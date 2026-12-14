## Prüft AC-B1 von Liniennetz Story 020: `abfahrt_reservieren` meldet eine unbekannte Taktstufe
## über den Fehlerport, wie `abfahrten_neu` (Story 016, AC-B1).
extends GdUnitTestSuite

const SPIELER: int = 1
const QUELLE: int = 100
const T0: int = 1794090000


func _haus(stufe: int) -> Liniennetz:
	var regeln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(
			[86400, 43200, 28800, 21600] as Array[int], 4, 12, 6, 250)
	var haus: Liniennetz = Liniennetz.new(
			KernEinstellungen.new(), regeln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	haus.zustand().setzen(Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], stufe))
	return haus


func test_acb1_unbekannte_taktstufe_meldet_fehler() -> void:
	var haus: Liniennetz = _haus(99)
	var port: FehlerPort = FehlerPort.new()
	haus.fehler_port_setzen(port)
	var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	assert_int(r.t_abfahrt).is_equal(T0)
	assert_object(r.abfahrt).is_null()
	assert_int(port.wert()).is_equal(1)
	assert_str(String(port.erste_art())).is_equal("abfahrt_reservieren_takt_stufe_unbekannt")
	var l: Linie = haus.zustand().linie(QUELLE)
	assert_int(l.hin.letzte_abfahrt).is_equal(RichtungZustand.KEINE)
	assert_int(l.zaehler_abfahrt).is_equal(0)


func test_acb1_gueltige_stufe_meldet_keinen_fehler() -> void:
	var haus: Liniennetz = _haus(3)
	var port: FehlerPort = FehlerPort.new()
	haus.fehler_port_setzen(port)
	haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	assert_int(port.wert()).is_equal(0)


func test_acb1_aufgeloeste_linie_meldet_nur_einen_fehler() -> void:
	var haus: Liniennetz = _haus(99)
	haus.zustand().linie(QUELLE).status = Linie.Status.AUFGELOEST
	var port: FehlerPort = FehlerPort.new()
	haus.fehler_port_setzen(port)
	haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	assert_int(port.wert()).is_equal(1)
	assert_str(String(port.erste_art())).is_equal("linie_unbekannt_oder_aufgeloest")
