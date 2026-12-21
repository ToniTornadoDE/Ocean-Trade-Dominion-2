## Test-Messung Story 006: Status 3 bei Kauf im Fenster (TR-messung-006; GDD `test-messung.md` Regel 7, Cross-Review
## S3-b; ADR-0007 §4). Nachweis, Prognose und Log als Doubles; das Log liest die Messung nur über `log_lesen` in Blöcken.
extends GdUnitTestSuite

## Beginn des Fensters und Spielzeit von E1 (AC-28: `t_i` = T).
const T_Z: int = 36_000
const T: int = 40_000
const LAENGE_S: int = 86_400
const SPIELER: int = 1
const KI: int = 2
const _W := NachweisZustand.Wert

var _quelle: MessungQuelle
var _pg: PgDouble
var _log: LogDouble


func before_test() -> void:
	_quelle = MessungQuelle.new(MessungFixture.grenzen_start())
	_pg = PgDouble.new()
	_log = LogDouble.new()


func _eingriffe() -> MessungEingriffe:
	return MessungEingriffe.new(_quelle, func() -> String: return "0.3.1", _pg.vollstaendig, _log.log_lesen)


# Fenster aus AC-28: E1 `takt_setzen` bei T (id 1), `kai_kaufen` bei T + 600 (id 2), E2 `grundsatz_setzen` bei
# T + 1 200 (id 3). E1 und E2 bewertet und vollständig; der Kauf ohne Prognose.
func _ac28(vorher: Array = []) -> NachweisLesesicht:
	for v: Array in vorher:
		_log.anhaengen(v[0], v[1], v[2], v[3])
	_log.anhaengen(T, &"takt_setzen", 1)
	_log.anhaengen(T + 600, &"kai_kaufen", 2)
	_log.anhaengen(T + 1200, &"grundsatz_setzen", 3)
	_pg.setzen(1, true)
	_pg.setzen(3, true)
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z)
	f.laenge_s = LAENGE_S
	NwDouble.bewertet(f, 1, &"takt_setzen", 2, 3, 1, 1)
	NwDouble.ohne_prognose(f, 2, &"kai_kaufen")
	NwDouble.bewertet(f, 3, &"grundsatz_setzen", -1, -1, 0, 0)
	return nw.sicht()


func _status() -> Array:
	var s: MessungStand = _quelle.stand()
	var aus: Array = []
	for i: int in s.eingriffe_anzahl():
		aus.append(s.eingriff(i).status)
	return aus


# --- AC-28 -------------------------------------------------------------------------------------------------------

func test_ac28_kauf_nach_e1_gibt_e1_status_3_mit_den_werten_des_nachweises() -> void:
	# Act
	_eingriffe().lesesicht_pruefen(_ac28())

	# Assert
	var s: MessungStand = _quelle.stand()
	assert_array(_status()).is_equal([MessungStand.STATUS_MIT_KAUF, MessungStand.STATUS_OHNE_PROGNOSE,
			MessungStand.STATUS_BEWERTET])
	var e1: MessungStand.EingriffsSatz = s.eingriff(0)
	assert_array([e1.sp, e1.se, e1.vergleich, e1.abstand, e1.vollstaendig]).is_equal([2, 3, 1, 1, 1])
	var e2: MessungStand.EingriffsSatz = s.eingriff(2)
	assert_array([e2.sp, e2.se, e2.vergleich, e2.abstand]).is_equal([-1, -1, 0, 0])


func test_ac28_schiffskauf_vor_e1_aendert_nichts() -> void:
	# Arrange: ohne den Kaikauf, mit `schiff_kaufen` bei T − 60 (ID 0)
	_log.anhaengen(T - 60, &"schiff_kaufen", 0)
	_log.anhaengen(T, &"takt_setzen", 1)
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z)
	f.laenge_s = LAENGE_S
	NwDouble.bewertet(f, 1, &"takt_setzen", 2, 3, 1, 1)

	# Act
	_eingriffe().lesesicht_pruefen(nw.sicht())

	# Assert
	assert_array(_status()).is_equal([MessungStand.STATUS_BEWERTET])


func test_ac28_schiffskauf_nach_e1_gibt_status_3() -> void:
	_log.anhaengen(T, &"takt_setzen", 1)
	_log.anhaengen(T + 60, &"schiff_kaufen", 0)
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z)
	f.laenge_s = LAENGE_S
	NwDouble.bewertet(f, 1, &"takt_setzen", 2, 3, 1, 1)

	_eingriffe().lesesicht_pruefen(nw.sicht())

	assert_array(_status()).is_equal([MessungStand.STATUS_MIT_KAUF])


func test_ac28_jede_kaufart_zaehlt() -> void:
	for art: StringName in MessungEingriffe.KAUFARTEN:
		before_test()
		_log.anhaengen(T, &"takt_setzen", 1)
		_log.anhaengen(T + 60, art, 0 if art in [&"schiff_kaufen", &"region_erschliessen"] else 2)
		var nw: NwDouble = NwDouble.new()
		var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z)
		f.laenge_s = LAENGE_S
		NwDouble.bewertet(f, 1, &"takt_setzen", 2, 3, 1, 1)

		_eingriffe().lesesicht_pruefen(nw.sicht())

		assert_int(_quelle.stand().eingriff(0).status).override_failure_message(String(art)) \
				.is_equal(MessungStand.STATUS_MIT_KAUF)


func test_ac28_kauf_der_ki_und_kauf_nach_dem_fensterende_zaehlen_nicht() -> void:
	_log.anhaengen(T, &"takt_setzen", 1)
	_log.anhaengen(T + 60, &"schiff_kaufen", 0, KI)
	_log.anhaengen(T_Z + LAENGE_S, &"schiff_kaufen", 0)
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z)
	f.laenge_s = LAENGE_S
	NwDouble.bewertet(f, 1, &"takt_setzen", 2, 3, 1, 1)

	_eingriffe().lesesicht_pruefen(nw.sicht())

	assert_array(_status()).is_equal([MessungStand.STATUS_BEWERTET])


func test_ac28_nicht_ermittelt_bleibt_status_2_trotz_kauf() -> void:
	_log.anhaengen(T, &"takt_setzen", 1)
	_log.anhaengen(T + 60, &"schiff_kaufen", 0)
	var nw: NwDouble = NwDouble.new()
	var f: NachweisLesesicht.FensterSicht = nw.fenster(T_Z)
	f.laenge_s = LAENGE_S
	NwDouble.nicht_ermittelt(f, 1, &"takt_setzen")

	_eingriffe().lesesicht_pruefen(nw.sicht())

	assert_array(_status()).is_equal([MessungStand.STATUS_NICHT_ERMITTELT])


func test_log_wird_in_bloecken_und_ab_dem_fensterbeginn_gelesen() -> void:
	# Arrange: 1 000 Einträge vor dem Fenster, dann das Fenster aus AC-28
	var vorher: Array = []
	for i: int in 1000:
		vorher.append([i, &"takt_setzen", 0, KI])
	var sicht: NachweisLesesicht = _ac28(vorher)

	# Act
	_eingriffe().lesesicht_pruefen(sicht)

	# Assert: keine ganze Log-Kopie; jeder Aufruf höchstens ein Block
	assert_int(_status()[0]).is_equal(MessungStand.STATUS_MIT_KAUF)
	assert_int(_log.gelesen).is_less(200)
