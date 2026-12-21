## Test-Messung Story 005: Eingriffssätze bei Bereit (TR-messung-006; GDD `test-messung.md` Regeln 5 bis 7 ohne Status 3,
## Edge Cases „Übernahme“; ADR-0007 §4, ADR-0005 §7). Nachweis und Prognose als Doubles ([NwDouble], [PgDouble]).
extends GdUnitTestSuite

const T_Z: int = 36_000
const BUILD: String = "0.3.1"
const _W := NachweisZustand.Wert

var _quelle: MessungQuelle
var _pg: PgDouble


func before_test() -> void:
	_quelle = MessungQuelle.new(MessungFixture.grenzen_start())
	_pg = PgDouble.new()


func _eingriffe(quelle: MessungQuelle = null) -> MessungEingriffe:
	return MessungEingriffe.new(quelle if quelle != null else _quelle, func() -> String: return BUILD, _pg.vollstaendig)


func _werte(e: MessungStand.EingriffsSatz) -> Array:
	return [e.eingriffs_id, e.art, e.status, e.sp, e.se, e.vergleich, e.abstand, e.vollstaendig, e.build]


# Fenster aus AC-6: E1 bewertet, E2 Linienkauf ohne Prognose, E3 nicht ermittelt, dazu die Zeile Rest.
func _ac6_sicht(zustand: int = _W.BEREIT) -> NachweisLesesicht:
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z, zustand)
	NwDouble.bewertet(f, 1, &"takt_setzen", 2, 3, 1, 1)
	NwDouble.ohne_prognose(f, 2, &"linie_kaufen")
	NwDouble.nicht_ermittelt(f, 3, &"grundsatz_setzen")
	NwDouble.rest(f)
	return nw.sicht()


# --- AC-6 --------------------------------------------------------------------------------------------------------

func test_ac6_drei_saetze_in_log_reihenfolge_mit_status_0_1_2() -> void:
	# Arrange
	_pg.setzen(1, true)
	var m: MessungEingriffe = _eingriffe()

	# Act
	m.lesesicht_pruefen(_ac6_sicht())

	# Assert
	var s: MessungStand = _quelle.stand()
	var f: int = MessungStand.FEHLT
	assert_int(s.eingriffe_anzahl()).is_equal(3)
	assert_array(_werte(s.eingriff(0))).is_equal([1, 0, MessungStand.STATUS_BEWERTET, 2, 3, 1, 1, 1, 0])
	assert_array(_werte(s.eingriff(1))).is_equal([2, 3, MessungStand.STATUS_OHNE_PROGNOSE, f, f, f, f, 0, 0])
	assert_array(_werte(s.eingriff(2))).is_equal([3, 2, MessungStand.STATUS_NICHT_ERMITTELT, f, f, f, f, 0, 0])
	assert_str(s.builds[0]).is_equal(BUILD)
	assert_int(s.letzte_id).is_equal(3)


func test_ac6_fenster_ohne_freie_ergebnisse_ergibt_keinen_satz() -> void:
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z, _W.WIRD_GERECHNET)
	NwDouble.bewertet(f, 1, &"takt_setzen", 2, 3, 1, 1)

	_eingriffe().lesesicht_pruefen(nw.sicht())

	assert_int(_quelle.stand().eingriffe_anzahl()).is_equal(0)
	assert_int(_quelle.stand().letzte_id).is_equal(0)


func test_ac6_gesehen_und_im_logbuch_werden_auch_uebernommen() -> void:
	var nw: NwDouble = NwDouble.new()
	NwDouble.bewertet(nw.fenster(T_Z, _W.GESEHEN), 1, &"takt_setzen", 0, 0, 0, 0)
	NwDouble.bewertet(nw.fenster(T_Z + 100, _W.IM_LOGBUCH), 2, &"kai_kaufen", 0, 0, 0, 0)

	_eingriffe().lesesicht_pruefen(nw.sicht())

	assert_int(_quelle.stand().eingriffe_anzahl()).is_equal(2)


func test_ac6_jede_art_hat_ihren_index_aus_der_festen_liste() -> void:
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z)
	for i: int in MessungStand.ARTEN.size():
		NwDouble.bewertet(f, i + 1, MessungStand.ARTEN[i], 0, 0, 0, 0)

	_eingriffe().lesesicht_pruefen(nw.sicht())

	for i: int in MessungStand.ARTEN.size():
		assert_int(_quelle.stand().eingriff(i).art).is_equal(i)


# --- AC-7 --------------------------------------------------------------------------------------------------------

func test_ac7_fenster_nur_mit_ki_kommandos_ergibt_keinen_satz() -> void:
	# Arrange: KI-Kommandos tragen ID 0 und haben keine Eingriffszeile; nur der Rest steht da
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z)
	for i: int in 4:
		NwDouble.ohne_prognose(f, 0, &"schiff_kaufen")
	NwDouble.rest(f)

	# Act
	_eingriffe().lesesicht_pruefen(nw.sicht())

	# Assert
	assert_int(_quelle.stand().eingriffe_anzahl()).is_equal(0)
	assert_int(_quelle.stand().eingriffe_verworfen).is_equal(0)


# --- AC-8 --------------------------------------------------------------------------------------------------------

func test_ac8_nach_neuladen_bleibt_ein_erneut_bereites_fenster_bei_2_saetzen() -> void:
	# Arrange: Fenster mit 2 Eingriffen übernommen
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z)
	NwDouble.bewertet(f, 4, &"takt_setzen", 1, 1, 0, 0)
	NwDouble.bewertet(f, 5, &"schiffszahl_setzen", 1, 2, 1, 1)
	_eingriffe().lesesicht_pruefen(nw.sicht())

	# Act: Neuladen in eine neue Quelle, dasselbe Fenster meldet erneut Bereit
	var neu: MessungQuelle = MessungQuelle.new(MessungFixture.grenzen_start())
	neu.laden(_quelle.wert_lesen())
	_eingriffe(neu).lesesicht_pruefen(nw.sicht())

	# Assert
	assert_int(neu.stand().eingriffe_anzahl()).is_equal(2)
	assert_int(neu.stand().eingriffe_verworfen).is_equal(0)


func test_ac8_verworfene_ids_zaehlen_beim_erneuten_bereit_nicht_noch_einmal() -> void:
	# Arrange: Eingriffsliste voll, Fenster mit 2 Eingriffen wird verworfen
	var g: MessungGrenzen = _quelle.grenzen()
	_quelle.aendern(func(s: MessungStand) -> void:
		for i: int in g.eingriffe_max:
			s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(0)))
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z)
	NwDouble.bewertet(f, 4, &"takt_setzen", 1, 1, 0, 0)
	NwDouble.bewertet(f, 5, &"takt_setzen", 1, 1, 0, 0)
	_eingriffe().lesesicht_pruefen(nw.sicht())

	# Act
	_eingriffe().lesesicht_pruefen(nw.sicht())

	# Assert
	assert_int(_quelle.stand().eingriffe_verworfen).is_equal(2)
	assert_int(_quelle.stand().letzte_id).is_equal(5)


func test_ac11_drei_eingriffe_bei_einem_freien_platz_ergeben_einen_satz_und_zwei_verworfene() -> void:
	# Arrange
	var g: MessungGrenzen = _quelle.grenzen()
	_quelle.aendern(func(s: MessungStand) -> void:
		for i: int in g.eingriffe_max - 1:
			s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(0)))

	# Act
	_eingriffe().lesesicht_pruefen(_ac6_sicht())

	# Assert
	var s: MessungStand = _quelle.stand()
	assert_int(s.eingriffe_anzahl()).is_equal(512)
	assert_int(s.eingriff(511).eingriffs_id).is_equal(1)
	assert_int(s.eingriffe_verworfen).is_equal(2)


func test_regel2_im_zustand_aus_bleibt_der_block_bytegleich() -> void:
	var aus: MessungQuelle = MessungQuelle.new(MessungFixture.grenzen_start(), false)
	var vorher: PackedByteArray = aus.wert_lesen() as PackedByteArray

	_eingriffe(aus).lesesicht_pruefen(_ac6_sicht())

	assert_array(aus.wert_lesen() as PackedByteArray).is_equal(vorher)
