## Test-Messung Story 007 (Teil Fabrik): [method HostMessung.fuer_host] mit echtem Kern ([EchterKernAufbau]) und echtem
## Nachweis (GDD `test-messung.md` Regeln 3 und 4; ADR-0003 §2, ADR-0005 §7). Wanduhr, Offset und Build kommen aus
## [HostUhr] und [HostEingaenge] mit Test-Quellen; `hub_pm` und Regionen aus der Investitionen-Lesesicht des Kerns.
extends GdUnitTestSuite

const WAND_S: int = 1_795_000_000
const VERSATZ_JS_MIN: int = -60
const KENNUNG: String = "abc1234-20261222"
const BILDER: int = 50

var _a: EchterKernAufbau
var _wand: int = WAND_S


func before_test() -> void:
	_wand = WAND_S
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_a.abarbeiten()


func _messung(aktiv: bool = true) -> HostMessung:
	var e: MessungEinstellungen = MessungEinstellungen.new(aktiv, MessungFixture.grenzen_start(), 14)
	var uhr: HostUhr = HostUhr.new(func() -> float: return float(_wand))
	var eingaenge: HostEingaenge = HostEingaenge.new(func() -> Variant: return VERSATZ_JS_MIN,
			func() -> Variant: return KENNUNG)
	return HostMessung.fuer_host(e, uhr, eingaenge, _a.kern, null)


func _oeffnen(m: HostMessung) -> void:
	for i: int in BILDER:
		_a.kern.bild()
	_a.kern.sichtbarkeit_setzen(false)
	m.host_bild()
	_a.uhr.vorwaerts(3_600)
	_wand += 3_600
	_a.kern.sichtbarkeit_setzen(true)
	m.host_bild()


func test_oeffnen_schreibt_einen_satz_mit_den_host_werten() -> void:
	# Arrange
	var m: HostMessung = _messung()

	# Act
	_oeffnen(m)

	# Assert
	var s: MessungStand = m.quelle().stand()
	assert_int(s.besuche_anzahl()).is_equal(1)
	var b: MessungStand.BesuchsSatz = s.besuch(0)
	assert_int(b.wand_utc_s).is_equal(WAND_S + 3_600)
	assert_int(b.offset_min).is_equal(60)
	assert_str(s.builds[b.build]).is_equal(KENNUNG)
	assert_int(b.regionen).is_greater_equal(1)
	assert_int(s.start_utc_s).is_equal(WAND_S + 3_600)


# Regel 3: `hub_pm` ist das Stilmaß des Spielers, nicht der Rückfall 0: vier Linien über einen gemeinsamen Hafen ergeben 1000.
func test_oeffnen_traegt_das_stilmass_des_netzes() -> void:
	# Arrange
	var netz: Liniennetz = _a.system(&"liniennetz") as Liniennetz
	var mitte: int = EchterKernAufbau.HAEFEN[0]
	var nr: int = EchterKernAufbau.LINIE
	for hafen: int in range(1, 6):
		if hafen != mitte and hafen != EchterKernAufbau.HAEFEN[1]:
			nr += 1
			var haefen: Array[int] = [mitte, hafen]
			netz.zustand().setzen(Linie.new(nr, EchterKernAufbau.BESITZER, haefen, 1))
			(_a.system(&"fracht") as Fracht).api().linie_angelegt(nr)
	var m: HostMessung = _messung()

	# Act
	_oeffnen(m)

	# Assert
	assert_int(m.quelle().stand().besuch(0).hub_pm).is_equal(1000)


func test_welt_angelegt_schreibt_beim_live_einen_satz_und_der_weltwechsel_traegt_die_wanduhr() -> void:
	var m: HostMessung = _messung()
	m.quelle().laden(m.quelle().neue_welt_wert())
	m.welt_angelegt()

	m.host_bild()
	m.host_bild()

	var s: MessungStand = m.quelle().stand()
	assert_int(s.besuche_anzahl()).is_equal(1)
	assert_int(s.weltwechsel.size()).is_equal(1)
	assert_int(s.weltwechsel[0].wand_utc_s).is_equal(WAND_S)


func test_zustand_aus_schreibt_nichts() -> void:
	var m: HostMessung = _messung(false)
	var vorher: PackedByteArray = m.quelle().wert_lesen() as PackedByteArray
	m.welt_angelegt()

	_oeffnen(m)

	assert_array(m.quelle().wert_lesen() as PackedByteArray).is_equal(vorher)
