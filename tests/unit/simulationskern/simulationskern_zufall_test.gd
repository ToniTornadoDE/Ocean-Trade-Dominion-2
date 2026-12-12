## Prüft zufall_wert und zufall_bereich (Story simulationskern-003, GDD Regel 9,
## AC-11 und AC-12). Die Referenzvektoren stammen aus der Fixture-Datei.
extends GdUnitTestSuite

const VEKTOREN_PFAD: String = "res://tests/fixtures/simulationskern/murmur3_vektoren.json"
const C1: int = 0xCC9E2D51
const MAX32: int = 0xFFFFFFFF
const ZWEI_HOCH_31: int = 2147483648


func _lade_vektoren() -> Array:
	var text: String = FileAccess.get_file_as_string(VEKTOREN_PFAD)
	var daten: Dictionary = JSON.parse_string(text)
	return daten["vektoren"]


func test_mul32_mit_sieben_und_c1_ergibt_den_gdd_wert() -> void:
	# Arrange / Act: AC-11, erster Teilschritt
	var ergebnis: int = Zufall.mul32(7, C1)

	# Assert
	assert_int(ergebnis).is_equal(2555591991)


func test_mul32_an_den_grenzen_rechnet_modulo_2_hoch_32() -> void:
	assert_int(Zufall.mul32(MAX32, MAX32)).is_equal(1)
	assert_int(Zufall.mul32(MAX32, 5)).is_equal(0xFFFFFFFB)
	assert_int(Zufall.mul32(MAX32, 0x10000)).is_equal(0xFFFF0000)
	assert_int(Zufall.mul32(0x80000000, 2)).is_equal(0)
	assert_int(Zufall.mul32(0, MAX32)).is_equal(0)
	assert_int(Zufall.mul32(MAX32, C1)).is_equal(0xFFFFFFFF - C1 + 1)


func test_rotl32_dreht_und_bleibt_in_32_bit() -> void:
	assert_int(Zufall.rotl32(0x80000000, 1)).is_equal(1)
	assert_int(Zufall.rotl32(0x80000001, 15)).is_equal(0x0000C000)
	assert_int(Zufall.rotl32(MAX32, 13)).is_equal(MAX32)
	assert_int(Zufall.rotl32(1, 13)).is_equal(0x2000)


func test_zufall_wert_stimmt_mit_allen_referenzvektoren_ueberein() -> void:
	# Arrange: AC-11
	var vektoren: Array = _lade_vektoren()
	assert_int(vektoren.size()).is_greater(10)

	for v: Dictionary in vektoren:
		# Act
		var ergebnis: int = Zufall.zufall_wert(
			int(v["welt_seed"]), int(v["quelle"]), int(v["ereignisart"]), int(v["index"])
		)

		# Assert
		assert_int(ergebnis).is_equal(int(v["erwartet"]))


func test_zufall_wert_ist_zustandslos_und_liegt_in_32_bit() -> void:
	var vektoren: Array = _lade_vektoren()

	for v: Dictionary in vektoren:
		var a: int = Zufall.zufall_wert(int(v["welt_seed"]), int(v["quelle"]), int(v["ereignisart"]), int(v["index"]))
		var b: int = Zufall.zufall_wert(int(v["welt_seed"]), int(v["quelle"]), int(v["ereignisart"]), int(v["index"]))
		assert_int(a).is_equal(b)
		assert_int(a).is_between(0, MAX32)


func test_zufall_wert_aufeinanderfolgende_indizes_geben_verschiedene_werte() -> void:
	var gesehen: Dictionary = {}

	for i: int in 64:
		gesehen[Zufall.zufall_wert(12345, 7, 3, i)] = true

	assert_int(gesehen.size()).is_equal(64)


func test_zufall_wert_index_ueber_2_hoch_32_wird_maskiert() -> void:
	var maskiert: int = Zufall.zufall_wert(12345, 7, 3, 0x100000005)
	var erwartet: int = Zufall.zufall_wert(12345, 7, 3, 5)

	assert_int(maskiert).is_equal(erwartet)


func test_zufall_bereich_gdd_beispiel_und_grenzen_ohne_fehler() -> void:
	# Arrange: AC-12, Fälle mit n von 1 bis 2^31
	var e: Fehlerzaehler = Fehlerzaehler.new()

	# Act / Assert
	assert_int(Zufall.zufall_bereich(2555591991, 100, e)).is_equal(59)
	assert_int(Zufall.zufall_bereich(MAX32, ZWEI_HOCH_31, e)).is_equal(ZWEI_HOCH_31 - 1)
	assert_int(Zufall.zufall_bereich(2555591991, 1, e)).is_equal(0)
	assert_int(Zufall.zufall_bereich(MAX32, 1, e)).is_equal(0)
	assert_int(e.wert).is_equal(0)


func test_zufall_bereich_mit_n_null_gibt_null_und_erhoeht_e_um_eins() -> void:
	# Arrange: AC-12, Fall n = 0
	var e: Fehlerzaehler = Fehlerzaehler.new()

	# Act
	var ergebnis: int = Zufall.zufall_bereich(2555591991, 0, e)

	# Assert
	assert_int(ergebnis).is_equal(0)
	assert_int(e.wert).is_equal(1)


func test_zufall_bereich_ausserhalb_von_1_bis_2_hoch_31_gibt_null_und_zaehlt() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Zufall.zufall_bereich(MAX32, -5, e)).is_equal(0)
	assert_int(Zufall.zufall_bereich(MAX32, ZWEI_HOCH_31 + 1, e)).is_equal(0)
	assert_int(e.wert).is_equal(2)


func test_zufall_bereich_liegt_fuer_alle_vektoren_unter_n() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var ns: Array[int] = [1, 2, 6, 100, 65536, ZWEI_HOCH_31]

	for v: Dictionary in _lade_vektoren():
		for n: int in ns:
			var ergebnis: int = Zufall.zufall_bereich(int(v["erwartet"]), n, e)
			assert_int(ergebnis).is_between(0, n - 1)
	assert_int(e.wert).is_equal(0)
