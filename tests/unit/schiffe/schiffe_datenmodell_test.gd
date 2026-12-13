## Prüft Datenmodell Schiff, Posten, Zustand und Reise (Schiffe und Reisen Story 005,
## TR-schiffe-001, TR-schiffe-002; GDD Regeln 1, 17, 18, AC-7 Feldteil, AC-34 Teil).
extends GdUnitTestSuite

const QUELLE: int = 8388609


func _schiff() -> Schiff:
	return Schiff.new(QUELLE, 1, &"kuestenfrachter", 7, Linie.Richtung.HIN)


func _posten(kennung: int, menge: int, hafen: int) -> Posten:
	return Posten.neu(kennung, menge, hafen)


func test_neues_schiff_hat_startfelder() -> void:
	var s: Schiff = _schiff()
	assert_int(s.quelle).is_equal(QUELLE)
	assert_int(s.besitzer).is_equal(1)
	assert_str(String(s.klasse)).is_equal("kuestenfrachter")
	assert_int(s.linie).is_equal(0)
	assert_int(s.hafen).is_equal(7)
	assert_int(s.richtung).is_equal(Linie.Richtung.HIN)
	assert_int(s.abschnitt).is_equal(0)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.UNZUGETEILT)
	assert_int(s.t_start).is_equal(Linie.KEINE)
	assert_int(s.t_ankunft).is_equal(Linie.KEINE)
	assert_int(s.t_abfahrt).is_equal(Linie.KEINE)
	assert_int(s.planungsnummer).is_equal(0)
	assert_bool(s.ausscheidend).is_false()
	assert_int(s.posten.size()).is_equal(0)
	assert_int(s.reisezaehler).is_equal(0)


func test_schiff_hat_kein_tag_feld() -> void:
	var namen: Array[String] = []
	for eintrag: Dictionary in _schiff().get_property_list():
		if int(eintrag["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE != 0:
			namen.append(String(eintrag["name"]))
	for name: String in namen:
		assert_bool(name.contains("tag")).is_false()
	assert_bool(namen.has("tags")).is_false()
	assert_bool(_schiff().has_method("tags")).is_false()


func test_stammfelder_sind_unveraenderlich() -> void:
	var s: Schiff = _schiff()
	s.set("quelle", 5)
	s.set("besitzer", 9)
	assert_int(s.quelle).is_equal(QUELLE)
	assert_int(s.besitzer).is_equal(1)


func test_genau_sechs_zustaende_und_nur_am_kai_hat_kai() -> void:
	assert_int(SchiffZustand.Wert.size()).is_equal(6)
	assert_array(SchiffZustand.Wert.keys()).is_equal([
		"UNZUGETEILT", "UEBERFUEHRUNG", "FAEHRT", "WARTET_AUF_KAI", "AM_KAI", "WARTET_AUF_ABFAHRT",
	])
	var mit_kai: Array[int] = []
	for wert: int in SchiffZustand.Wert.values():
		if SchiffZustand.hat_kai(wert):
			mit_kai.append(wert)
	assert_array(mit_kai).is_equal([SchiffZustand.Wert.AM_KAI])


func test_posten_traegt_kennung_menge_ausstieg() -> void:
	var p: Posten = _posten(42, 30, 3)
	assert_int(p.kennung).is_equal(42)
	assert_int(p.menge_teu).is_equal(30)
	assert_int(p.ausstieg_hafen).is_equal(3)


func test_ladung_ist_summe_der_posten() -> void:
	var s: Schiff = _schiff()
	assert_int(s.ladung_teu()).is_equal(0)
	s.posten.append(_posten(1, 30, 3))
	s.posten.append(_posten(2, 45, 4))
	assert_int(s.ladung_teu()).is_equal(75)
	assert_int(s.frei(100)).is_equal(25)


func test_ac34_gesunkene_kapazitaet_frei_null_posten_bleiben() -> void:
	var s: Schiff = _schiff()
	s.posten.append(_posten(1, 60, 3))
	s.posten.append(_posten(2, 50, 4))
	assert_int(s.ladung_teu()).is_equal(110)
	assert_int(s.frei(100)).is_equal(0)
	assert_int(s.posten.size()).is_equal(2)
	s.posten.remove_at(0)
	assert_int(s.ladung_teu()).is_equal(50)
	assert_int(s.frei(100)).is_equal(50)


func test_reisekennung_aus_quelle_und_zaehler() -> void:
	var s: Schiff = _schiff()
	var erste: ReiseKennung = s.reise_vergeben()
	var zweite: ReiseKennung = s.reise_vergeben()
	assert_int(erste.quelle).is_equal(QUELLE)
	assert_int(erste.zaehler).is_equal(0)
	assert_int(zweite.zaehler).is_equal(1)
	assert_int(s.reisezaehler).is_equal(2)
	assert_bool(erste.gleich(zweite)).is_false()
	assert_bool(erste.gleich(ReiseKennung.neu(QUELLE, 0))).is_true()


func test_reisekennung_zaehler_ist_32_bit() -> void:
	assert_bool(ReiseKennung.neu(QUELLE, Kennungen.ZAEHLER_MAX).gueltig()).is_true()
	assert_bool(ReiseKennung.neu(QUELLE, Kennungen.ZAEHLER_MAX + 1).gueltig()).is_false()
	assert_bool(ReiseKennung.neu(QUELLE, -1).gueltig()).is_false()
	assert_bool(ReiseKennung.neu(-1, 0).gueltig()).is_false()
