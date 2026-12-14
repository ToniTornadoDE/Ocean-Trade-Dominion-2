## Prüft `abfahrt_erfolgt` und das Fenster `abstaende` (Liniennetz Story 013, AC-11, AC-21 bis
## AC-23, AC-38 Teil `abfahrt_erfolgt`, AC-B1).
extends GdUnitTestSuite

const SPIELER: int = 1
const QUELLE: int = 8388608
const T0: int = 1794000000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const GRENZE_ZAEHLER: int = 4294967296


func _regeln() -> LiniennetzRegeldaten:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _welt() -> WeltLeser:
	return WeltLeser.aus_abschnitt(WeltMini.daten())


func _haus() -> Liniennetz:
	var haus: Liniennetz = Liniennetz.new(KernEinstellungen.new(), _regeln(), _welt())
	haus.fehler_port_setzen(FehlerPort.new())
	haus.zustand().setzen(Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], 3))
	return haus


func _fahre(haus: Liniennetz, zeiten: Array[int]) -> void:
	for t: int in zeiten:
		haus.api().abfahrt_erfolgt(QUELLE, Linie.Richtung.HIN, t)


func _hin(haus: Liniennetz) -> RichtungZustand:
	return haus.zustand().linie(QUELLE).hin


func test_ac11_erste_abfahrt_setzt_nur_letzte_gefahren() -> void:
	var haus: Liniennetz = _haus()
	var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, 1794121600)
	assert_int(r.t_abfahrt).is_equal(1794121600)
	var reserviert: int = _hin(haus).letzte_abfahrt
	haus.api().abfahrt_erfolgt(QUELLE, Linie.Richtung.HIN, 1794121600)
	assert_int(_hin(haus).letzte_gefahren).is_equal(1794121600)
	assert_int(_hin(haus).letzte_abfahrt).is_equal(reserviert)
	assert_int(haus.zustand().linie(QUELLE).zurueck.letzte_gefahren).is_equal(-1)
	assert_int(haus.zustand().linie(QUELLE).zurueck.letzte_abfahrt).is_equal(-1)
	assert_array(_hin(haus).abstaende).is_empty()
	haus.api().abfahrt_erfolgt(QUELLE, Linie.Richtung.HIN, 1794143200)
	assert_array(_hin(haus).abstaende).is_equal([21600])
	assert_int(_hin(haus).letzte_gefahren).is_equal(1794143200)
	assert_int(haus._fehler_port.wert()).is_equal(0)


func test_ac21_mittel_aus_sechs_abstaenden() -> void:
	var haus: Liniennetz = _haus()
	_fahre(haus, [1794000000, 1794021600, 1794043200, 1794086400, 1794108000, 1794129600, 1794151200])
	assert_array(_hin(haus).abstaende).is_equal([21600, 21600, 43200, 21600, 21600, 21600])
	assert_int(_hin(haus).abstaende.reduce(func(a: int, b: int) -> int: return a + b, 0)).is_equal(151200)
	assert_int(haus.ist_abstand_s(QUELLE, Linie.Richtung.HIN)).is_equal(25200)


func test_ac22_aeltester_wert_faellt_heraus() -> void:
	var haus: Liniennetz = _haus()
	_fahre(haus, [1794000000, 1794021600, 1794043200, 1794086400, 1794108000, 1794129600, 1794151200])
	_fahre(haus, [1794181200])
	assert_array(_hin(haus).abstaende).is_equal([21600, 43200, 21600, 21600, 21600, 30000])
	assert_int(haus.ist_abstand_s(QUELLE, Linie.Richtung.HIN)).is_equal(26600)


func test_ac23_zwei_werte_und_leeres_fenster() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var zwei: Array[int] = [21600, 21601]
	assert_int(AbstandsFenster.ist_abstand_s(zwei, fehler)).is_equal(21601)
	var leer: Array[int] = []
	assert_int(AbstandsFenster.ist_abstand_s(leer, fehler)).is_equal(AbstandsFenster.KEINE)
	assert_int(fehler.wert).is_equal(0)
	assert_int(_haus().ist_abstand_s(QUELLE, Linie.Richtung.HIN)).is_equal(AbstandsFenster.KEINE)


func test_abstand_vor_takt_seit_wird_nicht_eingetragen() -> void:
	var haus: Liniennetz = _haus()
	haus.zustand().linie(QUELLE).takt_seit = T0 + 100
	_fahre(haus, [T0, T0 + 200, T0 + 400])
	assert_array(_hin(haus).abstaende).is_equal([200])


func test_richtungen_haben_getrennte_fenster() -> void:
	var haus: Liniennetz = _haus()
	haus.api().abfahrt_erfolgt(QUELLE, Linie.Richtung.ZURUECK, T0)
	haus.api().abfahrt_erfolgt(QUELLE, Linie.Richtung.HIN, T0 + 10)
	haus.api().abfahrt_erfolgt(QUELLE, Linie.Richtung.ZURUECK, T0 + 50)
	assert_array(_hin(haus).abstaende).is_empty()
	assert_array(haus.zustand().linie(QUELLE).zurueck.abstaende).is_equal([50])


func test_ac38_unbekannte_und_aufgeloeste_linie_aendern_nichts() -> void:
	var haus: Liniennetz = _haus()
	haus.zustand().setzen(Linie.new(QUELLE + 1, SPIELER, [1, 2] as Array[int], 0))
	haus.zustand().linie(QUELLE + 1).status = Linie.Status.AUFGELOEST
	haus.api().abfahrt_erfolgt(99, Linie.Richtung.HIN, T0)
	assert_int(haus._fehler_port.wert()).is_equal(1)
	haus.api().abfahrt_erfolgt(QUELLE + 1, Linie.Richtung.HIN, T0)
	assert_int(haus._fehler_port.wert()).is_equal(2)
	var l: Linie = haus.zustand().linie(QUELLE + 1)
	assert_int(l.hin.letzte_gefahren).is_equal(-1)
	assert_array(l.hin.abstaende).is_empty()
	assert_bool(haus.zustand().hat(99)).is_false()


# --- AC-B1: Bereichsprüfung des Zählers `abfahrt` beim Laden ---

func _abschnitt() -> LiniennetzAbschnitt:
	return LiniennetzAbschnitt.new(_regeln(), _welt())


func _bytes_mit_zaehler(zaehler: int) -> PackedByteArray:
	var a: LiniennetzAbschnitt = _abschnitt()
	var l: Linie = Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], 0)
	l.zaehler_abfahrt = zaehler
	a.zustand().setzen(l)
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = a.schluessel()
	s.version = a.version()
	a.abschnitt_schreiben(s)
	var e: WertbaumKodierer.Ergebnis = s.kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


func _laden(zaehler: int) -> LiniennetzAbschnitt:
	var d: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(_bytes_mit_zaehler(zaehler))
	assert_bool(d.ok).is_true()
	var ziel: LiniennetzAbschnitt = _abschnitt()
	var ok: bool = ziel.abschnitt_lesen(AbschnittLeser.new(d.wert as Array), 1)
	return ziel if ok else null


func test_acb1_untere_grenze_null_wird_geladen() -> void:
	var a: LiniennetzAbschnitt = _laden(0)
	assert_object(a).is_not_null()
	assert_int(a.zustand().linie(QUELLE).zaehler_abfahrt).is_equal(0)


func test_acb1_obere_grenze_2_hoch_32_wird_geladen() -> void:
	var a: LiniennetzAbschnitt = _laden(GRENZE_ZAEHLER)
	assert_object(a).is_not_null()
	assert_int(a.zustand().linie(QUELLE).zaehler_abfahrt).is_equal(GRENZE_ZAEHLER)


func test_acb1_ueber_2_hoch_32_ist_ungueltig() -> void:
	assert_object(_laden(GRENZE_ZAEHLER + 1)).is_null()


func test_acb1_negativer_zaehler_ist_ungueltig() -> void:
	assert_object(_laden(-1)).is_null()
