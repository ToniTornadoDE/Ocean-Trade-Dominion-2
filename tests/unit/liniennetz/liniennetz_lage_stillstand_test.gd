## Prüft Stillstand, `ohne_schiffe` und `lage_grund` (Liniennetz Story 020, AC-26, AC-27, AC-28,
## AC-87, AC-90, AC-47, TR-liniennetz-008 und 009). Werte: R1 mit N = 6, Schwelle 250 pm.
extends GdUnitTestSuite

const N: int = 6
const SCHWELLE: int = 250
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const LAENGSTER: int = 86400
const T6: int = 21600
const LETZTE: int = 1794100000
const SPIELER: int = 1
const QUELLE: int = 100


func _richtung(abstaende: Array, letzte: int) -> RichtungZustand:
	var r: RichtungZustand = RichtungZustand.new()
	for w: int in abstaende:
		r.abstaende.append(w)
	r.letzte_abfahrt = letzte
	return r


func _soll(letzte: int) -> RichtungZustand:
	return _richtung([T6, T6, T6, T6, T6, T6], letzte)


func _lage(hin: RichtungZustand, zurueck: RichtungZustand, takt_s: int, t_jetzt: int,
		schiffe: int) -> LageUrteil.Lage:
	return LageUrteil.lage(hin, zurueck, takt_s, LAENGSTER, N, SCHWELLE, t_jetzt, schiffe)


func _grund(hin: RichtungZustand, zurueck: RichtungZustand, takt_s: int, t_jetzt: int,
		schiffe: int) -> LageGrund.Grund:
	var lage: LageUrteil.Lage = _lage(hin, zurueck, takt_s, t_jetzt, schiffe)
	return LageGrund.grund(lage, hin, zurueck, takt_s, N, SCHWELLE)


func test_ac26_stillstand_grenze_in_beiden_richtungen() -> void:
	var grenze: int = LETZTE + 2 * T6
	assert_int(_lage(_soll(LETZTE), _soll(grenze), T6, grenze, 1)).is_equal(LageUrteil.Lage.IM_TAKT)
	assert_int(_lage(_soll(LETZTE), _soll(grenze), T6, grenze + 1, 1)).is_equal(LageUrteil.Lage.HINKT)
	assert_int(_lage(_soll(grenze), _soll(LETZTE), T6, grenze + 1, 1)).is_equal(LageUrteil.Lage.HINKT)


func test_ac27_zukunft_und_keine_loesen_keinen_stillstand_aus() -> void:
	var leer_zukunft: RichtungZustand = _richtung([], LETZTE)
	assert_int(_lage(leer_zukunft, _richtung([], RichtungZustand.KEINE), T6, LETZTE - 10000, 1)) \
			.is_equal(LageUrteil.Lage.WIRD_GEMESSEN)
	var leer_keine: RichtungZustand = _richtung([], RichtungZustand.KEINE)
	assert_int(_lage(leer_keine, _richtung([], RichtungZustand.KEINE), T6, LETZTE, 1)) \
			.is_equal(LageUrteil.Lage.WIRD_GEMESSEN)


func test_ac28_ohne_schiffe_hat_vorrang() -> void:
	var hin: RichtungZustand = _soll(LETZTE)
	assert_int(_lage(hin, _soll(LETZTE), T6, LETZTE + 3 * T6, 0)).is_equal(LageUrteil.Lage.OHNE_SCHIFFE)
	assert_int(_lage(hin, _soll(LETZTE), T6, LETZTE + 3 * T6, 1)).is_equal(LageUrteil.Lage.HINKT)
	# Auch ein volles Fenster über der Schwelle ändert nichts an ohne_schiffe.
	var lahm: RichtungZustand = _richtung([100000, 100000, 100000, 100000, 100000, 100000], LETZTE)
	assert_int(_lage(lahm, _soll(LETZTE), T6, LETZTE, 0)).is_equal(LageUrteil.Lage.OHNE_SCHIFFE)


func test_ac87_stillstand_auf_der_laengsten_stufe_ueber_22_tage() -> void:
	var regeln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, N, SCHWELLE)
	var haus: Liniennetz = Liniennetz.new(
			KernEinstellungen.new(), regeln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	haus.zustand().setzen(Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], 0))
	var l: Linie = haus.zustand().linie(QUELLE)
	var naechste: int = 0
	var k: int = 0
	var wechsel: int = 0
	var vorige: LageUrteil.Lage = LageUrteil.Lage.WIRD_GEMESSEN
	for stunde: int in 22 * 24:
		var t: int = stunde * 3600
		while naechste <= t:
			var richtung: Linie.Richtung = Linie.Richtung.HIN if k % 2 == 0 else Linie.Richtung.ZURUECK
			haus.api().abfahrt_reservieren(QUELLE, richtung, naechste)
			haus.api().abfahrt_erfolgt(QUELLE, richtung, naechste)
			k += 1
			naechste = k * 141200
		var lage: LageUrteil.Lage = _lage(l.hin, l.zurueck, 86400, t, 1)
		var erwartet: LageUrteil.Lage = LageUrteil.Lage.WIRD_GEMESSEN if stunde <= 48 \
				else LageUrteil.Lage.UNTERBESETZT
		assert_int(lage).override_failure_message("Stunde %d" % stunde).is_equal(erwartet)
		if lage != vorige:
			wechsel += 1
		vorige = lage
	assert_int(wechsel).is_equal(1)


func test_ac90_lage_grund() -> void:
	var voll_lahm: RichtungZustand = _richtung([27001, 27001, 27001, 27001, 27001, 27001], LETZTE)
	var leer: RichtungZustand = _richtung([], LETZTE)
	# Volles Fenster über der Schwelle, kein Stillstand.
	assert_int(_grund(voll_lahm, _soll(LETZTE), T6, LETZTE, 1)).is_equal(LageGrund.Grund.ABSTAENDE)
	# Leeres Fenster, Abstand seit der letzten Abfahrt 43201.
	assert_int(_grund(leer, _richtung([], LETZTE), T6, LETZTE + 43201, 1)).is_equal(LageGrund.Grund.STILLSTAND)
	# Beides gilt: abstaende gewinnt.
	assert_int(_grund(voll_lahm, _soll(LETZTE), T6, LETZTE + 43201, 1)).is_equal(LageGrund.Grund.ABSTAENDE)
	# Stillstand der einen, Fenster der anderen Richtung: abstaende.
	assert_int(_grund(leer, voll_lahm, T6, LETZTE + 43201, 1)).is_equal(LageGrund.Grund.ABSTAENDE)
	# Frühurteil zählt als abstaende.
	assert_int(_grund(_richtung([27001], LETZTE), _richtung([], LETZTE), T6, LETZTE, 1)) \
			.is_equal(LageGrund.Grund.ABSTAENDE)
	# Alle anderen Lagen: KEINE.
	assert_int(_grund(_soll(LETZTE), _soll(LETZTE), T6, LETZTE, 1)).is_equal(LageGrund.Grund.KEINE)
	assert_int(_grund(leer, leer, T6, LETZTE, 1)).is_equal(LageGrund.Grund.KEINE)
	assert_int(_grund(voll_lahm, voll_lahm, T6, LETZTE + 43201, 0)).is_equal(LageGrund.Grund.KEINE)


func test_lage_grund_unterbesetzt_stillstand() -> void:
	var leer: RichtungZustand = _richtung([], LETZTE)
	var t: int = LETZTE + 172801
	assert_int(_lage(leer, _richtung([], LETZTE), 86400, t, 1)).is_equal(LageUrteil.Lage.UNTERBESETZT)
	assert_int(_grund(leer, _richtung([], LETZTE), 86400, t, 1)).is_equal(LageGrund.Grund.STILLSTAND)


func test_ac47_taktwechsel_laesst_alte_letzte_abfahrt_hinken() -> void:
	var regeln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, N, SCHWELLE)
	var haus: Liniennetz = Liniennetz.new(
			KernEinstellungen.new(), regeln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	var l: Linie = Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], 0)
	var t_kommando: int = LETZTE
	l.hin.letzte_abfahrt = t_kommando - 50000
	l.zurueck.letzte_abfahrt = t_kommando - 50000
	haus.zustand().setzen(l)
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.zeitstempel = t_kommando
	k.nutzdaten[Liniennetz.NUTZ_LINIE] = QUELLE
	k.nutzdaten[Liniennetz.NUTZ_STUFE] = 3
	haus.kommando_anwenden(k)
	var neu: Linie = haus.zustand().linie(QUELLE)
	assert_int(neu.takt_stufe).is_equal(3)
	assert_array(neu.hin.abstaende).is_empty()
	assert_int(_lage(neu.hin, neu.zurueck, T6, t_kommando, 1)).is_equal(LageUrteil.Lage.HINKT)
	assert_int(_grund(neu.hin, neu.zurueck, T6, t_kommando, 1)).is_equal(LageGrund.Grund.STILLSTAND)


func test_lage_aendert_die_zustaende_nicht() -> void:
	var hin: RichtungZustand = _richtung([27001], LETZTE)
	var zurueck: RichtungZustand = _richtung([], LETZTE)
	_grund(hin, zurueck, T6, LETZTE + 99999, 1)
	assert_array(hin.abstaende).is_equal([27001])
	assert_int(hin.letzte_abfahrt).is_equal(LETZTE)
	assert_int(zurueck.letzte_abfahrt).is_equal(LETZTE)
