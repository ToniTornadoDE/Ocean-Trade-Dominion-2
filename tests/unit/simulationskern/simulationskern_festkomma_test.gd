## Prüft Festkomma und Fehlerzähler (Story 002, GDD Regel 7, AC-07 bis AC-09):
## rund_div, fest_mul, fest_div, Sättigung und Fehlerzähler.
extends GdUnitTestSuite

const GRENZE: int = 9223372036854775807


func test_rund_div_rundet_halbe_von_null_weg_und_laesst_e_unveraendert() -> void:
	# Arrange: AC-07
	var e: Fehlerzaehler = Fehlerzaehler.new()
	var faelle: Array[Array] = [
		[4135575, 1000, 4136],
		[-4135575, 1000, -4136],
		[-500, 1000, -1],
		[-7, 2, -4],
		[7, -2, -4],
	]

	for fall: Array in faelle:
		# Act
		var ergebnis: int = Festkomma.rund_div(fall[0], fall[1], e)

		# Assert
		assert_int(ergebnis).is_equal(fall[2])
	assert_int(e.wert).is_equal(0)


func test_rund_div_unter_der_haelfte_rundet_ab_ohne_fehler() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Festkomma.rund_div(499, 1000, e)).is_equal(0)
	assert_int(Festkomma.rund_div(-499, 1000, e)).is_equal(0)
	assert_int(Festkomma.rund_div(10, 5, e)).is_equal(2)
	assert_int(e.wert).is_equal(0)


func test_rund_div_mit_grossem_divisor_laeuft_nicht_ueber() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Festkomma.rund_div(GRENZE, GRENZE, e)).is_equal(1)
	assert_int(Festkomma.rund_div(GRENZE - 1, GRENZE, e)).is_equal(1)
	assert_int(Festkomma.rund_div(-(GRENZE / 2), GRENZE, e)).is_equal(0)
	assert_int(e.wert).is_equal(0)


func test_rund_div_durch_null_ergibt_null_und_zaehlt_eins() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	var ergebnis: int = Festkomma.rund_div(5, 0, e)

	assert_int(ergebnis).is_equal(0)
	assert_int(e.wert).is_equal(1)


func test_fest_mul_ueberlauf_saettigt_mit_vorzeichen_und_zaehlt_je_fall() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Festkomma.fest_mul(GRENZE, 2, 1000, e)).is_equal(GRENZE)
	assert_int(e.wert).is_equal(1)
	assert_int(Festkomma.fest_mul(-GRENZE, 2, 1000, e)).is_equal(-GRENZE)
	assert_int(e.wert).is_equal(2)
	assert_int(Festkomma.fest_mul(GRENZE, -2, 1000, e)).is_equal(-GRENZE)
	assert_int(e.wert).is_equal(3)
	assert_int(Festkomma.fest_mul(-3037000500, -3037000500, 1000, e)).is_equal(GRENZE)
	assert_int(e.wert).is_equal(4)


func test_fest_mul_genau_an_der_grenze_ist_kein_ueberlauf() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	var ergebnis: int = Festkomma.fest_mul(GRENZE, 1, GRENZE, e)

	assert_int(ergebnis).is_equal(1)
	assert_int(e.wert).is_equal(0)


func test_fest_mul_normalfall_rundet_nach_skala() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Festkomma.fest_mul(12345, 335, 1000, e)).is_equal(4136)
	assert_int(Festkomma.fest_mul(-12345, 335, 1000, e)).is_equal(-4136)
	assert_int(e.wert).is_equal(0)


func test_fest_mul_mit_null_ergibt_null_ohne_fehler() -> void:
	# AC-09
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Festkomma.fest_mul(12345, 0, 1000, e)).is_equal(0)
	assert_int(Festkomma.fest_mul(0, 335, 1000, e)).is_equal(0)
	assert_int(Festkomma.fest_mul(0, 0, 1000, e)).is_equal(0)
	assert_int(e.wert).is_equal(0)


func test_fest_mul_mit_skala_null_ergibt_null_und_zaehlt_eins() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Festkomma.fest_mul(3, 4, 0, e)).is_equal(0)
	assert_int(e.wert).is_equal(1)


func test_fest_div_normalfall_rundet_halbe_von_null_weg() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Festkomma.fest_div(4136, 335, 1000, e)).is_equal(12346)
	assert_int(Festkomma.fest_div(-1, 2000, 1000, e)).is_equal(-1)
	assert_int(Festkomma.fest_div(1, -2000, 1000, e)).is_equal(-1)
	assert_int(Festkomma.fest_div(0, 7, 1000, e)).is_equal(0)
	assert_int(e.wert).is_equal(0)


func test_fest_div_durch_null_ergibt_null_und_zaehlt_eins() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Festkomma.fest_div(5, 0, 1000, e)).is_equal(0)
	assert_int(Festkomma.fest_div(0, 0, 1000, e)).is_equal(0)
	assert_int(e.wert).is_equal(2)


func test_fest_div_ueberlauf_saettigt_mit_vorzeichen_und_zaehlt() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(Festkomma.fest_div(GRENZE, 3, 1000, e)).is_equal(GRENZE)
	assert_int(e.wert).is_equal(1)
	assert_int(Festkomma.fest_div(GRENZE, -3, 1000, e)).is_equal(-GRENZE)
	assert_int(e.wert).is_equal(2)
	assert_int(Festkomma.fest_div(-GRENZE, 3, 1000, e)).is_equal(-GRENZE)
	assert_int(e.wert).is_equal(3)


func test_fehlerzaehler_startet_bei_null_und_zaehlt_hoch() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()

	assert_int(e.wert).is_equal(0)
	e.erhoehen()
	e.erhoehen()
	assert_int(e.wert).is_equal(2)


func test_fehlerzaehler_saettigt_bei_grenze() -> void:
	var e: Fehlerzaehler = Fehlerzaehler.new()
	e.wert = GRENZE - 1

	e.erhoehen()
	e.erhoehen()
	e.erhoehen()

	assert_int(e.wert).is_equal(GRENZE)


func test_zwei_zaehler_zaehlen_unabhaengig() -> void:
	var haupt: Fehlerzaehler = Fehlerzaehler.new()
	var fork: Fehlerzaehler = Fehlerzaehler.new()

	Festkomma.rund_div(1, 0, fork)

	assert_int(haupt.wert).is_equal(0)
	assert_int(fork.wert).is_equal(1)


func test_quelltext_nennt_keine_verbotenen_engine_bezuege() -> void:
	var regex: RegEx = RegEx.create_from_string("\\b(OS|Engine|Time|JavaScriptBridge|Node)\\b")
	var pfade: Array[String] = ["res://src/kern/festkomma.gd", "res://src/kern/fehlerzaehler.gd"]

	for pfad: String in pfade:
		var text: String = FileAccess.get_file_as_string(pfad)
		assert_str(text).is_not_empty()
		assert_object(regex.search(text)).is_null()


func test_quelltext_hat_keine_fliesskomma_typen_oder_literale() -> void:
	var regex: RegEx = RegEx.create_from_string("\\bfloat\\b|\\b\\d+\\.\\d+\\b|\\b(sqrt|sin|cos|pow|log|exp)\\(")
	var pfade: Array[String] = ["res://src/kern/festkomma.gd", "res://src/kern/fehlerzaehler.gd"]

	for pfad: String in pfade:
		var text: String = FileAccess.get_file_as_string(pfad)
		assert_object(regex.search(text)).is_null()
