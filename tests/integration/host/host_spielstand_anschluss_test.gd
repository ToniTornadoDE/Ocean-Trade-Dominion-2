## Export, Import und „Neue Welt“ vom Knopf bis in den Speicher (GDD Spielstand Regeln 1, 15 bis 17; Reederei-Identität
## Regel 7, AC-13; EO Regel 7; Stories spielstand/050 und entscheidungs-oberflaeche/021). Echte Hauptszene mit Fake-Adapter
## und Fake-Uhr; Tipps laufen über die Knöpfe der Sheets und das echte Gründungsblatt.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const SCHEIBEN_SCHRITT_US: int = 1000
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 14
const NAME: String = "Nordsee Linie"
const NEUER_NAME: String = "Andere Linie"

var _fake: FakeAdapter
var _uhr_us: int = 0
var _neu_geladen: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_neu_geladen = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _aufbauen(gruenden: bool = true, plaetze: Array[PackedByteArray] = []) -> Host:
	_fake = FakeAdapter.new()
	_fake.ist_app = true
	for i: int in plaetze.size():
		_fake.schreiben(5000 + i, AdapterFormat.STORE_PLAETZE, ["A", "B"][i].to_utf8_buffer(), plaetze[i], 0)
	var fake: FakeAdapter = _fake
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return UHR_START_S
		e.scheiben_zeit = func() -> int:
			_uhr_us += SCHEIBEN_SCHRITT_US
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.neu_laden = func() -> void: _neu_geladen += 1
		e.adapter_fabrik = func() -> SpeicherAdapter: return fake
	add_child(host)
	await get_tree().process_frame
	auto_free(host)
	if gruenden:
		await _gruenden(host)
	return host


func _gruenden(host: Host) -> void:
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	assert_bool(host.gruendung_bestaetigen(NAME, &"blau", 3)).is_true()
	await _bis_karte(host)


func _bis_karte(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame
		await get_tree().process_frame
		if host.start_ergebnis().einstieg.bildschirm() == Verteilung.Bildschirm.KARTE:
			break
	assert_int(host.start_ergebnis().einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)


func _o(host: Host) -> Oberflaeche:
	return host.start_ergebnis().oberflaeche.oberflaeche


## Sichtbarer Knopf mit dem Knotennamen [param knoten], sonst `null`.
func _knopf(host: Host, knoten: String) -> Button:
	for k: Node in _o(host).find_children(knoten, "Button", true, false):
		if (k as Button).is_visible_in_tree():
			return k as Button
	return null


func _plaetze() -> Array[PackedByteArray]:
	var liste: Array[PackedByteArray] = []
	for n: String in ["A", "B"]:
		liste.append(_fake.wert_lesen(AdapterFormat.STORE_PLAETZE, n.to_utf8_buffer()))
	return liste


func _nummern() -> Array[int]:
	var liste: Array[int] = []
	for bytes: PackedByteArray in _plaetze():
		liste.append(LadePipeline.platz_pruefen(&"A", bytes).sicherungsnummer)
	return liste


func _neue_welt_bis_streifen(host: Host) -> void:
	_o(host).spielstand_bestaetigung_gewuenscht.emit(SpielstandLesesicht.EINTRAG_NEUE_WELT)
	await get_tree().process_frame
	var blatt: Gruendungsblatt = host.start_ergebnis().gruendungsblatt
	assert_object(blatt).is_not_null()
	blatt.namensfeld().text = NEUER_NAME
	blatt.namensfeld().text_changed.emit(NEUER_NAME)
	blatt.gruenden_tippen()
	await get_tree().process_frame


func test_exportieren_zeigt_den_stand_der_laufenden_welt() -> void:
	var host: Host = await _aufbauen()

	_o(host).spielstand_eintrag_gewaehlt.emit(SpielstandLesesicht.EINTRAG_EXPORTIEREN)
	await get_tree().process_frame

	assert_object(_knopf(host, "Datei")).is_not_null()
	assert_str(_knopf(host, "Datei").text).not_contains("Rohexport")


func test_neue_welt_abbrechen_im_streifen_aendert_nichts_und_bringt_das_blatt_zurueck() -> void:
	var host: Host = await _aufbauen()
	var vorher: Array[PackedByteArray] = _plaetze()

	await _neue_welt_bis_streifen(host)
	var blatt: Gruendungsblatt = host.start_ergebnis().gruendungsblatt
	assert_bool(blatt.visible).is_false()
	_knopf(host, "Abbrechen").pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame

	assert_array(_plaetze()).is_equal(vorher)
	assert_bool(blatt.visible).is_true()
	assert_str(blatt.namensfeld().text).is_equal(NEUER_NAME)
	assert_bool(blatt.gruenden_knopf().disabled).is_false()
	assert_object(host.get("_gruendung_vorgemerkt")).is_null()


func test_neue_welt_bestaetigt_ersetzt_die_welt_und_zaehlt_die_nummern_weiter() -> void:
	var host: Host = await _aufbauen()
	var hoechste: int = _nummern().max()

	await _neue_welt_bis_streifen(host)
	assert_int(_nummern().max()).is_equal(hoechste)
	_knopf(host, "Ausfuehren").pressed.emit()
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame

	assert_int(_nummern().min()).is_greater(hoechste)


func test_import_schreibt_erst_nach_ersetzen_und_laedt_neu() -> void:
	var quelle: Host = await _aufbauen()
	var text: String = quelle.start_ergebnis().spielstand_ablauf.export_text()
	remove_child(quelle)
	var host: Host = await _aufbauen()
	var vorher: Array[PackedByteArray] = _plaetze()

	_o(host).spielstand_import_text_geprueft.emit(text)
	await get_tree().process_frame
	assert_object(_knopf(host, "Ausfuehren")).is_not_null()
	assert_array(_plaetze()).is_equal(vorher)
	assert_int(_neu_geladen).is_equal(0)
	_knopf(host, "Ausfuehren").pressed.emit()
	await get_tree().process_frame

	assert_array(_plaetze()).is_not_equal(vorher)
	assert_int(_neu_geladen).is_equal(1)


func test_import_abbrechen_aendert_nichts() -> void:
	var quelle: Host = await _aufbauen()
	var text: String = quelle.start_ergebnis().spielstand_ablauf.export_text()
	remove_child(quelle)
	var host: Host = await _aufbauen()
	var vorher: Array[PackedByteArray] = _plaetze()

	_o(host).spielstand_import_text_geprueft.emit(text)
	await get_tree().process_frame
	_knopf(host, "Abbrechen").pressed.emit()
	await get_tree().process_frame
	_o(host).spielstand_ersetzen_bestaetigt.emit()
	await get_tree().process_frame

	assert_array(_plaetze()).is_equal(vorher)
	assert_int(_neu_geladen).is_equal(0)


# Zwei beschädigte Plätze: Auch hier ersetzt „Neue Welt“ erst nach dem Streifen (Reederei-Identität Regel 7).
func test_laden_gescheitert_schreibt_erst_nach_dem_streifen() -> void:
	var kaputt: PackedByteArray = PlatzFormat.bauen(StFixture.kopf(), StFixture.abschnitte_mit_kern(), StFixture.uhr()).bytes
	kaputt[0] = 0x58
	var host: Host = await _aufbauen(false, [kaputt, kaputt])
	var vorher: Array[PackedByteArray] = _plaetze()
	assert_bool(host.start_ergebnis().einstieg.neue_welt_waehlen()).is_true()
	await get_tree().process_frame
	var blatt: Gruendungsblatt = host.start_ergebnis().gruendungsblatt
	blatt.namensfeld().text = NEUER_NAME
	blatt.namensfeld().text_changed.emit(NEUER_NAME)

	blatt.gruenden_tippen()
	await get_tree().process_frame
	assert_array(_plaetze()).is_equal(vorher)
	assert_object(_knopf(host, "Ausfuehren")).is_not_null()
	_knopf(host, "Ausfuehren").pressed.emit()
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame

	assert_int(_nummern().min()).is_greater(SicherungRegeln.UNGUELTIG)
