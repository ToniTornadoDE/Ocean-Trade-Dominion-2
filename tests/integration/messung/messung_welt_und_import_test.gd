## Test-Messung Story 008 (Integration): neue Welt über die Host-Fabrik mit echtem Kern und Import über den Weg des
## Produkts (GDD `test-messung.md` Regel 13, Edge Case „neue Welt“, AC-18, AC-19; ADR-0002 §15, §16 Schritt 4).
##
## AC-18: [method HostMessung.fuer_host] am echten Kern ([EchterKernAufbau]); die Quelle trägt 20 Besuchs- und 30
## Eingriffssätze. Die Gründung lädt [method MessungQuelle.neue_welt_wert] und meldet `welt_angelegt`; beim nächsten Bild
## in Live kommt genau ein Besuchssatz an Position 20 dazu.
##
## AC-19: Gerät A exportiert einen Platz mit Messung M_A ([SpielstandExport]); Gerät B lädt seinen Platz mit M_B in der
## Hauptszene `host.tscn` über einen [FakeAdapter], prüft den Import mit den Modulen des Kerns und der Messungsquelle,
## ersetzt ihn mit [SpielstandErsetzen] und startet neu über demselben Speicher. Gelesen wird der Block direkt nach dem
## Laden, vor dem ersten Bild (ein Öffnen beim Laden schriebe danach einen Besuchssatz an).
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const WAND_S: int = 1_796_000_000
const START_S: int = 1_795_000_000
const KENNUNG: String = "abc1234-20261222"

var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _wand: int = WAND_S


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0
	_wand = WAND_S


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


## Füllt [param q] mit [param besuche] Besuchs- und [param eingriffe] Eingriffssätzen; [param person] unterscheidet Geräte.
func _fuellen(q: MessungQuelle, besuche: int, eingriffe: int, person: int) -> void:
	q.aendern(func(s: MessungStand) -> void:
		s.start_utc_s = START_S
		s.start_offset_min = 60
		s.person = person
		for i: int in besuche:
			s.besuch_anhaengen(MessungStand.BesuchsSatz.new(START_S + i, 60, 0, 500, 3))
		for i: int in eingriffe:
			s.eingriff_anhaengen(MessungStand.EingriffsSatz.new(i + 1, 0, 0, 1, 1, 0, 0, 1, 0))
		s.letzte_id = eingriffe)


## Ein Messungsblock mit [param besuche] und [param eingriffe] Sätzen.
func _block(besuche: int, eingriffe: int, person: int) -> PackedByteArray:
	var q: MessungQuelle = MessungQuelle.new(MessungFixture.grenzen_start())
	_fuellen(q, besuche, eingriffe, person)
	return q.wert_lesen() as PackedByteArray


# --- AC-18 --------------------------------------------------------------------------------------------------------

func test_ac18_neue_welt_behaelt_alle_saetze_und_schreibt_beim_live_einen_satz_an_position_20() -> void:
	# Arrange: echter Kern, Host-Fabrik, Messung mit 20 Besuchen und 30 Eingriffen
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	var e: MessungEinstellungen = MessungEinstellungen.new(true, MessungFixture.grenzen_start(), 14)
	var uhr: HostUhr = HostUhr.new(func() -> float: return float(_wand))
	var eingaenge: HostEingaenge = HostEingaenge.new(func() -> Variant: return -60, func() -> Variant: return KENNUNG)
	var m: HostMessung = HostMessung.fuer_host(e, uhr, eingaenge, a.kern, null)
	_fuellen(m.quelle(), 20, 30, 0xA1B2C3D4)

	# Act: Gründung lädt den Wert der neuen Welt und meldet sie; zwei Bilder in Live
	m.quelle().laden(m.quelle().neue_welt_wert())
	m.welt_angelegt()
	m.host_bild()
	m.host_bild()

	# Assert
	var s: MessungStand = m.quelle().stand()
	assert_int(s.besuche_anzahl()).is_equal(21)
	assert_int(s.eingriffe_anzahl()).is_equal(30)
	assert_int(s.start_utc_s).is_equal(START_S)
	assert_int(s.weltwechsel.size()).is_equal(1)
	assert_int(s.weltwechsel[0].wand_utc_s).is_equal(WAND_S)
	assert_int(s.weltwechsel[0].position_besuche).is_equal(20)
	assert_int(s.weltwechsel[0].position_eingriffe).is_equal(30)
	assert_int(s.besuch(20).wand_utc_s).is_equal(WAND_S)
	assert_int(s.letzte_id).is_equal(0)


# --- AC-19 --------------------------------------------------------------------------------------------------------

## Startet die Hauptszene mit [param adapter] als Speicher.
func _host_starten(adapter: FakeAdapter) -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(ein: Host.Eingaben) -> void:
		ein.uhr_quelle = func() -> float: return 1_700_000_000
		ein.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		ein.scheibe_uhr = ein.scheiben_zeit
		ein.tag_quelle = func(_name: StringName) -> bool: return false
		ein.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		ein.fehler_senke = func(_art: StringName) -> void: pass
		ein.max_fps_schnittstelle = HostTakt.MaxFps.new()
		ein.adapter_fabrik = func() -> SpeicherAdapter: return adapter
	add_child(host)
	return auto_free(host)


## Der Platz der gegründeten Welt von [param aufbau] mit dem Abschnitt `messung` = [param messung].
func _platz(aufbau: EchterKernAufbau, messung: PackedByteArray, uhr_s: int) -> PackedByteArray:
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in aufbau.kern.abschnitte_schreiben(true):
		abschnitte[String(schreiber.schluessel)] = PlatzFormat.Abschnitt.new(schreiber.version, schreiber.werte())
	abschnitte["einstieg"] = PlatzFormat.Abschnitt.new(1, {"teil1_fertig": 1, "teil2_fertig": 0})
	abschnitte[String(MessungQuelle.SCHLUESSEL)] = PlatzFormat.Abschnitt.new(MessungQuelle.VERSION, messung)
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = aufbau.befund.regeln.version()
	kopf.generation = 1
	kopf.sicherungsnummer = 1
	return PlatzFormat.bauen(kopf, abschnitte, FakeUhr.new(uhr_s)).bytes


## Der gehaltene Block der Messung im Host.
func _messung_im_host(host: Host) -> PackedByteArray:
	var m: HostMessung = host.start_ergebnis().messung
	assert_object(m).is_not_null()
	return m.quelle().wert_lesen() as PackedByteArray


func test_ac19_import_ersetzt_die_messung_bytegleich_durch_die_des_exportierenden_geraets() -> void:
	# Arrange: Gerät A mit M_A exportiert; Gerät B lädt seinen Platz mit M_B
	var aufbau: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(aufbau.startfehler).is_empty()
	assert_bool(aufbau.gruenden()).is_true()
	var m_a: PackedByteArray = _block(5, 7, 0x0A0A0A0A)
	var m_b: PackedByteArray = _block(2, 1, 0x0B0B0B0B)
	assert_array(m_a).is_not_equal(m_b)
	var geraet_a: SpielstandExport = SpielstandExport.new()
	geraet_a.platz_merken(&"A", _platz(aufbau, m_a, 1_797_163_200), 0)
	var adapter: FakeAdapter = FakeAdapter.new()
	var bytes_b: PackedByteArray = _platz(aufbau, m_b, 1_797_000_000)
	adapter.schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), bytes_b, 0)
	var lokal: SpielstandExport = SpielstandExport.new()
	lokal.platz_merken(&"A", bytes_b, 0)
	var host: Host = _host_starten(adapter)
	assert_str(String(host.start_ergebnis().fehler)).is_empty()
	assert_array(_messung_im_host(host)).is_equal(m_b)
	var systeme: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in aufbau.kern.module_in_ordnung():
		systeme.append(HostLaden.ModulAbschnitt.new(modul))
	var quellen: Dictionary = {&"einstieg": EinstiegFortschritt.new(),
			MessungQuelle.SCHLUESSEL: MessungQuelle.new(MessungFixture.grenzen_start())}
	var pruefung: ImportPruefung = lokal.importieren_pruefen(geraet_a.exportieren(), systeme, quellen)
	assert_bool(pruefung.ersetzen_erlaubt()).is_true()

	# Act: ersetzen, dann neu laden über demselben Speicher
	var e: Host.Ergebnis = host.start_ergebnis()
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(e.spielstand, e.adapter, 1)
	var ergebnisse: Array[StringName] = []
	ersetzen.ersetzt.connect(func(_id: int, ergebnis: StringName) -> void: ergebnisse.append(ergebnis))
	assert_int(ersetzen.ersetzen(pruefung)).is_greater(0)
	host.queue_free()
	await get_tree().process_frame
	var neu: Host = _host_starten(adapter)

	# Assert
	assert_array(ergebnisse).is_equal([&"ok"])
	assert_str(String(neu.start_ergebnis().fehler)).is_empty()
	assert_array(_messung_im_host(neu)).is_equal(m_a)
