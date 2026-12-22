## Prüft die Lesesicht je Linie (Liniennetz Story 022, AC-64, TR-liniennetz-008).
## Werte: R1 mit N = 6, Schwelle 250 pm; Fenster aus AC-21 (Summe 151200, Mittel 25200 s).
extends GdUnitTestSuite

const SPIELER: int = 1
const QUELLE_A: int = 100
const QUELLE_B: int = 101
const T_JETZT: int = 1794200000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const T6: int = 21600
const FENSTER_AC21: Array[int] = [21600, 21600, 43200, 21600, 21600, 21600]
const UMLAUF: int = 204840


## Fake: fester Umlauf für jede Hafenfolge ab 2 Häfen; zählt die Aufrufe.
class FakeQuelle extends UmlaufQuelle:
	var aufrufe: int = 0

	func umlauf_s(haefen: Array[int], _bezugsklasse: int) -> int:
		aufrufe += 1
		return UMLAUF if haefen.size() >= 2 else UmlaufQuelle.KEINE


func _regeldaten() -> LiniennetzRegeldaten:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _haus() -> Liniennetz:
	var haus: Liniennetz = Liniennetz.new(KernEinstellungen.new(), _regeldaten(),
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	return haus


func _linie(haus: Liniennetz, quelle: int, haefen: Array[int], stufe: int) -> Linie:
	var l: Linie = Linie.new(quelle, SPIELER, haefen, stufe)
	haus.zustand().setzen(l)
	return l


func _sicht(haus: Liniennetz) -> LiniennetzLesesicht:
	var z: Dictionary[int, int] = {QUELLE_A: 1, QUELLE_B: 1, 102: 1}
	return LiniennetzLesesicht.aufbauen(haus.zustand(), _regeldaten(), FakeQuelle.new(), z, T_JETZT)


func _bytes(haus: Liniennetz) -> PackedByteArray:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = haus.schluessel()
	s.version = haus.version()
	haus.abschnitt_schreiben(s)
	var e: WertbaumKodierer.Ergebnis = s.kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


func _fenster_fuellen(r: RichtungZustand, werte: Array[int]) -> void:
	for w: int in werte:
		r.abstaende.append(w)


func test_ac64_felder_je_linie_bei_stufe_3_und_fenster_ac21() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, QUELLE_A, [1, 2, 3] as Array[int], 3)
	_fenster_fuellen(l.hin, FENSTER_AC21)
	l.hin.letzte_abfahrt = T_JETZT - 100
	var vorher: PackedByteArray = _bytes(haus)
	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_A)
	assert_int(s.quelle).is_equal(QUELLE_A)
	assert_int(s.besitzer).is_equal(SPIELER)
	assert_array(s.haefen).is_equal([1, 2, 3] as Array[int])
	assert_int(s.status).is_equal(Linie.Status.AKTIV)
	assert_int(s.takt_h).is_equal(6)
	assert_int(s.abfahrten_je_tag).is_equal(4)
	assert_int(s.ist_abstand_h_hin).is_equal(7)
	assert_int(s.ist_abstand_h_zurueck).is_equal(LiniennetzLesesicht.KEINE)
	# Mittel 25200 s bei Soll 21600 s liegt unter der Grenze 1,25: nicht zu langsam; Rückrichtung leer.
	assert_int(s.lage).is_equal(LageUrteil.Lage.WIRD_GEMESSEN)
	assert_int(s.lage_grund).is_equal(LageGrund.Grund.KEINE)
	assert_int(s.schiffe_bedarf).is_equal(SchiffeBedarf.bedarf(UMLAUF, T6))
	assert_array(s.schiffe_bedarf_je_stufe).is_equal([3, 5, 8, 10] as Array[int])
	assert_array(_bytes(haus)).is_equal(vorher)


func test_frei_ab_je_richtung() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, QUELLE_A, [1, 2] as Array[int], 3)
	l.hin.letzte_abfahrt = T_JETZT + 1000
	l.zurueck.letzte_abfahrt = T_JETZT - 3 * T6
	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_A)
	assert_int(s.frei_ab_hin).is_equal(T_JETZT + 1000 + T6)
	assert_int(s.frei_ab_zurueck).is_equal(T_JETZT)
	var b: Linie = _linie(haus, QUELLE_B, [1, 2] as Array[int], 3)
	assert_int(b.hin.letzte_abfahrt).is_equal(Linie.KEINE)
	var sb: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_B)
	assert_int(sb.frei_ab_hin).is_equal(T_JETZT)
	assert_int(sb.frei_ab_zurueck).is_equal(T_JETZT)


func test_stunden_runden_und_keine_bleibt_keine() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, QUELLE_A, [1, 2] as Array[int], 3)
	l.hin.abstaende.append(5400)  # 1,5 h rundet auf 2
	l.zurueck.abstaende.append(5399)  # rundet auf 1
	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_A)
	assert_int(s.ist_abstand_h_hin).is_equal(2)
	assert_int(s.ist_abstand_h_zurueck).is_equal(1)
	_linie(haus, QUELLE_B, [1, 2] as Array[int], 3)
	var leer: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_B)
	assert_int(leer.ist_abstand_h_hin).is_equal(LiniennetzLesesicht.KEINE)


func test_lage_hinkt_und_ohne_schiffe() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, QUELLE_A, [1, 2] as Array[int], 3)
	_fenster_fuellen(l.hin, [43200, 43200, 43200, 43200, 43200, 43200] as Array[int])
	_fenster_fuellen(l.zurueck, [T6, T6, T6, T6, T6, T6] as Array[int])
	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_A)
	assert_int(s.lage).is_equal(LageUrteil.Lage.HINKT)
	assert_int(s.lage_grund).is_equal(LageGrund.Grund.ABSTAENDE)
	assert_int(s.ist_abstand_h_hin).is_equal(12)
	var ohne: Dictionary[int, int] = {QUELLE_A: 0}
	var sicht: LiniennetzLesesicht = LiniennetzLesesicht.aufbauen(haus.zustand(), _regeldaten(),
			FakeQuelle.new(), ohne, T_JETZT)
	assert_int(sicht.linie(QUELLE_A).lage).is_equal(LageUrteil.Lage.OHNE_SCHIFFE)


func test_aufgeloeste_linie_hat_lage_und_grund_keine() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, QUELLE_A, [1, 2] as Array[int], 3)
	l.status = Linie.Status.AUFGELOEST
	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_A)
	assert_int(s.status).is_equal(Linie.Status.AUFGELOEST)
	assert_int(s.lage).is_equal(LiniennetzLesesicht.KEINE)
	assert_int(s.lage_grund).is_equal(LageGrund.Grund.KEINE)


func test_je_hafen_sortierte_quellen_ohne_aufgeloeste() -> void:
	var haus: Liniennetz = _haus()
	_linie(haus, QUELLE_B, [2, 3] as Array[int], 0)
	_linie(haus, QUELLE_A, [1, 2] as Array[int], 0)
	var weg: Linie = _linie(haus, 102, [2, 4] as Array[int], 0)
	weg.status = Linie.Status.AUFGELOEST
	var sicht: LiniennetzLesesicht = _sicht(haus)
	assert_array(sicht.linien_je_hafen(2)).is_equal([QUELLE_A, QUELLE_B] as Array[int])
	assert_array(sicht.linien_je_hafen(1)).is_equal([QUELLE_A] as Array[int])
	assert_array(sicht.linien_je_hafen(4)).is_empty()
	assert_array(sicht.linien_je_hafen(99)).is_empty()


func test_metadaten_der_registersicht() -> void:
	var haus: Liniennetz = _haus()
	_linie(haus, QUELLE_A, [1, 2] as Array[int], 0)
	var sicht: LiniennetzLesesicht = _sicht(haus)
	assert_int(sicht.snapshot_id).is_equal(-1)
	assert_int(sicht.gueltig_ab_s).is_equal(T_JETZT)
	assert_bool(sicht.hat(QUELLE_A)).is_true()
	assert_object(sicht.linie(999)).is_null()


func test_schreiben_in_rueckgaben_aendert_pruefsumme_und_zweite_lesung_nicht() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, QUELLE_A, [1, 2] as Array[int], 3)
	_fenster_fuellen(l.hin, FENSTER_AC21)
	var vorher: PackedByteArray = _bytes(haus)
	var sicht: LiniennetzLesesicht = _sicht(haus)
	var s: LiniennetzLesesicht.LinienSicht = sicht.linie(QUELLE_A)
	s.haefen.append(77)
	s.schiffe_bedarf_je_stufe.clear()
	s.takt_h = 99
	sicht.linien()[0].haefen.clear()
	sicht.linien_je_hafen(1).append(5)
	var zweite: LiniennetzLesesicht.LinienSicht = sicht.linie(QUELLE_A)
	assert_array(zweite.haefen).is_equal([1, 2] as Array[int])
	assert_array(zweite.schiffe_bedarf_je_stufe).is_equal([3, 5, 8, 10] as Array[int])
	assert_int(zweite.takt_h).is_equal(6)
	assert_array(sicht.linien_je_hafen(1)).is_equal([QUELLE_A] as Array[int])
	assert_array(_bytes(haus)).is_equal(vorher)
	assert_array(l.haefen).is_equal([1, 2] as Array[int])


func test_sicht_haelt_keine_zustandsobjekte_und_ist_vom_zustand_entkoppelt() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = _linie(haus, QUELLE_A, [1, 2] as Array[int], 3)
	var sicht: LiniennetzLesesicht = _sicht(haus)
	l.takt_stufe = 0
	l.status = Linie.Status.AUFGELOEST
	assert_int(sicht.linie(QUELLE_A).takt_h).is_equal(6)
	assert_int(sicht.linie(QUELLE_A).status).is_equal(Linie.Status.AKTIV)


func test_unbekannte_stufe_und_umlauffehler_liefern_keine() -> void:
	var haus: Liniennetz = _haus()
	_linie(haus, QUELLE_A, [1, 2] as Array[int], 9)
	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_A)
	assert_int(s.takt_h).is_equal(LiniennetzLesesicht.KEINE)
	assert_int(s.lage).is_equal(LiniennetzLesesicht.KEINE)
	_linie(haus, QUELLE_B, [1] as Array[int], 3)
	var e: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_B)
	assert_int(e.schiffe_bedarf).is_equal(LiniennetzLesesicht.KEINE)
	assert_array(e.schiffe_bedarf_je_stufe).is_empty()


func test_bau_ohne_wirkung_auf_fehlerzaehler() -> void:
	var haus: Liniennetz = _haus()
	_linie(haus, QUELLE_A, [1, 2] as Array[int], 3)
	var vorher: int = haus._fehler_port.wert()
	_sicht(haus)
	assert_int(haus._fehler_port.wert()).is_equal(vorher)


# Nachweis Story 032 (ADR-0015 Nachtrag 2026-12-22): Die Sicht trägt den Umlauf der Linie, den sie für den Bedarf ohnehin rechnet.
func test_umlauf_s_steht_in_der_sicht_der_linie() -> void:
	# Arrange
	var haus: Liniennetz = _haus()
	_linie(haus, QUELLE_A, [1, 2, 3] as Array[int], 3)

	# Act
	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_A)

	# Assert
	assert_int(s.umlauf_s).is_equal(UMLAUF)


func test_umlauffehler_liefert_keinen_umlauf() -> void:
	var haus: Liniennetz = _haus()
	_linie(haus, QUELLE_B, [1] as Array[int], 3)

	var s: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_B)

	assert_int(s.umlauf_s).is_equal(LiniennetzLesesicht.KEINE)


func test_kopie_traegt_den_umlauf() -> void:
	var haus: Liniennetz = _haus()
	_linie(haus, QUELLE_A, [1, 2, 3] as Array[int], 3)

	var k: LiniennetzLesesicht.LinienSicht = _sicht(haus).linie(QUELLE_A).kopieren()

	assert_int(k.umlauf_s).is_equal(UMLAUF)
