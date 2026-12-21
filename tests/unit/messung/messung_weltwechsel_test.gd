## Test-Messung Story 008 (Teil Quelle): neue Welt mit Weltwechsel und `letzte_id` 0, Übernahme nach dem Neuladen
## (GDD `test-messung.md` Edge Cases „neue Welt“, „Absturz“, „alter Stand“; Regel 6; ADR-0002 §15/§16).
extends GdUnitTestSuite

var _pg: PgDouble = PgDouble.new()

const T_WELT: int = 1_796_000_000


func _quelle_mit(besuche: int, eingriffe: int, letzte: int) -> MessungQuelle:
	var q: MessungQuelle = MessungQuelle.new(MessungFixture.grenzen_start())
	q.wanduhr_setzen(func() -> int: return T_WELT)
	q.aendern(func(s: MessungStand) -> void:
		s.start_utc_s = 1_795_000_000
		s.start_offset_min = 60
		s.person = 0xA1B2C3D4
		for i: int in besuche:
			s.besuch_anhaengen(MessungStand.BesuchsSatz.new(1_795_000_000 + i, 60, 0, 500, 3))
		for i: int in eingriffe:
			s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(i + 1, 0, 0, 1, 1, 0, 0, 1, 0))
		s.letzte_id = letzte)
	return q


# --- AC-18 (Teil Quelle) -----------------------------------------------------------------------------------------

func test_ac18_neue_welt_wert_haengt_weltwechsel_an_und_setzt_letzte_id_0() -> void:
	# Arrange
	var q: MessungQuelle = _quelle_mit(20, 30, 30)
	var vorher: PackedByteArray = q.wert_lesen() as PackedByteArray

	# Act
	var wert: PackedByteArray = q.neue_welt_wert() as PackedByteArray

	# Assert: Quelle unverändert, neuer Wert mit allen Sätzen, Weltwechsel (T, 20, 30), Start gleich, letzte_id 0
	assert_array(q.wert_lesen() as PackedByteArray).is_equal(vorher)
	var s: MessungStand = MessungStand.dekodieren(wert)
	assert_int(s.besuche_anzahl()).is_equal(20)
	assert_int(s.eingriffe_anzahl()).is_equal(30)
	assert_int(s.weltwechsel.size()).is_equal(1)
	assert_array([s.weltwechsel[0].wand_utc_s, s.weltwechsel[0].position_besuche, s.weltwechsel[0].position_eingriffe]) \
			.is_equal([T_WELT, 20, 30])
	assert_int(s.start_utc_s).is_equal(1_795_000_000)
	assert_str(MessungStand.person_text(s.person)).is_equal("a1b2c3d4")
	assert_int(s.letzte_id).is_equal(0)


func test_ac18_nach_der_neuen_welt_wird_e5_wieder_uebernommen() -> void:
	# Arrange: die Gründung lädt den gezogenen Wert in die Quelle
	var q: MessungQuelle = _quelle_mit(20, 30, 30)
	q.laden(q.neue_welt_wert())
	var eingriffe: MessungEingriffe = MessungEingriffe.new(q, func() -> String: return "0.4.0", _pg.vollstaendig)
	var nw: NwDouble = NwDouble.new()
	NwDouble.bewertet(nw.fenster(36_000), 5, &"takt_setzen", 1, 1, 0, 0)

	# Act
	eingriffe.lesesicht_pruefen(nw.sicht())

	# Assert
	var s: MessungStand = q.stand()
	assert_int(s.eingriffe_anzahl()).is_equal(31)
	assert_int(s.eingriff(30).eingriffs_id).is_equal(5)
	assert_int(s.letzte_id).is_equal(5)


func test_ac18_weltwechsel_ueber_der_grenze_erhoeht_nur_den_zaehler() -> void:
	# Arrange: 16 Weltwechsel stehen schon
	var q: MessungQuelle = _quelle_mit(1, 0, 0)
	for i: int in 16:
		q.laden(q.neue_welt_wert())

	# Act
	var s: MessungStand = MessungStand.dekodieren(q.neue_welt_wert() as PackedByteArray)

	# Assert
	assert_int(s.weltwechsel.size()).is_equal(16)
	assert_int(s.weltwechsel_verworfen).is_equal(1)


func test_ac18_im_zustand_aus_bleibt_der_wert_der_neuen_welt_bytegleich() -> void:
	var alt: PackedByteArray = _quelle_mit(3, 2, 2).wert_lesen() as PackedByteArray
	var q: MessungQuelle = MessungQuelle.new(MessungFixture.grenzen_start(), false)
	q.wanduhr_setzen(func() -> int: return T_WELT)
	q.laden(alt)

	assert_array(q.neue_welt_wert() as PackedByteArray).is_equal(alt)


# --- AC-20 / AC-21 (Teil Quelle) ---------------------------------------------------------------------------------

func test_ac20_nach_neuladen_kommt_jeder_eingriff_genau_einmal() -> void:
	# Arrange: Fenster Bereit übernommen, dann Absturz vor dem nächsten Platz (der gesicherte Stand ist der alte)
	var q: MessungQuelle = MessungQuelle.new(MessungFixture.grenzen_start())
	var gesichert: PackedByteArray = q.wert_lesen() as PackedByteArray
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(36_000)
	NwDouble.bewertet(f, 1, &"takt_setzen", 1, 1, 0, 0)
	NwDouble.bewertet(f, 2, &"kai_kaufen", 2, 2, 0, 0)
	var pg: PgDouble = PgDouble.new()
	MessungEingriffe.new(q, func() -> String: return "0.4.0", pg.vollstaendig).lesesicht_pruefen(nw.sicht())

	# Act: Neuladen des alten Platzes, das Fenster erreicht erneut Bereit, zweimal geprüft
	var q2: MessungQuelle = MessungQuelle.new(MessungFixture.grenzen_start())
	q2.laden(gesichert)
	var e2: MessungEingriffe = MessungEingriffe.new(q2, func() -> String: return "0.4.0", pg.vollstaendig)
	e2.lesesicht_pruefen(nw.sicht())
	e2.lesesicht_pruefen(nw.sicht())

	# Assert
	var s: MessungStand = q2.stand()
	assert_int(s.eingriffe_anzahl()).is_equal(2)
	assert_array([s.eingriff(0).eingriffs_id, s.eingriff(1).eingriffs_id]).is_equal([1, 2])


func test_ac21_alter_stand_uebernimmt_drei_gehaltene_fenster_in_log_reihenfolge() -> void:
	# Arrange: Platz ohne Abschnitt (leere Messung), 3 Fenster Bereit, Gesehen, Im Logbuch
	var q: MessungQuelle = MessungQuelle.new(MessungFixture.grenzen_start())
	q.laden(q.leer())
	var nw: NwDouble = NwDouble.new()
	NwDouble.bewertet(nw.fenster(10_000, NachweisZustand.Wert.IM_LOGBUCH), 1, &"takt_setzen", 1, 1, 0, 0)
	NwDouble.bewertet(nw.fenster(20_000, NachweisZustand.Wert.GESEHEN), 2, &"grundsatz_setzen", 1, 1, 0, 0)
	NwDouble.bewertet(nw.fenster(30_000, NachweisZustand.Wert.BEREIT), 3, &"kai_kaufen", 1, 1, 0, 0)

	# Act
	MessungEingriffe.new(q, func() -> String: return "0.4.0", _pg.vollstaendig).lesesicht_pruefen(nw.sicht())

	# Assert
	var s: MessungStand = q.stand()
	assert_array([s.eingriff(0).eingriffs_id, s.eingriff(1).eingriffs_id, s.eingriff(2).eingriffs_id]).is_equal([1, 2, 3])
