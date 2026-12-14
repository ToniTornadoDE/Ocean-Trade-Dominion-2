## Prüft die Rechentabelle von `ab_div` und `rund_div` (Fracht Story 024: AC-72; TR-fracht-004).
## `T` ist der Beginn von Spieltag 20 765 (20 765 · 86 400 s); die Zeilen der GDD-Tabelle stehen
## als Fälle `[Formel, erwartet]`.
extends GdUnitTestSuite

const T: int = 1794096000
const TAG_S: int = 86400

var _fehler: Fehlerzaehler


func before_test() -> void:
	_fehler = Fehlerzaehler.new()


func test_ab_div_tabelle() -> void:
	# AC-72: Spieltag aus Sekunden, Grenzen des Tages
	assert_int(Festkomma.ab_div(T + 43199, TAG_S, _fehler)).is_equal(20765)
	assert_int(Festkomma.ab_div(T + 86399, TAG_S, _fehler)).is_equal(20765)
	assert_int(Festkomma.ab_div(T + TAG_S, TAG_S, _fehler)).is_equal(20766)
	assert_int(Festkomma.ab_div(119, 120, _fehler)).is_equal(0)
	assert_int(_fehler.wert).is_equal(0)


func test_ab_div_stufenzahl() -> void:
	# AC-72: Zahl der Stufen `ab_div(60 − 10, 10) + 1`
	assert_int(Festkomma.ab_div(60 - 10, 10, _fehler) + 1).is_equal(6)


func test_rund_div_halbe_von_null_weg() -> void:
	# AC-72: ganzzahliger Mittelwert und aufgerundete Hälfte
	assert_int(Festkomma.rund_div(10 + 60, 2, _fehler)).is_equal(35)
	assert_int(Festkomma.rund_div(10 + 25, 2, _fehler)).is_equal(18)
	assert_int(_fehler.wert).is_equal(0)


func test_ab_div_rundet_negative_nach_unten_und_rund_div_von_null_weg() -> void:
	# Abgrenzung: ab_div(−7, 2) = −4 wie rund_div(−7, 2) = −4, aber ab_div(−5, 2) = −3, rund_div(−5, 2) = −3
	# und ab_div(5, 2) = 2 gegen rund_div(5, 2) = 3.
	assert_int(Festkomma.ab_div(5, 2, _fehler)).is_equal(2)
	assert_int(Festkomma.rund_div(5, 2, _fehler)).is_equal(3)
	assert_int(Festkomma.ab_div(-7, 2, _fehler)).is_equal(-4)
	assert_int(Festkomma.rund_div(-7, 2, _fehler)).is_equal(-4)


func test_division_durch_null_liefert_0_und_zaehlt() -> void:
	assert_int(Festkomma.ab_div(5, 0, _fehler)).is_equal(0)
	assert_int(Festkomma.rund_div(5, 0, _fehler)).is_equal(0)
	assert_int(_fehler.wert).is_equal(2)
