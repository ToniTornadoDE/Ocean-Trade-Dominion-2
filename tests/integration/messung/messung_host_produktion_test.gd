## Test-Messung Story 007 über den Produktionsstart des Hosts (GDD `test-messung.md` Regel 3, AC-27 Teil 1; ADR-0002
## §15, §16 Schritt 4): Hauptszene `host.tscn` mit leerem [FakeAdapter], Gründung über [method Host.gruendung_bestaetigen]
## wie das Gründungsblatt, danach Bilder in Live. Nichts verdrahtet der Test von Hand: Quelle, Ladeweg und `welt_angelegt`
## kommen aus `Host._messung_bauen`.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const WAND_S: int = 1_797_000_000

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return WAND_S
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
	add_child(host)
	return auto_free(host)


func test_ac27_neue_welt_aus_leerem_speicher_ergibt_beim_live_genau_einen_satz_mit_start() -> void:
	# Arrange: leerer Speicher, Messung angemeldet und leer
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.messung).is_not_null()
	assert_int(e.messung.quelle().stand().besuche_anzahl()).is_equal(0)

	# Act: Gründung, bis der Kern Live ist, dann weitere Bilder
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	for _i: int in 60:
		if e.kern.zustand() == KernZustand.LIVE:
			break
		await get_tree().process_frame
	assert_str(String(e.kern.zustand())).is_equal("live")
	for _i: int in 10:
		await get_tree().process_frame

	# Assert
	var s: MessungStand = e.messung.quelle().stand()
	assert_int(s.besuche_anzahl()).is_equal(1)
	assert_int(s.start_utc_s).is_equal(WAND_S)
	assert_int(s.besuch(0).wand_utc_s).is_equal(WAND_S)

