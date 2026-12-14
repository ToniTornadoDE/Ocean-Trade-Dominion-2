## Prüft `abfahrt_storniert` (Liniennetz Story 017, AC-79, AC-80, AC-89 Teil `abfahrt_storniert`).
extends GdUnitTestSuite

const SPIELER: int = 1
const QUELLE: int = 8388608
const UNBEKANNT: int = 8388999
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const STUFE: int = 3
const GEFAHREN: int = 1794090000
const T_AUFRUF: int = 1794095000
const ABSTAENDE: Array[int] = [21600, 21700]


func _haus(stufe: int = STUFE, gefahren: int = GEFAHREN, abfahrt: int = 1794133200) -> Liniennetz:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(p.ok()).is_true()
	var haus: Liniennetz = Liniennetz.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	var l: Linie = Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], stufe)
	l.hin.letzte_gefahren = gefahren
	l.hin.letzte_abfahrt = abfahrt
	l.hin.abstaende = ABSTAENDE.duplicate()
	l.zaehler_abfahrt = 7
	haus.zustand().setzen(l)
	return haus


func _hin(haus: Liniennetz) -> RichtungZustand:
	return haus.zustand().linie(QUELLE).hin


func _summe(haus: Liniennetz) -> int:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = &"liniennetz"
	s.version = haus._abschnitt.version()
	haus.abschnitt_schreiben(s)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([s] as Array[AbschnittSchreiber])
	assert_bool(e.ok).is_true()
	return e.wert


func test_ac79_n1_erste_zeit_letzte_gefahren_gewinnt() -> void:
	var haus: Liniennetz = _haus()
	var z: Array[int] = haus.api().abfahrt_storniert(QUELLE, Linie.Richtung.HIN, 1, T_AUFRUF)
	assert_array(z).is_equal([1794111600] as Array[int])
	assert_int(_hin(haus).letzte_abfahrt).is_equal(1794111600)
	assert_array(_hin(haus).abstaende).is_equal(ABSTAENDE)
	assert_int(_hin(haus).letzte_gefahren).is_equal(GEFAHREN)
	assert_int(haus.zustand().linie(QUELLE).zaehler_abfahrt).is_equal(7)
	assert_int(haus._fehler_port.wert()).is_equal(0)


func test_aufrufsekunde_gewinnt_und_weitere_zeiten_takt_dahinter() -> void:
	var haus: Liniennetz = _haus(STUFE, 1794000000)
	var z: Array[int] = haus.api().abfahrt_storniert(QUELLE, Linie.Richtung.HIN, 2, T_AUFRUF)
	assert_array(z).is_equal([T_AUFRUF + 1, T_AUFRUF + 1 + 21600] as Array[int])
	assert_int(_hin(haus).letzte_abfahrt).is_equal(T_AUFRUF + 1 + 21600)


func test_letzte_gefahren_keine_beginnt_bei_aufrufsekunde_plus_eins() -> void:
	var haus: Liniennetz = _haus(STUFE, RichtungZustand.KEINE)
	var z: Array[int] = haus.api().abfahrt_storniert(QUELLE, Linie.Richtung.HIN, 1, T_AUFRUF)
	assert_array(z).is_equal([T_AUFRUF + 1] as Array[int])


func test_ac80_n0_setzt_letzte_abfahrt_auf_letzte_gefahren() -> void:
	var haus: Liniennetz = _haus()
	var z: Array[int] = haus.api().abfahrt_storniert(QUELLE, Linie.Richtung.HIN, 0, T_AUFRUF)
	assert_array(z).is_empty()
	assert_int(_hin(haus).letzte_abfahrt).is_equal(GEFAHREN)
	var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, 1794100000)
	assert_int(r.t_abfahrt).is_equal(1794111600)
	assert_int(haus._fehler_port.wert()).is_equal(0)


func test_n0_ohne_letzte_gefahren_setzt_keine() -> void:
	var haus: Liniennetz = _haus(STUFE, RichtungZustand.KEINE)
	haus.api().abfahrt_storniert(QUELLE, Linie.Richtung.HIN, 0, T_AUFRUF)
	assert_int(_hin(haus).letzte_abfahrt).is_equal(RichtungZustand.KEINE)


func test_kennung_nicht_wiederverwendet() -> void:
	var haus: Liniennetz = _haus()
	haus.api().abfahrt_storniert(QUELLE, Linie.Richtung.HIN, 1, T_AUFRUF)
	var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T_AUFRUF)
	# Storno verbraucht keine Kennung; die nächste Reservierung vergibt den Zählerstand 7 und erhöht ihn.
	assert_int(r.kennung).is_equal(7)
	assert_int(haus.zustand().linie(QUELLE).zaehler_abfahrt).is_equal(8)


func test_andere_richtung_bleibt_unberuehrt() -> void:
	var haus: Liniennetz = _haus()
	var vorher: int = haus.zustand().linie(QUELLE).zurueck.letzte_abfahrt
	haus.api().abfahrt_storniert(QUELLE, Linie.Richtung.HIN, 2, T_AUFRUF)
	assert_int(haus.zustand().linie(QUELLE).zurueck.letzte_abfahrt).is_equal(vorher)


func test_ac89_unbekannte_linie() -> void:
	var haus: Liniennetz = _haus()
	var vorher: int = _summe(haus)
	var z: Array[int] = haus.api().abfahrt_storniert(UNBEKANNT, Linie.Richtung.HIN, 2, T_AUFRUF)
	assert_array(z).is_empty()
	assert_int(_summe(haus)).is_equal(vorher)
	assert_int(haus._fehler_port.wert()).is_equal(1)


func test_ac89_aufgeloeste_linie() -> void:
	var haus: Liniennetz = _haus()
	haus.zustand().linie(QUELLE).status = Linie.Status.AUFGELOEST
	var vorher: int = _summe(haus)
	var z: Array[int] = haus.api().abfahrt_storniert(QUELLE, Linie.Richtung.HIN, 2, T_AUFRUF)
	assert_array(z).is_empty()
	assert_int(_summe(haus)).is_equal(vorher)
	assert_int(haus._fehler_port.wert()).is_equal(1)


func test_negatives_n_und_unbekannte_stufe_melden_fehler_ohne_zustandsaenderung() -> void:
	var haus: Liniennetz = _haus()
	var vorher: int = _summe(haus)
	assert_array(haus.api().abfahrt_storniert(QUELLE, Linie.Richtung.HIN, -1, T_AUFRUF)).is_empty()
	assert_int(haus._fehler_port.wert()).is_equal(1)
	assert_str(String(haus._fehler_port.erste_art())).is_equal("abfahrt_storniert_anzahl_negativ")
	assert_int(_summe(haus)).is_equal(vorher)
	var h2: Liniennetz = _haus(99)
	var v2: int = _summe(h2)
	assert_array(h2.api().abfahrt_storniert(QUELLE, Linie.Richtung.HIN, 2, T_AUFRUF)).is_empty()
	assert_int(h2._fehler_port.wert()).is_equal(1)
	assert_str(String(h2._fehler_port.erste_art())).is_equal("abfahrt_storniert_takt_stufe_unbekannt")
	assert_int(_summe(h2)).is_equal(v2)
