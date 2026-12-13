## Prüft den Zustandsabschnitt des Liniennetzes (Liniennetz Story 004, AC-58, AC-50 bis AC-52,
## TR-liniennetz-002). Der Weg läuft über Schreiber, Wertbaum-Kodierer und -Dekodierer und
## Prüfsumme, wie ihn der Spielstand nimmt.
extends GdUnitTestSuite

const _STUFEN_R1: Array[int] = [86400, 43200, 28800, 21600]
const _STUFEN_R2: Array[int] = [86400, 43200, 28800, 14400]
const _STUFEN_R3: Array[int] = [86400, 43200, 28800]


func _regeln(stufen: Array[int], fenster: int = 6) -> LiniennetzRegeldaten:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(stufen, 4, 12, fenster, 250)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _welt(ohne_hafen: int = 0) -> WeltLeser:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for eintrag: Variant in daten["haefen"] as Array:
		if str((eintrag as Dictionary)["id"]) != str(ohne_hafen):
			haefen.append(eintrag)
	daten["haefen"] = haefen
	return WeltLeser.aus_abschnitt(daten)


func _abschnitt(stufen: Array[int] = _STUFEN_R1, fenster: int = 6, ohne_hafen: int = 0) -> LiniennetzAbschnitt:
	return LiniennetzAbschnitt.new(_regeln(stufen, fenster), _welt(ohne_hafen))


func _linie(quelle: int, stufe: int, haefen: Array[int]) -> Linie:
	var l: Linie = Linie.new(quelle, 1, haefen, stufe)
	l.zaehler_abfahrt = 2
	return l


func _schreiber(a: LiniennetzAbschnitt) -> AbschnittSchreiber:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = a.schluessel()
	s.version = a.version()
	a.abschnitt_schreiben(s)
	return s


func _bytes(a: LiniennetzAbschnitt) -> PackedByteArray:
	var e: WertbaumKodierer.Ergebnis = _schreiber(a).kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


func _summe(a: LiniennetzAbschnitt) -> String:
	var abschnitte: Array[AbschnittSchreiber] = [_schreiber(a)]
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(abschnitte)
	assert_bool(e.ok).is_true()
	return e.als_text()


func _leser(bytes: PackedByteArray) -> AbschnittLeser:
	var d: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(bytes)
	assert_bool(d.ok).is_true()
	return AbschnittLeser.new(d.wert as Array)


func _gefuellt(a: LiniennetzAbschnitt) -> void:
	# Anlegereihenfolge absichtlich nicht aufsteigend (AC-58).
	for q: int in [20971520, 8388609, 8388608]:
		var l: Linie = _linie(q, 3, [1, 2, 3])
		l.hin.abstaende = [10, 20, 30]
		a.zustand().setzen(l)
	var k: Linie = a.zustand().linie(8388609)
	k.takt_seit = 500
	k.hin.letzte_abfahrt = 1794100000
	k.hin.letzte_gefahren = 1794090000


func test_ac58_schluessel_version_und_reihenfolge_nach_quelle() -> void:
	var a: LiniennetzAbschnitt = _abschnitt()
	_gefuellt(a)
	assert_str(String(a.schluessel())).is_equal("liniennetz")
	assert_int(a.version()).is_equal(1)
	var w: Array = _schreiber(a).werte()
	assert_int(w[0]).is_equal(3)
	# Linie 1: quelle, besitzer, haefen, takt_stufe, takt_seit, status, dann HIN.
	assert_int(w[1]).is_equal(8388608)
	assert_int(w[2]).is_equal(1)
	assert_array(w[3] as Array).is_equal([1, 2, 3])
	assert_int(w[4]).is_equal(3)
	assert_int(w[5]).is_equal(Linie.KEINE)
	assert_int(w[6]).is_equal(Linie.Status.AKTIV)
	assert_int(w[7]).is_equal(Linie.KEINE)
	assert_array(w[9] as Array).is_equal([10, 20, 30])
	# Zweite und dritte Linie folgen aufsteigend; letzter Wert der Linie ist zaehler_abfahrt.
	assert_int(w[13]).is_equal(2)
	assert_int(w[14]).is_equal(8388609)
	assert_int(w[27]).is_equal(20971520)


func test_ac58_laden_und_weiterschreiben_ist_bytegleich() -> void:
	var a: LiniennetzAbschnitt = _abschnitt()
	_gefuellt(a)
	var bytes: PackedByteArray = _bytes(a)
	var summe: String = _summe(a)
	var b: LiniennetzAbschnitt = _abschnitt()
	assert_bool(b.abschnitt_lesen(_leser(bytes), 1)).is_true()
	assert_bool(_bytes(b) == bytes).is_true()
	assert_str(_summe(b)).is_equal(summe)
	assert_array(b.zustand().quellen()).is_equal([8388608, 8388609, 20971520])
	assert_int(b.zustand().linie(8388609).hin.letzte_abfahrt).is_equal(1794100000)
	assert_int(b.zustand().linie(8388608).takt_seit).is_equal(Linie.KEINE)


func test_ac58_gleicher_zustand_andere_anlegereihenfolge_gleiche_bytes() -> void:
	var a: LiniennetzAbschnitt = _abschnitt()
	var b: LiniennetzAbschnitt = _abschnitt()
	for q: int in [1, 2, 3]:
		a.zustand().setzen(_linie(q, 0, [1, 2]))
	for q: int in [3, 1, 2]:
		b.zustand().setzen(_linie(q, 0, [1, 2]))
	assert_bool(_bytes(a) == _bytes(b)).is_true()


func test_ac50_index_und_fenster_bleiben_bei_geaenderten_stufen() -> void:
	var a: LiniennetzAbschnitt = _abschnitt(_STUFEN_R1)
	_gefuellt(a)
	var b: LiniennetzAbschnitt = _abschnitt(_STUFEN_R2)
	assert_bool(b.abschnitt_lesen(_leser(_bytes(a)), 1)).is_true()
	var l: Linie = b.zustand().linie(8388609)
	assert_int(l.takt_stufe).is_equal(3)
	assert_int(l.hin.letzte_abfahrt).is_equal(1794100000)
	assert_array(l.hin.abstaende).is_equal([10, 20, 30])


func test_ac51_index_ausserhalb_der_stufen_scheitert_ohne_teilzustand() -> void:
	var a: LiniennetzAbschnitt = _abschnitt(_STUFEN_R1)
	_gefuellt(a)
	var bytes: PackedByteArray = _bytes(a)
	var b: LiniennetzAbschnitt = _abschnitt(_STUFEN_R3)
	b.zustand().setzen(_linie(7, 0, [1, 2]))
	assert_bool(b.abschnitt_lesen(_leser(bytes), 1)).is_false()
	assert_array(b.zustand().quellen()).is_equal([7])


func test_ac52_fehlender_hafen_scheitert() -> void:
	var a: LiniennetzAbschnitt = _abschnitt()
	_gefuellt(a)
	var welt: WeltLeser = _welt(3)
	assert_bool(welt.hat_kennung(&"hafen", 3)).is_false()
	var b: LiniennetzAbschnitt = LiniennetzAbschnitt.new(_regeln(_STUFEN_R1), welt)
	assert_bool(b.abschnitt_lesen(_leser(_bytes(a)), 1)).is_false()
	assert_int(b.zustand().anzahl()).is_equal(0)


func test_kleineres_fenster_entfernt_aelteste_werte() -> void:
	var a: LiniennetzAbschnitt = _abschnitt(_STUFEN_R1, 8)
	var l: Linie = _linie(1, 0, [1, 2])
	l.hin.abstaende = [1, 2, 3, 4, 5, 6, 7, 8]
	l.zurueck.abstaende = [1, 2]
	a.zustand().setzen(l)
	var b: LiniennetzAbschnitt = _abschnitt(_STUFEN_R1, 4)
	assert_bool(b.abschnitt_lesen(_leser(_bytes(a)), 1)).is_true()
	assert_array(b.zustand().linie(1).hin.abstaende).is_equal([5, 6, 7, 8])
	assert_array(b.zustand().linie(1).zurueck.abstaende).is_equal([1, 2])


func test_unbekannte_version_und_rest_scheitern() -> void:
	var a: LiniennetzAbschnitt = _abschnitt()
	_gefuellt(a)
	var bytes: PackedByteArray = _bytes(a)
	assert_bool(_abschnitt().abschnitt_lesen(_leser(bytes), 2)).is_false()
	var werte: Array = _schreiber(a).werte().duplicate()
	werte.append(9)
	assert_bool(_abschnitt().abschnitt_lesen(AbschnittLeser.new(werte), 1)).is_false()
	assert_bool(_abschnitt().abschnitt_lesen(AbschnittLeser.new([1]), 1)).is_false()
	assert_bool(_abschnitt().abschnitt_lesen(AbschnittLeser.new([-1]), 1)).is_false()


func test_leerer_zustand_rund() -> void:
	var a: LiniennetzAbschnitt = _abschnitt()
	var b: LiniennetzAbschnitt = _abschnitt()
	assert_bool(b.abschnitt_lesen(_leser(_bytes(a)), 1)).is_true()
	assert_int(b.zustand().anzahl()).is_equal(0)
