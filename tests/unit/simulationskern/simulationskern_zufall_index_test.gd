## Prüft ZufallZustand: strenger Ziehungsindex je (Quelle, Ereignisart), Wiederholung und
## Unabhängigkeit (Story simulationskern-004, GDD Regel 9, AC-13 bis AC-15).
extends GdUnitTestSuite

const WELT_SEED: int = 123456789
const QUELLE_A: int = 7
const QUELLE_B: int = 9
const ART_X: int = 3
const ART_Y: int = 4
const MAX32: int = 0xFFFFFFFF


func test_unabhaengigkeit_zusaetzliche_ziehungen_anderer_quelle_aendern_den_wert_nicht() -> void:
	# Arrange: AC-13, zwei Läufe, einer mit Ziehungen einer anderen Quelle
	var lauf_eins: ZufallZustand = ZufallZustand.new()
	var lauf_zwei: ZufallZustand = ZufallZustand.new()
	var fehler_eins: Fehlerzaehler = Fehlerzaehler.new()
	var fehler_zwei: Fehlerzaehler = Fehlerzaehler.new()
	for i: int in range(5):
		lauf_zwei.ziehen(WELT_SEED, QUELLE_B, ART_X, i, fehler_zwei)
	lauf_zwei.ziehen(WELT_SEED, QUELLE_B, ART_Y, 0, fehler_zwei)

	# Act
	var wert_eins: int = lauf_eins.ziehen(WELT_SEED, QUELLE_A, ART_X, 4, fehler_eins)
	var wert_zwei: int = lauf_zwei.ziehen(WELT_SEED, QUELLE_A, ART_X, 4, fehler_zwei)

	# Assert
	assert_int(wert_eins).is_equal(wert_zwei)
	assert_int(wert_eins).is_equal(Zufall.zufall_wert(WELT_SEED, QUELLE_A, ART_X, 4))
	assert_int(fehler_eins.wert).is_equal(0)
	assert_int(fehler_zwei.wert).is_equal(0)


func test_wiederholung_desselben_index_liefert_denselben_wert_und_zaehlt_einen_fehler() -> void:
	# Arrange: AC-14
	var zustand: ZufallZustand = ZufallZustand.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var erster: int = zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, 12, fehler)

	# Act
	var zweiter: int = zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, 12, fehler)

	# Assert
	assert_int(zweiter).is_equal(erster)
	assert_int(fehler.wert).is_equal(1)
	assert_int(zustand.letzter_index(QUELLE_A, ART_X)).is_equal(12)


func test_indexfolge_0_5_3_6_zaehlt_nur_bei_3_einen_fehler() -> void:
	# Arrange: AC-15
	var zustand: ZufallZustand = ZufallZustand.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var folge: Array[int] = [0, 5, 3, 6]
	var erwartet_e: Array[int] = [0, 0, 1, 1]
	var erwartet_letzter: Array[int] = [0, 5, 5, 6]

	for k: int in range(folge.size()):
		# Act
		var wert: int = zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, folge[k], fehler)

		# Assert: der Wert gehört immer zum angefragten Index, auch beim Verstoß
		assert_int(wert).is_equal(Zufall.zufall_wert(WELT_SEED, QUELLE_A, ART_X, folge[k]))
		assert_int(fehler.wert).is_equal(erwartet_e[k])
		assert_int(zustand.letzter_index(QUELLE_A, ART_X)).is_equal(erwartet_letzter[k])


func test_ohne_ziehung_ist_der_letzte_index_minus_eins() -> void:
	var zustand: ZufallZustand = ZufallZustand.new()

	assert_int(zustand.letzter_index(QUELLE_A, ART_X)).is_equal(-1)


func test_index_null_ist_als_erster_index_gueltig() -> void:
	var zustand: ZufallZustand = ZufallZustand.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()

	zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, 0, fehler)

	assert_int(fehler.wert).is_equal(0)
	assert_int(zustand.letzter_index(QUELLE_A, ART_X)).is_equal(0)


func test_letzter_index_zaehlt_je_quelle_und_ereignisart_getrennt() -> void:
	# Arrange
	var zustand: ZufallZustand = ZufallZustand.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, 10, fehler)

	# Act: Index 0 bei anderer Art und anderer Quelle ist kein Verstoß
	zustand.ziehen(WELT_SEED, QUELLE_A, ART_Y, 0, fehler)
	zustand.ziehen(WELT_SEED, QUELLE_B, ART_X, 0, fehler)

	# Assert
	assert_int(fehler.wert).is_equal(0)
	assert_int(zustand.letzter_index(QUELLE_A, ART_X)).is_equal(10)
	assert_int(zustand.letzter_index(QUELLE_A, ART_Y)).is_equal(0)
	assert_int(zustand.letzter_index(QUELLE_B, ART_X)).is_equal(0)


func test_nach_einem_verstoss_gilt_der_alte_letzte_index_weiter() -> void:
	# Arrange
	var zustand: ZufallZustand = ZufallZustand.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, 5, fehler)
	zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, 2, fehler)

	# Act: 5 ist noch immer der letzte Index, also ist 5 erneut ein Verstoß, 6 nicht
	zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, 5, fehler)
	zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, 6, fehler)

	# Assert
	assert_int(fehler.wert).is_equal(2)
	assert_int(zustand.letzter_index(QUELLE_A, ART_X)).is_equal(6)


func test_index_ueber_32_bit_wird_maskiert_und_zaehlt_getrennt_vom_indexverstoss() -> void:
	# Arrange
	var zustand: ZufallZustand = ZufallZustand.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, 5, fehler)

	# Act: maskiert 7, also steigend: nur der Bereichsfehler
	var wert_a: int = zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, MAX32 + 1 + 7, fehler)
	var e_nach_bereich: int = fehler.wert
	# maskiert 3, also zusätzlich ein Indexverstoß: zwei Fehler
	var wert_b: int = zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, MAX32 + 1 + 3, fehler)

	# Assert
	assert_int(wert_a).is_equal(Zufall.zufall_wert(WELT_SEED, QUELLE_A, ART_X, 7))
	assert_int(wert_b).is_equal(Zufall.zufall_wert(WELT_SEED, QUELLE_A, ART_X, 3))
	assert_int(e_nach_bereich).is_equal(1)
	assert_int(fehler.wert).is_equal(3)
	assert_int(zustand.letzter_index(QUELLE_A, ART_X)).is_equal(5)


func test_negativer_index_zaehlt_als_bereichsfehler_und_laesst_den_letzten_index() -> void:
	var zustand: ZufallZustand = ZufallZustand.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()

	var wert: int = zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, -1, fehler)

	assert_int(wert).is_equal(Zufall.zufall_wert(WELT_SEED, QUELLE_A, ART_X, MAX32))
	assert_int(fehler.wert).is_equal(1)
	assert_int(zustand.letzter_index(QUELLE_A, ART_X)).is_equal(-1)


func test_hoechster_gueltiger_index_ist_fehlerfrei() -> void:
	var zustand: ZufallZustand = ZufallZustand.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()

	zustand.ziehen(WELT_SEED, QUELLE_A, ART_X, MAX32, fehler)

	assert_int(fehler.wert).is_equal(0)
	assert_int(zustand.letzter_index(QUELLE_A, ART_X)).is_equal(MAX32)


func test_abschnitt_ist_unabhaengig_von_der_ziehungsreihenfolge_der_schluessel() -> void:
	# Arrange: dieselben letzten Indizes, Schlüssel in verschiedener Reihenfolge angelegt
	var eins: ZufallZustand = ZufallZustand.new()
	var zwei: ZufallZustand = ZufallZustand.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	eins.ziehen(WELT_SEED, QUELLE_A, ART_X, 1, fehler)
	eins.ziehen(WELT_SEED, QUELLE_B, ART_Y, 2, fehler)
	eins.ziehen(WELT_SEED, QUELLE_A, ART_Y, 3, fehler)
	zwei.ziehen(WELT_SEED, QUELLE_A, ART_Y, 3, fehler)
	zwei.ziehen(WELT_SEED, QUELLE_B, ART_Y, 2, fehler)
	zwei.ziehen(WELT_SEED, QUELLE_A, ART_X, 1, fehler)
	var schreiber_eins: AbschnittSchreiber = AbschnittSchreiber.new()
	var schreiber_zwei: AbschnittSchreiber = AbschnittSchreiber.new()

	# Act
	eins.abschnitt_schreiben(schreiber_eins)
	zwei.abschnitt_schreiben(schreiber_zwei)

	# Assert: Anzahl, dann (Quelle, Art, letzter Index) aufsteigend nach Quelle, dann Art
	assert_array(schreiber_eins.werte()).is_equal(schreiber_zwei.werte())
	assert_array(schreiber_eins.werte()).is_equal(
		[3, QUELLE_A, ART_X, 1, QUELLE_A, ART_Y, 3, QUELLE_B, ART_Y, 2]
	)
	assert_bool(schreiber_eins.kodieren().ok).is_true()
