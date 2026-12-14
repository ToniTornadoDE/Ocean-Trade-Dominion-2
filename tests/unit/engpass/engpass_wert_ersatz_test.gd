## Prüft `wert_ersatz` (Engpass Story 018; GDD Formel `wert_ersatz`, Regel 7 `wertvoll`, AC-7, TR-engpass-004):
## `erloes_je_teu(herkunft, ziel)` aus Wirtschaft, Herkunft statt aktueller Hafen, wirkungsfrei.
extends GdUnitTestSuite

const ERLOES_GRUND: int = 2000
const ERLOES_JE_SM: int = 50


func _haus(je_sm: int = ERLOES_JE_SM, mit_wirtschaft: bool = true) -> Engpass:
	var regeldaten: EngpassRegeldaten = EngpassRegeldaten.pruefen(7200, 600, 60, 1200, 6, 300, 120).regeldaten
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	if mit_wirtschaft:
		var distanzen: Array[Array] = [[2, 3, 200], [2, 4, 120], [1, 3, 300]]
		haus.wirtschaft_setzen(WaErloesDouble.new(ERLOES_GRUND, je_sm, distanzen))
	return haus


# AC-7: 12 000, 8 000 und 17 000; es zählt die Herkunft, nicht der aktuelle Hafen.
func test_ac7_wert_ersatz_ist_erloes_je_teu_der_herkunft() -> void:
	var api: EngpassApi = _haus().api()
	assert_int(api.wert_ersatz(2, 3)).is_equal(ERLOES_GRUND + ERLOES_JE_SM * 200)
	assert_int(api.wert_ersatz(2, 4)).is_equal(ERLOES_GRUND + ERLOES_JE_SM * 120)
	assert_int(api.wert_ersatz(1, 3)).is_equal(ERLOES_GRUND + ERLOES_JE_SM * 300)
	assert_int(api.wert_ersatz(2, 3)).is_equal(12000)
	assert_int(api.wert_ersatz(2, 4)).is_equal(8000)
	assert_int(api.wert_ersatz(1, 3)).is_equal(17000)


# erloes_je_sm 0: beide Ladungen gleich, warten_seit und Kennung entscheiden.
func test_erloes_je_sm_null_gibt_gleichen_wert_ersatz() -> void:
	var api: EngpassApi = _haus(0).api()
	assert_int(api.wert_ersatz(2, 3)).is_equal(ERLOES_GRUND)
	assert_int(api.wert_ersatz(2, 4)).is_equal(api.wert_ersatz(2, 3))


# Ohne angeschlossene Wirtschaft: 0 (Ordnung fällt auf warten_seit und Kennung zurück).
func test_ohne_wirtschaft_ist_wert_ersatz_null() -> void:
	assert_int(_haus(ERLOES_JE_SM, false).api().wert_ersatz(2, 3)).is_equal(0)


# Wirkungsfrei: der Abschnitt bleibt unverändert.
func test_wert_ersatz_aendert_den_zustand_nicht() -> void:
	var haus: Engpass = _haus()
	var vorher: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(vorher)
	haus.api().wert_ersatz(2, 3)
	var nachher: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(nachher)
	assert_array(nachher.werte()).is_equal(vorher.werte())
