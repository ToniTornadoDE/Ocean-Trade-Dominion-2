## Test-Messung Story 007 (Teil Host-Baustein): Besuchsauslöser in [HostMessung] (GDD `test-messung.md` Regel 3; ADR-0005 §7,
## ADR-0002 §16). Auslöser: Öffnen des Kerns, Live nach einer bestätigten neuen Welt, geladener Import. Je Laden oder Weltstart
## höchstens ein Satz. Der Kern-Status ist ein einfaches [KernStatus]-Objekt, das der Test setzt.
extends GdUnitTestSuite

const T: int = 1_795_000_000

var _status: KernStatus
var _quelle: MessungQuelle
var _host: HostMessung
var _pg: PgDouble = PgDouble.new()
var _nw: NwDouble


func before_test() -> void:
	_status = KernStatus.new()
	_quelle = MessungQuelle.new(MessungFixture.grenzen_start())
	_nw = NwDouble.new()
	var eingaben: Callable = func() -> MessungBesuche.Eingaben:
		var e: MessungBesuche.Eingaben = MessungBesuche.Eingaben.new()
		e.wand_utc_s = T
		e.offset_min = 60
		e.build_kennung = "0.4.0"
		e.hub_pm = 500
		e.regionen = 1
		return e
	_host = HostMessung.new(_quelle, eingaben, func() -> int: return 0xA1B2C3D4, func() -> String: return "0.4.0",
			_pg.vollstaendig, Callable())


func _bild(zustand: StringName, oeffnen_seit: int = -1) -> void:
	_status.zustand = zustand
	_status.oeffnen_seit = oeffnen_seit
	_host.bild(_status, _nw.sicht())


func _besuche() -> int:
	return _quelle.stand().besuche_anzahl()


# --- AC-27 -------------------------------------------------------------------------------------------------------

func test_ac27_neue_welt_traegt_den_satz_schon_im_gruendungswert_und_live_fuegt_keinen_an() -> void:
	# Arrange: leerer Speicher; die Gründung zieht den Wert und lädt ihn (ADR-0002 §15, Nachtrag 2026-12-22)
	var wert: PackedByteArray = _quelle.neue_welt_wert() as PackedByteArray

	# Act
	_quelle.laden(wert)
	_host.welt_angelegt()

	# Assert: der Satz steht schon im Wert des Gründungsplatzes, mit Start
	var im_wert: MessungStand = MessungStand.dekodieren(wert)
	assert_int(im_wert.besuche_anzahl()).is_equal(1)
	assert_int(im_wert.besuch(0).wand_utc_s).is_equal(T)
	assert_int(im_wert.start_utc_s).is_equal(T)
	_bild(&"nachholen")
	_bild(&"live")
	_bild(&"live")
	assert_int(_besuche()).is_equal(1)


func test_ac27_neue_welt_mit_oeffnen_beim_uebergang_nach_live_bleibt_bei_einem_satz() -> void:
	# Arrange
	_quelle.laden(_quelle.neue_welt_wert())
	_host.welt_angelegt()

	# Act: der Kern meldet beim Übergang der neuen Welt ein Öffnen
	_bild(&"nachholen", T)
	_bild(&"live", T)
	_bild(&"live", T)

	# Assert
	assert_int(_besuche()).is_equal(1)


func test_nach_der_gruendung_zaehlt_ein_spaeteres_oeffnen_wieder() -> void:
	# Arrange
	_quelle.laden(_quelle.neue_welt_wert())
	_host.welt_angelegt()
	_bild(&"live")

	# Act: ein neues Öffnen später in derselben Sitzung
	_bild(&"live", T + 7_200)

	# Assert
	assert_int(_besuche()).is_equal(2)


func test_weltwechsel_position_zaehlt_die_besuche_vor_dem_satz_der_neuen_welt() -> void:
	# Arrange: ein Besuch der alten Welt
	_bild(&"live", T - 86_400)
	assert_int(_besuche()).is_equal(1)

	# Act
	var s: MessungStand = MessungStand.dekodieren(_quelle.neue_welt_wert() as PackedByteArray)

	# Assert
	assert_int(s.besuche_anzahl()).is_equal(2)
	assert_int(s.weltwechsel[0].position_besuche).is_equal(1)
	assert_int(_besuche()).is_equal(1)


func test_ac27_import_ohne_oeffnen_ergibt_genau_einen_satz() -> void:
	_host.import_geladen()

	_bild(&"nachholen")
	_bild(&"live")
	_bild(&"live")

	assert_int(_besuche()).is_equal(1)


func test_ac27_import_mit_oeffnen_beim_laden_ergibt_genau_einen_satz_nicht_zwei() -> void:
	_host.import_geladen()

	_bild(&"laden", T)
	_bild(&"nachholen", T)
	_bild(&"live", T)

	assert_int(_besuche()).is_equal(1)


func test_oeffnen_des_kerns_ergibt_je_wert_einen_satz() -> void:
	_bild(&"live", T)
	_bild(&"live", T)
	_bild(&"pausiert", -1)
	_bild(&"live", T + 600)

	assert_int(_besuche()).is_equal(2)


func test_ohne_ausloeser_kein_satz() -> void:
	_bild(&"live")
	_bild(&"live")

	assert_int(_besuche()).is_equal(0)


func test_bild_uebernimmt_eingriffe_eines_bereiten_fensters() -> void:
	NwDouble.bewertet(_nw.fenster(36_000), 1, &"takt_setzen", 1, 1, 0, 0)

	_bild(&"live")

	assert_int(_quelle.stand().eingriffe_anzahl()).is_equal(1)


func test_im_zustand_aus_bleibt_der_block_bytegleich() -> void:
	var aus: MessungQuelle = MessungQuelle.new(MessungFixture.grenzen_start(), false)
	var vorher: PackedByteArray = aus.wert_lesen() as PackedByteArray
	var h: HostMessung = HostMessung.new(aus, func() -> MessungBesuche.Eingaben: return MessungBesuche.Eingaben.new(),
			func() -> int: return 1, func() -> String: return "x", _pg.vollstaendig, Callable())
	NwDouble.bewertet(_nw.fenster(36_000), 1, &"takt_setzen", 1, 1, 0, 0)
	h.welt_angelegt()
	_status.zustand = &"live"
	_status.oeffnen_seit = T

	h.bild(_status, _nw.sicht())

	assert_array(aus.wert_lesen() as PackedByteArray).is_equal(vorher)
