## Prüft, dass ein Import die Identität ohne Gründungsblatt übernimmt (Reederei-Identität Story 012, TR-identitaet-002;
## GDD Regel 2, Edge Case „importierte Welt mit anderer Identität“, AC-14, AC-21; ADR-0002 §13 und §18, ADR-0005 §2, §3).
##
## Weg des Produkts: Die Prüfung läuft über [method SpielstandExport.importieren_pruefen] mit der Modul-Sicht
## [HostLaden.ModulAbschnitt] auf die Module eines echten Kerns (wie `Host._module_des_kerns`). [SpielstandErsetzen]
## schreibt gegen den [FakeAdapter], den der Host als Speicher bekommt, und gegen den [Spielstand] des Hosts. Das
## Neuladen ist ein zweiter Start der Hauptszene `host.tscn` über demselben Adapter: [HostLaden.laden_starten], die echte
## [LadePipeline] mit dem echten [RegeldatenPruefer], die Übernahme des [LadeStand] durch den Kern und die Module des
## Kerns. Die Lesesicht liest [method IdentitaetApi.identitaet_lesen] vom echten [Identitaet]-Modul des Kerns, mit
## Hex-Wert aus `hausfarben.json`. Für AC-2 zählt der Zustand des [Einstieg] (kein Bildschirm `GRUENDUNGSBLATT`), nicht
## eine Szene; er ist mit dem Ladeergebnis in der App und im Tab belegt. Der Test legt ein eigenes [Einstieg] an und
## gibt ihm den Code des [signal SpeicherPort.geladen]; die Verdrahtung Host zu Einstieg gehört einstieg/002.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const HEX_HIMMEL: String = "#58B0F0"

var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _codes: Array[StringName] = []


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0
	_codes = []


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


## Startet die Hauptszene mit [param adapter] als Speicher; sammelt die Ladecodes in [member _codes].
func _host_starten(adapter: FakeAdapter) -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return 1_700_000_000
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return adapter
		e.speicher.geladen.connect(func(le: LadeErgebnis) -> void: _codes.append(le.code))
	add_child(host)
	return auto_free(host)


## Die Lesesicht der Identität vom Modul des Kerns im Host.
func _sicht(host: Host) -> IdentitaetLesesicht:
	for system: Fachsystem in host.start_ergebnis().kern.module_in_ordnung():
		if system is Identitaet:
			return (system as Identitaet).api().identitaet_lesen()
	fail("Identität fehlt im Kern")
	return null


## Ein Kern wie der Spielstart, gegründet; Quelle der Abschnitte und der Module für Platz und Import.
func _aufbau() -> EchterKernAufbau:
	var aufbau: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(aufbau.startfehler).is_empty()
	assert_bool(aufbau.gruenden()).is_true()
	return aufbau


## Der Platz der Welt des Aufbaus, aber mit dem Abschnitt `identitaet` aus [param identitaet] (Name, Hausfarbe, Hafen).
func _platz(aufbau: EchterKernAufbau, identitaet: Array, uhr_s: int) -> PackedByteArray:
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in aufbau.kern.abschnitte_schreiben(true):
		abschnitte[String(schreiber.schluessel)] = PlatzFormat.Abschnitt.new(schreiber.version, schreiber.werte())
	abschnitte["einstieg"] = PlatzFormat.Abschnitt.new(1, {"teil1_fertig": 1, "teil2_fertig": 0})
	abschnitte[String(Identitaet.SCHLUESSEL)] = PlatzFormat.Abschnitt.new(Identitaet.VERSION, identitaet)
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = aufbau.befund.regeln.version()
	kopf.generation = 1
	kopf.sicherungsnummer = 1
	return PlatzFormat.bauen(kopf, abschnitte, FakeUhr.new(uhr_s)).bytes


## Die Prüfung des Imports „Südwind“/`himmel` gegen den Stand von [param lokal] mit den Modulen des Kerns.
func _import_pruefen(aufbau: EchterKernAufbau, lokal: SpielstandExport) -> ImportPruefung:
	var quelle: SpielstandExport = SpielstandExport.new()
	quelle.platz_merken(&"A", _platz(aufbau, ["Südwind", "himmel", 1], 1797163200), 0)
	var systeme: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in aufbau.kern.module_in_ordnung():
		systeme.append(HostLaden.ModulAbschnitt.new(modul))
	var quellen: Dictionary = {&"einstieg": EinstiegFortschritt.new()}
	return lokal.importieren_pruefen(quelle.exportieren(), systeme, quellen)


## Ersetzt den Stand von [param host] durch [param pruefung]; liefert die Zahl der Neuladeanforderungen.
func _ersetzen(host: Host, pruefung: ImportPruefung, nummer_a: int) -> int:
	var angefordert: Array[int] = [0]
	var ergebnisse: Array[StringName] = []
	var e: Host.Ergebnis = host.start_ergebnis()
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(e.spielstand, e.adapter, nummer_a)
	ersetzen.ersetzt.connect(func(_id: int, ergebnis: StringName) -> void: ergebnisse.append(ergebnis))
	ersetzen.neu_laden_angefordert.connect(func() -> void: angefordert[0] += 1)
	assert_int(ersetzen.ersetzen(pruefung)).is_greater(0)
	assert_array(ergebnisse).is_equal([&"ok"])
	return angefordert[0]


## Der Einstieg nach dem Ladecode [param code], in der App oder im Tab.
func _einstieg(code: StringName, ist_app: bool) -> Einstieg:
	var einstieg: Einstieg = Einstieg.new()
	einstieg.ist_app = ist_app
	einstieg.auf_ladeergebnis(code)
	return einstieg


## AC-1 (GDD AC-14): Der bestätigte Import ersetzt Nordlicht; die Lesesicht liefert Südwind und den Hex-Wert.
func test_ac1_import_ersetzt_die_lokale_identitaet_und_liefert_den_hex_wert() -> void:
	# Arrange: die lokale Welt „Nordlicht“ liegt im Speicher und wird vom Host geladen
	var aufbau: EchterKernAufbau = _aufbau()
	var adapter: FakeAdapter = FakeAdapter.new()
	var lokal_bytes: PackedByteArray = _platz(aufbau, ["Nordlicht", "violett", 2], 1797000000)
	adapter.schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), lokal_bytes, 0)
	var lokal: SpielstandExport = SpielstandExport.new()
	lokal.platz_merken(&"A", lokal_bytes, 0)
	var host: Host = _host_starten(adapter)
	assert_str(String(host.start_ergebnis().fehler)).is_empty()
	assert_array(_codes).is_equal([&"L1"])
	assert_str(_sicht(host).name).is_equal("Nordlicht")
	var pruefung: ImportPruefung = _import_pruefen(aufbau, lokal)
	assert_bool(pruefung.ersetzen_erlaubt()).is_true()
	assert_bool(pruefung.export_zuerst_anbieten()).is_true()

	# Act: ersetzen, dann neu laden (zweiter Start über demselben Speicher)
	var angefordert: int = _ersetzen(host, pruefung, 1)
	host.queue_free()
	await get_tree().process_frame
	var neu: Host = _host_starten(adapter)

	# Assert
	assert_int(angefordert).is_equal(1)
	assert_array(_codes).is_equal([&"L1", &"L1"])
	var sicht: IdentitaetLesesicht = _sicht(neu)
	assert_str(sicht.name).is_equal("Südwind")
	assert_str(String(sicht.hausfarbe_schluessel)).is_equal("himmel")
	assert_str(sicht.hausfarbe_hex).is_equal(HEX_HIMMEL)
	assert_int(sicht.heimathafen).is_equal(1)


## AC-2 (GDD AC-21) in der App: leerer Speicher, gültiger Import: kein Gründungsblatt, Südwind mit Hex-Wert.
func test_ac2_import_bei_leerem_speicher_oeffnet_in_der_app_kein_gruendungsblatt() -> void:
	# Arrange: ohne Import wäre das Ergebnis L2 und in der App das Gründungsblatt
	var adapter: FakeAdapter = FakeAdapter.new()
	var host: Host = _host_starten(adapter)
	assert_array(_codes).is_equal([&"L2"])
	assert_int(_einstieg(_codes[0], true).bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
	var pruefung: ImportPruefung = _import_pruefen(_aufbau(), SpielstandExport.new())
	assert_bool(pruefung.ohne_rueckfrage()).is_true()

	# Act
	var angefordert: int = _ersetzen(host, pruefung, SicherungRegeln.UNGUELTIG)
	host.queue_free()
	await get_tree().process_frame
	var neu: Host = _host_starten(adapter)

	# Assert
	assert_int(angefordert).is_equal(1)
	assert_array(_codes).is_equal([&"L2", &"L1"])
	var einstieg: Einstieg = _einstieg(_codes[1], true)
	assert_bool(einstieg.ist_verteilt()).is_true()
	assert_int(einstieg.bildschirm()).is_not_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
	assert_int(einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	var sicht: IdentitaetLesesicht = _sicht(neu)
	assert_str(sicht.name).is_equal("Südwind")
	assert_str(sicht.hausfarbe_hex).is_equal(HEX_HIMMEL)


## AC-2 im Tab: derselbe Import ergibt L1 und die Karte; ohne Import wäre es L3 (Anleitung), nie das Gründungsblatt.
func test_ac2_import_bei_leerem_speicher_zeigt_im_tab_die_karte_statt_der_anleitung() -> void:
	# Arrange
	var adapter: FakeAdapter = FakeAdapter.new()
	var host: Host = _host_starten(adapter)
	assert_array(_codes).is_equal([&"L2"])
	assert_int(_einstieg(_codes[0], false).bildschirm()).is_equal(Verteilung.Bildschirm.ANLEITUNG)
	var pruefung: ImportPruefung = _import_pruefen(_aufbau(), SpielstandExport.new())

	# Act
	_ersetzen(host, pruefung, SicherungRegeln.UNGUELTIG)
	host.queue_free()
	await get_tree().process_frame
	var neu: Host = _host_starten(adapter)

	# Assert
	assert_array(_codes).is_equal([&"L2", &"L1"])
	var einstieg: Einstieg = _einstieg(_codes[1], false)
	assert_int(einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	assert_str(_sicht(neu).name).is_equal("Südwind")
