## Prüft die Strenge von `Engpass.abschnitt_lesen` (Engpass Story 025, AC-B1 und AC-B2; GDD Regel 17,
## Regel 1: der Zustand hält `kais` nur, wo er von `start_kais` abweicht). Abschnitt als Werteliste:
## [Zahl Besitzer, (Besitzer, am_kai, beim_laden, bei_stau)*, Zahl Paare,
##  (Besitzer, Hafen, kais, belegt, stau_seit, Länge, (quelle, schiff, anfrage_t)*)*].
extends GdUnitTestSuite

const HAFEN: int = 2
const KEINE: int = -1


func _haus() -> Engpass:
	return Engpass.new(KernEinstellungen.new(), null, WeltLeser.aus_abschnitt(WeltMini.daten()))


func _start_kais() -> int:
	return WeltLeser.aus_abschnitt(WeltMini.daten()).feld(WeltLeser.ART_HAFEN, HAFEN, &"start_kais")


# Ein Paar von Besitzer 1 an Hafen 2 mit den gegebenen Feldern und Anfragen als flache Liste.
func _paar(kais: int, belegt: int, stau_seit: int, anfragen: Array = []) -> Array:
	var w: Array = [0, 1, 1, HAFEN, kais, belegt, stau_seit, anfragen.size() / 3]
	w.append_array(anfragen)
	return w


func _liest(w: Array) -> bool:
	return _haus().abschnitt_lesen(AbschnittLeser.new(w), 1)


# Grundlinie: eine kanonische Form mit Abweichung wird angenommen.
func test_kanonischer_abschnitt_wird_angenommen() -> void:
	assert_bool(_liest(_paar(_start_kais() + 1, 1, 100, [1, 10, 100, 2, 20, 200]))).is_true()
	assert_bool(_liest(_paar(KEINE, 1, KEINE))).is_true()


# AC-B1: eine gespeicherte Abweichung gleich `start_kais` schreibt `abschnitt_schreiben` nie.
func test_ac_b1_kais_gleich_start_kais_wird_abgelehnt() -> void:
	assert_bool(_liest(_paar(_start_kais(), 0, KEINE))).is_false()


# AC-B2: Besitzer mit reiner Standardwahl steht nie im Abschnitt.
func test_ac_b2_besitzer_mit_standardwahl_wird_abgelehnt() -> void:
	var w: Array = [1, 1, String(EngpassZustand.AM_KAI_WAHLEN[0]), String(EngpassZustand.BEIM_LADEN_WAHLEN[0]),
			String(EngpassZustand.BEI_STAU_WAHLEN[0]), 0]
	assert_bool(_liest(w)).is_false()


# AC-B2: dieselbe `quelle` mit Schiffen in absteigender Ordnung steht nie so im Abschnitt.
func test_ac_b2_schiff_ordnung_bei_gleicher_quelle_wird_abgelehnt() -> void:
	assert_bool(_liest(_paar(KEINE, 1, 100, [5, 20, 100, 5, 10, 100]))).is_false()


# AC-B2: dasselbe Schiff zweimal in einer Warteschlange.
func test_ac_b2_doppeltes_schiff_in_warteschlange_wird_abgelehnt() -> void:
	assert_bool(_liest(_paar(KEINE, 1, 100, [5, 10, 100, 6, 10, 200]))).is_false()
	assert_bool(_liest(_paar(KEINE, 1, 100, [5, 10, 100, 5, 10, 100]))).is_false()


func test_ac_b2_kais_unter_1_wird_abgelehnt() -> void:
	assert_bool(_liest(_paar(0, 0, KEINE))).is_false()
	assert_bool(_liest(_paar(-2, 0, KEINE))).is_false()


func test_ac_b2_belegt_unter_0_wird_abgelehnt() -> void:
	assert_bool(_liest(_paar(KEINE, -1, KEINE))).is_false()


func test_ac_b2_stau_seit_unter_keine_wird_abgelehnt() -> void:
	assert_bool(_liest(_paar(KEINE, 0, -2))).is_false()


func test_ac_b2_besitzer_0_und_256_im_paar_werden_abgelehnt() -> void:
	for besitzer: int in [0, 256]:
		var w: Array = _paar(KEINE, 0, KEINE)
		w[2] = besitzer
		assert_bool(_liest(w)).is_false()


func test_ac_b2_besitzer_0_und_256_im_grundsatz_werden_abgelehnt() -> void:
	for besitzer: int in [0, 256]:
		var w: Array = [1, besitzer, "aelteste", "aelteste", "kurz_laden", 0]
		assert_bool(_liest(w)).is_false()


func test_ac_b2_hafen_ab_2_hoch_32_wird_abgelehnt() -> void:
	var w: Array = _paar(KEINE, 0, KEINE)
	w[3] = 1 << 32
	assert_bool(_liest(w)).is_false()


# Ein abgelehnter Abschnitt lässt den Zustand unberührt.
func test_abgelehnter_abschnitt_aendert_den_zustand_nicht() -> void:
	var haus: Engpass = _haus()
	var vorher: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(vorher)
	assert_bool(haus.abschnitt_lesen(AbschnittLeser.new(_paar(_start_kais(), 0, KEINE)), 1)).is_false()
	var nachher: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(nachher)
	assert_array(nachher.werte()).is_equal(vorher.werte())
