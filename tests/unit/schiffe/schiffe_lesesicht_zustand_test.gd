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
