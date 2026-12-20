## Formeln der KI-Reederei (Story ki/007, AC-14 `ki_klasse`, AC-21 `ki_reserve`, GDD „Fehlbestand und Soll“).
## Unit-Test ohne Kern und ohne Dateizugriff: nur reine Funktionen.
extends GdUnitTestSuite


# AC-21: Reserve nach Flotte vor dem Kauf.
func test_ac21_reserve_flotten() -> void:
	var kosten: Dictionary = {1: 800_000, 2: 2_600_000}
	assert_int(KiFormeln.ki_reserve(2, {1: 1}, kosten)).is_equal(1_600_000)
	assert_int(KiFormeln.ki_reserve(2, {1: 2, 2: 1}, kosten)).is_equal(8_400_000)
	assert_int(KiFormeln.ki_reserve(0, {1: 2, 2: 1}, kosten)).is_equal(0)
	# 150 H bei 10 Tagen: 3 900 000 000, ohne Überlauf.
	assert_int(KiFormeln.ki_reserve(10, {2: 150}, kosten)).is_equal(3_900_000_000)


# AC-14: Schwelle bei `ki_hochsee_sm` 400 und den beiden Randwerten 1001 („nie“) und 100.
func test_ac14_klasse_schwelle() -> void:
	assert_int(KiFormeln.ki_klasse(399, 400)).is_equal(KiFormeln.KLASSE_KUESTENFRACHTER)
	assert_int(KiFormeln.ki_klasse(400, 400)).is_equal(KiFormeln.KLASSE_HOCHSEEFRACHTER)
	assert_int(KiFormeln.ki_klasse(1000, 1001)).is_equal(KiFormeln.KLASSE_KUESTENFRACHTER)
	assert_int(KiFormeln.ki_klasse(100, 100)).is_equal(KiFormeln.KLASSE_HOCHSEEFRACHTER)


# Formel „Fehlbestand und Soll“: Beispiele aus AC-16.
func test_fehlbestand_nie_negativ() -> void:
	assert_int(KiFormeln.fehlbestand(2, 1)).is_equal(1)
	assert_int(KiFormeln.fehlbestand(5, 1)).is_equal(4)
	assert_int(KiFormeln.fehlbestand(1, 3)).is_equal(0)
	assert_int(KiFormeln.fehlbestand(3, 3)).is_equal(0)


func test_soll_zugeteilt_plus_min_frei_fehlbestand() -> void:
	assert_int(KiFormeln.ki_soll(1, 3, 1)).is_equal(2)
	assert_int(KiFormeln.ki_soll(1, 2, 4)).is_equal(3)
	assert_int(KiFormeln.ki_soll(3, 2, 0)).is_equal(3)
	assert_int(KiFormeln.ki_soll(0, 0, 4)).is_equal(0)
