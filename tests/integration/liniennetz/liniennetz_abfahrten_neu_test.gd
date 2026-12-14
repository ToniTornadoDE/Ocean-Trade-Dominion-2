## Prüft `abfahrten_neu` beim Taktwechsel (Liniennetz Story 015, AC-41 bis AC-44, AC-89 Teil
## `abfahrten_neu`, Edge Cases n = 0 und n < 0, Kopie, kein Schreiben in `abstaende`).
extends GdUnitTestSuite

const SPIELER: int = 1
const QUELLE: int = 8388608
const T_KOMMANDO: int = 1794110000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]


func _regeln() -> LiniennetzRegeldaten:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


# Linie in [param stufe] (Stufe nach dem Wechsel), `letzte_gefahren` und `letzte_abfahrt` der Richtung hin.
func _haus(stufe: int, gefahren: int, abfahrt: int = RichtungZustand.KEINE) -> Liniennetz:
	var haus: Liniennetz = Liniennetz.new(KernEinstellungen.new(), _regeln(), WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	var l: Linie = Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], stufe)
	l.hin.letzte_gefahren = gefahren
	l.hin.letzte_abfahrt = abfahrt
	haus.zustand().setzen(l)
	return haus


func _hin(haus: Liniennetz) -> RichtungZustand:
	return haus.zustand().linie(QUELLE).hin


func _fehler(haus: Liniennetz) -> int:
	return haus._fehler_port.wert()


func test_ac41_verdichten_letzte_gefahren_gewinnt() -> void:
	var haus: Liniennetz = _haus(3, 1794100000, 1794150000)
	var z: Array[int] = haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 2, T_KOMMANDO)
	assert_array(z).is_equal([1794121600, 1794143200] as Array[int])
	assert_int(_hin(haus).letzte_abfahrt).is_equal(1794143200)


func test_ac42_kommandosekunde_gewinnt() -> void:
	var haus: Liniennetz = _haus(3, 1794080000)
	var z: Array[int] = haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 2, T_KOMMANDO)
	assert_array(z).is_equal([1794110001, 1794131601] as Array[int])
	assert_int(_hin(haus).letzte_abfahrt).is_equal(1794131601)


func test_ac43_strecken() -> void:
	var haus: Liniennetz = _haus(1, 1794100000, 1794121600)
	var z: Array[int] = haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 2, T_KOMMANDO)
	assert_array(z).is_equal([1794143200, 1794186400] as Array[int])
	assert_int(_hin(haus).letzte_abfahrt).is_equal(1794186400)


func test_ac44_letzte_gefahren_keine() -> void:
	var haus: Liniennetz = _haus(3, RichtungZustand.KEINE)
	var z: Array[int] = haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 2, T_KOMMANDO)
	assert_array(z).is_equal([1794110001, 1794131601] as Array[int])
	assert_int(_hin(haus).letzte_abfahrt).is_equal(1794131601)


func test_ac89_unbekannte_und_aufgeloeste_linie() -> void:
	var haus: Liniennetz = _haus(3, 1794100000, 1794150000)
	assert_array(haus.api().abfahrten_neu(QUELLE + 1, Linie.Richtung.HIN, 2, T_KOMMANDO)).is_empty()
	assert_int(_fehler(haus)).is_equal(1)
	haus.zustand().linie(QUELLE).status = Linie.Status.AUFGELOEST
	var vorher: LiniennetzZustand = haus.zustand().kopieren()
	assert_array(haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 2, T_KOMMANDO)).is_empty()
	assert_int(_fehler(haus)).is_equal(2)
	assert_int(_hin(haus).letzte_abfahrt).is_equal(1794150000)
	assert_int(haus.zustand().linie(QUELLE).takt_stufe).is_equal(vorher.linie(QUELLE).takt_stufe)


func test_n_null_leer_letzte_abfahrt_bleibt_kein_fehler() -> void:
	var haus: Liniennetz = _haus(3, 1794100000, 1794150000)
	assert_array(haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 0, T_KOMMANDO)).is_empty()
	assert_int(_hin(haus).letzte_abfahrt).is_equal(1794150000)
	assert_int(_fehler(haus)).is_equal(0)


func test_n_negativ_ist_fehlaufruf() -> void:
	var haus: Liniennetz = _haus(3, 1794100000, 1794150000)
	assert_array(haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, -1, T_KOMMANDO)).is_empty()
	assert_int(_hin(haus).letzte_abfahrt).is_equal(1794150000)
	assert_int(_fehler(haus)).is_equal(1)


func test_schreibt_nicht_in_abstaende_und_nicht_in_andere_richtung() -> void:
	var haus: Liniennetz = _haus(3, 1794100000, 1794150000)
	var l: Linie = haus.zustand().linie(QUELLE)
	l.hin.abstaende.append_array([21600, 21600] as Array[int])
	l.zurueck.letzte_abfahrt = 1794140000
	haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 3, T_KOMMANDO)
	assert_array(l.hin.abstaende).is_equal([21600, 21600] as Array[int])
	assert_int(l.hin.letzte_gefahren).is_equal(1794100000)
	assert_int(l.zurueck.letzte_abfahrt).is_equal(1794140000)
	assert_array(l.zurueck.abstaende).is_empty()


func test_rueckgabe_ist_eigene_kopie() -> void:
	var haus: Liniennetz = _haus(3, 1794100000)
	var z: Array[int] = haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 2, T_KOMMANDO)
	z[0] = 0
	var z2: Array[int] = haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 2, T_KOMMANDO)
	assert_int(z2[0]).is_equal(1794121600)


func test_zeitfolge_rein_ohne_zustand() -> void:
	var z: Array[int] = AbfahrtenNeu.zeiten(1794100000, 21600, T_KOMMANDO, 3)
	assert_array(z).is_equal([1794121600, 1794143200, 1794164800] as Array[int])
	assert_array(AbfahrtenNeu.zeiten(RichtungZustand.KEINE, 21600, T_KOMMANDO, 0)).is_empty()
