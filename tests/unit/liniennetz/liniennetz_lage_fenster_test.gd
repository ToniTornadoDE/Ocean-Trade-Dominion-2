## Prüft das Fenster- und Frühurteil der Lage (Liniennetz Story 019, AC-24, AC-25, AC-29, AC-81,
## AC-86, TR-liniennetz-008, TR-liniennetz-009). Werte: R1 mit N = 6, Schwelle 250 pm.
extends GdUnitTestSuite

const N: int = 6
const SCHWELLE: int = 250
const LAENGSTER: int = 86400
const T_JETZT: int = 1000000
const T6: int = 21600


func _richtung(abstaende: Array) -> RichtungZustand:
	var r: RichtungZustand = RichtungZustand.new()
	for w: int in abstaende:
		r.abstaende.append(w)
	r.letzte_abfahrt = T_JETZT - 100
	return r


func _soll() -> RichtungZustand:
	return _richtung([T6, T6, T6, T6, T6, T6])


func _lage(hin: RichtungZustand, zurueck: RichtungZustand, takt_s: int) -> LageUrteil.Lage:
	return LageUrteil.lage(hin, zurueck, takt_s, LAENGSTER, N, SCHWELLE, T_JETZT, 1)


func test_ac24_fenstersumme_grenze() -> void:
	var faelle: Dictionary = {
		151200: [25200, 25200, 25200, 25200, 25200, 25200],
		162000: [27000, 27000, 27000, 27000, 27000, 27000],
		162001: [27000, 27000, 27000, 27000, 27000, 27001],
		172800: [28800, 28800, 28800, 28800, 28800, 28800],
	}
	for summe: int in faelle:
		var erwartet: LageUrteil.Lage = LageUrteil.Lage.IM_TAKT if summe <= 162000 \
				else LageUrteil.Lage.HINKT
		assert_int(_lage(_richtung(faelle[summe]), _soll(), T6)).is_equal(erwartet)
		assert_int(_lage(_soll(), _richtung(faelle[summe]), T6)).is_equal(erwartet)


func test_ac25_fuenf_eintraege_ohne_fruehurteil_wird_gemessen() -> void:
	var fenster: RichtungZustand = _richtung([T6, T6, T6, T6, 500000])
	assert_int(_lage(fenster, _soll(), T6)).is_equal(LageUrteil.Lage.WIRD_GEMESSEN)


func test_ac29_ausreisser_hinkt_und_faellt_nach_sechs_normalen_heraus() -> void:
	var fenster: RichtungZustand = _richtung([T6, T6, T6, T6, T6, 100000])
	assert_int(_lage(fenster, _soll(), T6)).is_equal(LageUrteil.Lage.HINKT)
	for i: int in 6:
		AbstandsFenster.eintragen(fenster.abstaende, T6, N)
	assert_int(_lage(fenster, _soll(), T6)).is_equal(LageUrteil.Lage.IM_TAKT)


func test_ac81_laengste_stufe_ist_unterbesetzt() -> void:
	var summe: RichtungZustand = _richtung([108000, 108000, 108000, 108000, 108000, 108006])
	assert_int(_lage(summe, _soll(), 86400)).is_equal(LageUrteil.Lage.UNTERBESETZT)
	var gleich: RichtungZustand = _richtung([108000, 108000, 108000, 108000, 108000, 108000])
	assert_int(_lage(gleich, _soll(), 86400)).is_equal(LageUrteil.Lage.IM_TAKT)
	assert_int(_lage(summe, _soll(), 43200)).is_equal(LageUrteil.Lage.HINKT)


func test_ac86_fruehurteil_bei_leerer_gegenrichtung() -> void:
	var leer: RichtungZustand = _richtung([])
	assert_int(_lage(_richtung([27001]), leer, T6)).is_equal(LageUrteil.Lage.HINKT)
	assert_int(_lage(_richtung([27000]), leer, T6)).is_equal(LageUrteil.Lage.WIRD_GEMESSEN)
	assert_int(_lage(_richtung([30000, T6, 30000]), leer, T6)).is_equal(LageUrteil.Lage.WIRD_GEMESSEN)
	assert_int(_lage(_richtung([108001]), leer, 86400)).is_equal(LageUrteil.Lage.UNTERBESETZT)


func test_laengste_stufe_ist_das_maximum_nicht_die_letzte_stelle() -> void:
	# Der Aufrufer übergibt max(takt_stufen_s); eine kürzere Stufe wird nie unterbesetzt.
	var fenster: RichtungZustand = _richtung([108001])
	assert_int(LageUrteil.lage(fenster, _richtung([]), 43200, LAENGSTER, N, SCHWELLE, T_JETZT, 1)) \
			.is_equal(LageUrteil.Lage.HINKT)


func test_lage_aendert_die_zustaende_nicht() -> void:
	var hin: RichtungZustand = _richtung([27001, T6])
	var zurueck: RichtungZustand = _richtung([T6])
	_lage(hin, zurueck, T6)
	assert_array(hin.abstaende).is_equal([27001, T6])
	assert_array(zurueck.abstaende).is_equal([T6])
	assert_int(hin.letzte_abfahrt).is_equal(T_JETZT - 100)


func test_grosses_produkt_laeuft_ohne_ueberlauf() -> void:
	var gross: int = 86400 * 30
	var fenster: RichtungZustand = _richtung([gross, gross, gross, gross, gross, gross])
	assert_int(_lage(fenster, _soll(), 86400)).is_equal(LageUrteil.Lage.UNTERBESETZT)
