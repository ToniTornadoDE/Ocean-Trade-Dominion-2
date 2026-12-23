## Prüft Zustandswerte und `am_kai()` der Lesesicht von Schiffe und Reisen (Schiffe Story 036, ADR-0005 §8).
extends GdUnitTestSuite

const SPIELER: int = 1
const T: int = 1794200000


func _sicht(zustaende: Array[SchiffZustand.Wert]) -> SchiffeLesesicht:
	var abschnitt: SchiffeAbschnitt = SchiffeAbschnitt.new()
	var quelle: int = 1000
	for z: SchiffZustand.Wert in zustaende:
		var s: Schiff = Schiff.new(quelle, SPIELER, &"1", 1)
		quelle += 1
		s.zustand = z
		abschnitt.schiff_setzen(s)
	return SchiffeLesesicht.aufbauen(abschnitt, SchiffeFixture.welt_leser(), SchiffeFixture.regeldaten(), null, T, 7)


# AC-1: die Konstanten tragen genau die Werte des Enums.
func test_ac1_zustandskonstanten_gleich_enum() -> void:
	assert_int(SchiffeLesesicht.ZUSTAND_UNZUGETEILT).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(SchiffeLesesicht.ZUSTAND_UEBERFUEHRUNG).is_equal(SchiffZustand.Wert.UEBERFUEHRUNG)
	assert_int(SchiffeLesesicht.ZUSTAND_FAEHRT).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(SchiffeLesesicht.ZUSTAND_WARTET_AUF_KAI).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	assert_int(SchiffeLesesicht.ZUSTAND_AM_KAI).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(SchiffeLesesicht.ZUSTAND_WARTET_AUF_ABFAHRT).is_equal(SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	assert_int(SchiffeLesesicht.ZUSTAND_AM_KAI).is_equal(4)


# AC-1: `am_kai` ist nur für das Schiff Am Kai wahr; unbekannt ist falsch.
func test_ac1_am_kai_je_zustand() -> void:
	var zustaende: Array[SchiffZustand.Wert] = [
		SchiffZustand.Wert.UNZUGETEILT, SchiffZustand.Wert.UEBERFUEHRUNG, SchiffZustand.Wert.FAEHRT,
		SchiffZustand.Wert.WARTET_AUF_KAI, SchiffZustand.Wert.AM_KAI, SchiffZustand.Wert.WARTET_AUF_ABFAHRT]
	var sicht: SchiffeLesesicht = _sicht(zustaende)
	for i: int in zustaende.size():
		assert_bool(sicht.am_kai(1000 + i)).is_equal(zustaende[i] == SchiffZustand.Wert.AM_KAI)
	assert_bool(sicht.am_kai(999)).is_false()


# AC-1: der Zustand in der Schiffsicht stimmt mit den Konstanten überein.
func test_ac1_sicht_zustand_gleich_konstante() -> void:
	var zustaende: Array[SchiffZustand.Wert] = [SchiffZustand.Wert.AM_KAI]
	var s: SchiffeLesesicht.SchiffSicht = _sicht(zustaende).schiff(1000)
	assert_int(int(s.zustand)).is_equal(SchiffeLesesicht.ZUSTAND_AM_KAI)


# GDD Formulas `halt_s` und Bezugsklasse: Küstenfrachter 1920 s, Hochseefrachter 3000 s; ohne Schiffe, bei Gleichstand
# und bei ausscheidenden Schiffen gilt die langsamere Klasse.
func test_halt_plan_s_folgt_der_bezugsklasse(klassen: Array, ausscheidend: int, erwartet: int,
		_test_parameters := [[[], 0, 1920], [["2"], 0, 3000], [["1", "2"], 0, 1920], [["2", "2", "1"], 0, 3000],
		[["2", "2"], 2, 1920]]) -> void:
	# Arrange
	var linie: int = 77
	var abschnitt: SchiffeAbschnitt = SchiffeAbschnitt.new()
	for i: int in klassen.size():
		var s: Schiff = Schiff.new(1000 + i, SPIELER, StringName(klassen[i]), 1)
		s.linie = linie
		s.ausscheidend = i < ausscheidend
		abschnitt.schiff_setzen(s)
	var sicht: SchiffeLesesicht = SchiffeLesesicht.aufbauen(abschnitt, SchiffeFixture.welt_leser(),
			SchiffeFixture.regeldaten(), null, T, 7)

	# Act
	var halt: int = sicht.halt_plan_s(linie)

	# Assert
	assert_int(halt).is_equal(erwartet)
