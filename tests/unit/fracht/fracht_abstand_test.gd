## Prüft AbstandRechnung (Fracht Story 008, GDD Regel 3 und Formel `abstand_s`, AC-8, AC-9;
## TR-fracht-003, TR-fracht-004). Regeldaten R0 stehen als Fabrikfunktion inline.
extends GdUnitTestSuite

const AUFKOMMEN: Array[int] = [480, 620, 460, 280, 320, 200, 140, 240, 640, 700, 260, 160]
const BASEN: Array[int] = [100, 120, 110, 70, 70, 50, 40, 60, 130, 140, 70, 40]
const ZWEI_HOCH_32_MINUS_1: int = 4294967295


func _regeln(streu_pm: int = 500) -> FrachtRegeln:
	var skalare: Dictionary[StringName, int] = {&"region_faktor": 4, &"deckel_teu": 600,
		&"menge_min": 10, &"menge_max": 60, &"schritt": 10, &"streu_pm": streu_pm,
		&"T_min_s": 1800, &"T_max_s": 172800, &"wachstum_pm": 50, &"anz_min": 25,
		&"teu_je_punkt": 120}
	var haefen: Array[int] = []
	var paare: Array[FrachtRegeln.Paar] = []
	var start: Dictionary[int, FrachtRegeln.Start] = {}
	for i: int in 12:
		haefen.append(i + 1)
		start[i + 1] = FrachtRegeln.Start.neu(AUFKOMMEN[i], BASEN[i], 2 * AUFKOMMEN[i])
	for i: int in 6:
		paare.append(FrachtRegeln.Paar.neu(2 * i + 1, 2 * i + 2, 15, 24))
	var p: FrachtRegeln.Pruefung = FrachtRegeln.pruefen(skalare, paare, start, haefen)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


# AC-8: Tabelle von auf_eff nach T.
func test_ac8_t_tabelle() -> void:
	var r: FrachtRegeln = _regeln()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var tabelle: Dictionary[int, int] = {480: 6300, 720: 4200, 140: 21600, 1260: 2400,
		1400: 2160, 1680: 1800, 2000: 1800, 18: 168000, 17: 172800, 10: 172800}
	for auf_eff: int in tabelle:
		assert_int(AbstandRechnung.t_mittel(auf_eff, r, fehler)).is_equal(tabelle[auf_eff])
	assert_int(fehler.wert).is_equal(0)


# AC-9: Spanne und Streuung.
func test_ac9_spanne() -> void:
	var r: FrachtRegeln = _regeln()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(AbstandRechnung.t_mittel(480, r, fehler)).is_equal(6300)
	assert_int(AbstandRechnung.t_lo(6300, r, fehler)).is_equal(3150)
	assert_int(AbstandRechnung.t_hi(6300, r, fehler)).is_equal(9450)


func test_ac9_abstand_s() -> void:
	var r: FrachtRegeln = _regeln()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(AbstandRechnung.abstand_s(480, 3000000000, r, fehler)).is_equal(7551)
	assert_int(AbstandRechnung.abstand_s(480, 0, r, fehler)).is_equal(3150)
	assert_int(AbstandRechnung.abstand_s(480, ZWEI_HOCH_32_MINUS_1, r, fehler)).is_equal(9450)
	assert_int(fehler.wert).is_equal(0)


# Grenzfall: auf_eff 0 teilt nicht durch 0 und stürzt nicht ab; der Fehlerzähler steigt,
# das Ergebnis liegt in der Klemme (Story 013 ruft die Funktion für auf_eff 0 nicht).
func test_auf_eff_null_ohne_absturz() -> void:
	var r: FrachtRegeln = _regeln()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var t: int = AbstandRechnung.t_mittel(0, r, fehler)
	assert_int(t).is_equal(1800)
	assert_int(fehler.wert).is_equal(1)


# Streuung 0 ist ein fester Takt: T_lo = T_hi = T, abstand_s = T für jedes w2.
func test_streuung_null_fester_takt() -> void:
	var r: FrachtRegeln = _regeln(0)
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(AbstandRechnung.abstand_s(480, 0, r, fehler)).is_equal(6300)
	assert_int(AbstandRechnung.abstand_s(480, ZWEI_HOCH_32_MINUS_1, r, fehler)).is_equal(6300)
	assert_int(fehler.wert).is_equal(0)


# m_mittel = rund_div(menge_min + menge_max, 2) = 35.
func test_m_mittel() -> void:
	assert_int(AbstandRechnung.m_mittel(_regeln(), Fehlerzaehler.new())).is_equal(35)
