## Nachweis Story 032, AC-1, AC-2 und AC-7 (ADR-0015 Nachtrag 2026-12-22): Eintragstext der Fensterdaten-Version 2 mit
## `umlauf_s`, `ergebnis_v` und den Bits `ohne_schiff` und `ergebnis_v` gültig; Migration aus Version 1 mit Grundwerten.
extends GdUnitTestSuite

const UMLAUF_S: int = 43_200
const ERGEBNIS_V: int = -2_700


func _eintrag() -> NachweisEintrag:
	var e: NachweisEintrag = NachweisEintrag.new()
	e.eingriff_id = 7
	e.kommando_art = &"linie_kaufen"
	e.ziel = 3
	e.t_i = 1_800
	e.log_index = 4
	e.t_z = 0
	e.erl_ti_gueltig = true
	e.fertig = true
	e.se = -2
	e.ergebnis = -50_000
	e.basis = 1_000_000
	e.ursache = 1
	e.k = 1
	e.beitraege = [-40_000, 0, -5_000]
	e.umlauf_s = UMLAUF_S
	e.ohne_schiff = true
	e.ergebnis_v = ERGEBNIS_V
	e.ergebnis_v_gueltig = true
	return e


# AC-1

func test_v2_text_traegt_22_feste_felder_und_liest_sich_zurueck() -> void:
	# Arrange
	var e: NachweisEintrag = _eintrag()

	# Act
	var text: String = e.zu_text()
	var zurueck: NachweisEintrag = NachweisEintrag.aus_text(text, Nachweis.FENSTERDATEN_VERSION)

	# Assert
	assert_int(NachweisEintrag.TEXT_FELDER).is_equal(22)
	assert_int(text.split(",").size()).is_equal(22 + 3)
	assert_object(zurueck).is_not_null()
	assert_int(zurueck.umlauf_s).is_equal(UMLAUF_S)
	assert_bool(zurueck.ohne_schiff).is_true()
	assert_int(zurueck.ergebnis_v).is_equal(ERGEBNIS_V)
	assert_bool(zurueck.ergebnis_v_gueltig).is_true()
	assert_array(zurueck.beitraege).is_equal([-40_000, 0, -5_000])
	assert_str(zurueck.zu_text()).is_equal(text)


func test_neue_bits_liegen_auf_32_und_64() -> void:
	assert_int(NachweisEintrag.BIT_OHNE_SCHIFF).is_equal(32)
	assert_int(NachweisEintrag.BIT_ERGEBNIS_V_GUELTIG).is_equal(64)


func test_grundwerte_eines_neuen_eintrags() -> void:
	var e: NachweisEintrag = NachweisEintrag.new()

	assert_int(e.umlauf_s).is_equal(NachweisEintrag.KEIN_UMLAUF)
	assert_int(NachweisEintrag.KEIN_UMLAUF).is_equal(-1)
	assert_bool(e.ohne_schiff).is_false()
	assert_bool(e.ergebnis_v_gueltig).is_false()


# AC-2

func test_v1_text_liest_sich_mit_grundwerten() -> void:
	# Arrange: Text der Version 1, 20 feste Felder und drei Beiträge
	var v1: String = "7,linie_kaufen,3,0,0,0,1800,4,0,6,,0,0,-2,-50000,1000000,9,0,1,1,-40000,0,-5000"

	# Act
	var e: NachweisEintrag = NachweisEintrag.aus_text(v1, 1)

	# Assert
	assert_object(e).is_not_null()
	assert_int(e.eingriff_id).is_equal(7)
	assert_int(e.ursache).is_equal(1)
	assert_array(e.beitraege).is_equal([-40_000, 0, -5_000])
	assert_int(e.umlauf_s).is_equal(-1)
	assert_bool(e.ohne_schiff).is_false()
	assert_bool(e.ergebnis_v_gueltig).is_false()


func test_v1_text_als_v2_gelesen_verliert_keine_beitraege_falsch() -> void:
	# Ein v2-Text hat mindestens 22 Felder; ein v1-Text mit nur 20 Feldern ist als v2 nicht lesbar.
	var v1_ohne_beitraege: String = "7,takt_setzen,3,0,0,0,1800,4,0,6,,0,0,0,0,1,9,0,0,1"

	assert_object(NachweisEintrag.aus_text(v1_ohne_beitraege, 2)).is_null()
	assert_object(NachweisEintrag.aus_text(v1_ohne_beitraege, 1)).is_not_null()


func test_unbekannte_version_ist_nicht_lesbar() -> void:
	assert_object(NachweisEintrag.aus_text(_eintrag().zu_text(), 3)).is_null()


func test_fensterdaten_v1_werden_angenommen_und_als_v2_geschrieben() -> void:
	# Arrange: Fensterdaten eines Nachweises, auf Version 1 zurückgebaut
	var n: Nachweis = Nachweis.new(KontrollPlaner.new())
	var fehler: FehlerPort = FehlerPort.new()
	n.fehler_setzen(fehler)
	var v1: String = "7,takt_setzen,3,0,0,0,1800,4,0,7,,0,0,0,0,1,9,0,0,0"
	var daten: Dictionary = {
		Nachweis.SCHLUESSEL_VERSION: 1, Nachweis.SCHLUESSEL_T_Z_AKTUELL: 0,
		Nachweis.SCHLUESSEL_FENSTER: [], Nachweis.SCHLUESSEL_EINTRAEGE: [v1], Nachweis.SCHLUESSEL_AUFTRAEGE: [],
	}

	# Act
	n.zuruecksetzen(daten)
	var neu: Dictionary = n.fensterdaten_lesen() as Dictionary

	# Assert
	assert_int(fehler.wert()).is_equal(0)
	assert_int(n.eintraege().size()).is_equal(1)
	assert_int(n.eintraege()[0].umlauf_s).is_equal(-1)
	assert_int(neu[Nachweis.SCHLUESSEL_VERSION]).is_equal(2)
	assert_int(((neu[Nachweis.SCHLUESSEL_EINTRAEGE] as Array)[0] as String).split(",").size()).is_equal(22)


func test_fensterdaten_mit_version_3_bleiben_unlesbar() -> void:
	var n: Nachweis = Nachweis.new(KontrollPlaner.new())
	var fehler: FehlerPort = FehlerPort.new()
	n.fehler_setzen(fehler)

	n.zuruecksetzen({Nachweis.SCHLUESSEL_VERSION: 3, Nachweis.SCHLUESSEL_EINTRAEGE: []})

	assert_int(fehler.wert()).is_equal(1)


# AC-7: größter Eintrag mit allen Feldern am Rand
func test_eintrag_v2_mit_grossen_werten_bleibt_klein() -> void:
	var e: NachweisEintrag = _eintrag()
	e.umlauf_s = 9_999_999
	e.ergebnis_v = -9_223_372_036_854_775_807

	assert_int(e.zu_text().to_utf8_buffer().size()).is_less(256)
