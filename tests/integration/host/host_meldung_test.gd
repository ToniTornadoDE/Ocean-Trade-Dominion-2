## Meldebildschirm nach „Laden gescheitert“, L4 bis L7, vom Ladeergebnis bis zum Knopf (einstieg/011; GDD Einstieg Regel 2;
## GDD Spielstand Regeln 11 und 15; UX-Spec `einstieg.md`, EI-UX-AC-23, -24, -27). Echte Hauptszene mit Fake-Adapter und
## Fake-Uhr; Tipps laufen über die Knöpfe der Sheets.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const SCHEIBEN_SCHRITT_US: int = 1000
const NAME: String = "Nordsee Linie"
const BILD: Vector2i = Vector2i(390, 844)
const SAFE_O: float = 47.0
const SAFE_U: float = 34.0

var _fake: FakeAdapter
var _feste: FestePlattform
var _uhr_us: int = 0
var _neu_geladen: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_neu_geladen = 0
	_fake = FakeAdapter.new()
	_fake.ist_app = true
	_feste = FestePlattform.new(PlattformLage.new({&"safe_o": SAFE_O, &"safe_u": SAFE_U,
			&"reduzierte_bewegung_system": true}))


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _starten(plaetze: Array[PackedByteArray], regeldaten_kaputt: bool = false) -> Host:
	for i: int in plaetze.size():
		_fake.schreiben(5000 + i, AdapterFormat.STORE_PLAETZE, ["A", "B"][i].to_utf8_buffer(), plaetze[i], 0)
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
		e.plattform = _feste
		e.neu_laden = func() -> void: _neu_geladen += 1
		e.adapter_fabrik = func() -> SpeicherAdapter: return _fake
		if regeldaten_kaputt:
			e.regeldaten_roh = "{}"
	# Eigenes Bild in Gerätegröße, damit die Lage der Sheets prüfbar ist.
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = BILD
	add_child(bild)
	bild.add_child(host)
	await _bilder(3)
	return host


func _bilder(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func _platz(aendern: Callable = Callable()) -> PackedByteArray:
	var abschnitte: Dictionary = StFixture.abschnitte_mit_kern()
	if aendern.is_valid():
		aendern.call(abschnitte)
	return PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr()).bytes


func _platz_l4() -> PackedByteArray:
	return _platz(func(a: Dictionary) -> void:
		a["identitaet"] = PlatzFormat.Abschnitt.new(99, {"name": "Nordlicht", "hausfarbe": "minze", "heimathafen": 1}))


# Ein Platz mit Zustand, aber ohne Abschnitt `kern`: Die Migration scheitert.
func _platz_l5() -> PackedByteArray:
	return PlatzFormat.bauen(StFixture.kopf(), {"identitaet": PlatzFormat.Abschnitt.new(1,
			{"name": "Nordlicht", "hausfarbe": "minze", "heimathafen": 1})}, StFixture.uhr()).bytes


# Ein Platz mit neuerer Formatversion: das erste Kopffeld hinter der Kennung.
func _platz_neueres_format() -> PackedByteArray:
	var bytes: PackedByteArray = _platz()
	bytes.encode_s64(4, PlatzFormat.FORMAT_VERSION + 1)
	return bytes


func _platz_ungueltig() -> PackedByteArray:
	var bytes: PackedByteArray = _platz()
	bytes[0] = 0x58
	return bytes


func _bytes_der_plaetze() -> Array[PackedByteArray]:
	var liste: Array[PackedByteArray] = []
	for n: String in ["A", "B"]:
		liste.append(_fake.wert_lesen(AdapterFormat.STORE_PLAETZE, n.to_utf8_buffer()))
	return liste


func _zugriffe(art: StringName) -> int:
	var n: int = 0
	for p: FakeAdapter.ProtokollEintrag in _fake.protokoll():
		if p.art == art:
			n += 1
	return n


func _text(m: HostMeldung, knoten: String) -> String:
	return (m.schirm().find_child(knoten, true, false) as Label).text


func _pruefe_meldung(m: HostMeldung, grund: String, knoepfe: Array[StringName]) -> void:
	assert_object(m).is_not_null()
	assert_bool(m.is_visible_in_tree()).is_true()
	assert_str(_text(m, "Titel")).is_equal("Laden gescheitert")
	assert_str(_text(m, "GrundZeile")).is_equal(grund)
	assert_array(m.schirm().knoepfe()).contains_exactly_in_any_order(knoepfe)


func _knopf_im_export(m: HostMeldung, knoten: String) -> Button:
	return m.export_inhalt().find_child(knoten, true, false) as Button


func test_l4_zeigt_bitte_aktualisieren_mit_export_neuer_welt_und_neu_laden() -> void:
	var host: Host = await _starten([_platz_l4()])

	assert_str(host.start_ergebnis().einstieg.wahl().code).is_equal(&"L4")
	_pruefe_meldung(host.start_ergebnis().meldung_schirm, "Bitte aktualisieren.", [&"export", &"neu_laden", &"neue_welt"])


func test_l4_export_ist_ein_echter_export_und_zurueck_fuehrt_zur_meldung() -> void:
	var host: Host = await _starten([_platz_l4()])
	var m: HostMeldung = host.start_ergebnis().meldung_schirm
	var vorher: Array[PackedByteArray] = _bytes_der_plaetze()
	var geschrieben: int = _zugriffe(&"schreiben")

	m.schirm().knopf(&"export").pressed.emit()
	await _bilder(2)

	assert_object(_knopf_im_export(m, "Text")).is_not_null()
	assert_bool(m.schirm().sheet().visible).is_false()
	_knopf_im_export(m, "Zurueck").pressed.emit()
	await _bilder(2)
	assert_object(m.export_inhalt()).is_null()
	assert_bool(m.schirm().sheet().is_visible_in_tree()).is_true()
	assert_array(_bytes_der_plaetze()).is_equal(vorher)
	assert_int(_zugriffe(&"schreiben")).is_equal(geschrieben)


func test_l4_tippflaeche_traegt_den_block_und_meldet_das_ergebnis() -> void:
	var host: Host = await _starten([_platz_l4()])
	var m: HostMeldung = host.start_ergebnis().meldung_schirm
	m.schirm().knopf(&"export").pressed.emit()
	await _bilder(2)

	var flaechen: Dictionary = _feste.tippflaechen()
	assert_bool(flaechen.has(PlattformPort.TIPPFLAECHE_EXPORT_DATEI)).is_true()
	_feste.tippflaeche_ergebnis.emit(PlattformPort.TIPPFLAECHE_EXPORT_DATEI, PlattformPort.TIPP_OK, PackedByteArray())
	await _bilder(1)

	assert_str(_knopf_im_export(m, "Datei").text).contains("Gesichert als Datei")


func test_export_sheet_hat_die_volle_breite_und_steht_unten() -> void:
	var host: Host = await _starten([_platz_l4()])
	var m: HostMeldung = host.start_ergebnis().meldung_schirm
	m.schirm().knopf(&"export").pressed.emit()
	await _bilder(3)

	var lage: Rect2 = (m.export_inhalt().get_parent() as Control).get_global_rect()
	assert_vector(lage.end).is_equal(Vector2(BILD))
	assert_float(lage.size.x).is_equal(float(BILD.x))
	assert_float(lage.size.y).is_between(240.0, 500.0)
	assert_float(_knopf_im_export(m, "Text").get_global_rect().end.y).is_less_equal(BILD.y - SAFE_U)


func test_l4_systemgeste_schliesst_den_export_aber_nie_die_meldung() -> void:
	var host: Host = await _starten([_platz_l4()])
	var m: HostMeldung = host.start_ergebnis().meldung_schirm
	m.schirm().knopf(&"export").pressed.emit()
	await _bilder(1)

	_feste.zurueck_geste.emit()
	assert_object(m.export_inhalt()).is_null()
	_feste.zurueck_geste.emit()
	assert_bool(m.schirm().sheet().is_visible_in_tree()).is_true()


func test_l4_durch_neuere_formatversion_bietet_nur_den_rohexport() -> void:
	var host: Host = await _starten([_platz_neueres_format()])
	var m: HostMeldung = host.start_ergebnis().meldung_schirm

	assert_str(host.start_ergebnis().einstieg.wahl().code).is_equal(&"L4")
	m.schirm().knopf(&"export").pressed.emit()
	await _bilder(1)

	assert_object(_knopf_im_export(m, "Text")).is_null()
	assert_str(_knopf_im_export(m, "Datei").text).contains("Rohexport")


func test_l5_zeigt_migration_gescheitert_mit_export_neuer_welt_und_neu_laden() -> void:
	var host: Host = await _starten([_platz_l5()])

	assert_str(host.start_ergebnis().einstieg.wahl().code).is_equal(&"L5")
	_pruefe_meldung(host.start_ergebnis().meldung_schirm, "Migration gescheitert.",
			[&"export", &"neu_laden", &"neue_welt"])


func test_l6_zeigt_rohexport_und_oeffnet_ihn_ohne_zu_schreiben() -> void:
	var host: Host = await _starten([_platz_ungueltig(), _platz_ungueltig()])
	var m: HostMeldung = host.start_ergebnis().meldung_schirm
	var vorher: Array[PackedByteArray] = _bytes_der_plaetze()

	_pruefe_meldung(m, "Beide Spielstandplätze ungültig.", [&"rohexport", &"neu_laden", &"neue_welt"])
	m.schirm().knopf(&"rohexport").pressed.emit()
	await _bilder(1)

	assert_str(_knopf_im_export(m, "Datei").text).contains("Rohexport")
	assert_array(_bytes_der_plaetze()).is_equal(vorher)


func test_neue_welt_abbrechen_im_blatt_und_im_streifen_laesst_die_plaetze_und_kehrt_zur_meldung_zurueck() -> void:
	var host: Host = await _starten([_platz_ungueltig(), _platz_ungueltig()])
	var e: Host.Ergebnis = host.start_ergebnis()
	var m: HostMeldung = e.meldung_schirm
	var vorher: Array[PackedByteArray] = _bytes_der_plaetze()
	var beansprucht: int = _zugriffe(&"beanspruchen")

	m.schirm().knopf(&"neue_welt").pressed.emit()
	await _bilder(2)
	assert_bool(m.visible).is_false()
	assert_object(e.gruendungsblatt).is_not_null()
	e.gruendungsblatt.namensfeld().text = NAME
	e.gruendungsblatt.namensfeld().text_changed.emit(NAME)
	e.gruendungsblatt.gruenden_tippen()
	await _bilder(2)
	# Der Streifen steht in der Oberfläche, die Meldung darf ihn nicht decken.
	assert_bool(m.visible).is_false()
	assert_array(_bytes_der_plaetze()).is_equal(vorher)
	for k: Node in e.oberflaeche.oberflaeche.find_children("Abbrechen", "Button", true, false):
		if (k as Button).is_visible_in_tree():
			(k as Button).pressed.emit()
	await _bilder(2)
	e.gruendungsblatt.abbrechen_getippt.emit()
	await _bilder(2)

	assert_bool(m.is_visible_in_tree()).is_true()
	assert_array(m.schirm().knoepfe()).contains([&"neue_welt"])
	assert_array(_bytes_der_plaetze()).is_equal(vorher)
	assert_int(_zugriffe(&"beanspruchen")).is_equal(beansprucht)


func test_neu_laden_laedt_die_seite_neu() -> void:
	var host: Host = await _starten([_platz_l4()])

	host.start_ergebnis().meldung_schirm.schirm().knopf(&"neu_laden").pressed.emit()

	assert_int(_neu_geladen).is_equal(1)


func test_l7_mit_kaputten_regeldaten_zeigt_die_meldung_und_exportiert_ohne_generation_und_schreiben() -> void:
	var vorher: PackedByteArray = _platz()
	var host: Host = await _starten([vorher], true)
	var m: HostMeldung = host.start_ergebnis().meldung_schirm

	assert_object(host.start_ergebnis().kern).is_null()
	_pruefe_meldung(m, "Spieldaten beschädigt.", [&"export", &"neu_laden"])
	assert_str("%s %s" % [_text(m, "GrundZeile"), _text(m, "Satz")]).is_equal(Host.MELDUNG_DATEN_BESCHAEDIGT)
	m.schirm().knopf(&"export").pressed.emit()
	await _bilder(1)
	assert_object(_knopf_im_export(m, "Text")).is_not_null()
	_knopf_im_export(m, "Zurueck").pressed.emit()
	m.schirm().knopf(&"neu_laden").pressed.emit()

	assert_int(_neu_geladen).is_equal(1)
	assert_int(_zugriffe(&"beanspruchen")).is_equal(0)
	# Nur das Anlegen des Platzes durch den Test selbst.
	assert_int(_zugriffe(&"schreiben")).is_equal(1)
	assert_array(_bytes_der_plaetze()[0]).is_equal(vorher)


func test_l7_ohne_spielstand_bietet_keinen_export() -> void:
	var host: Host = await _starten([], true)

	_pruefe_meldung(host.start_ergebnis().meldung_schirm, "Spieldaten beschädigt.", [&"neu_laden"])


func test_band_probe_im_browser_steht_im_tab_ueber_der_meldung_und_ein_tipp_wirkt_nicht() -> void:
	_fake.ist_app = false
	var host: Host = await _starten([_platz_l4()])
	var m: HostMeldung = host.start_ergebnis().meldung_schirm

	assert_bool(m.band().is_visible_in_tree()).is_true()
	assert_float(m.band().position.y).is_equal(SAFE_O)
	m.band().pressed.emit()
	await _bilder(1)
	assert_bool(host.start_ergebnis().oberflaeche.oberflaeche.offene_oberflaeche() == Oberflaeche.KEINE).is_true()
	assert_bool(m.schirm().sheet().is_visible_in_tree()).is_true()


func test_in_der_app_steht_kein_band_und_ohne_fehler_keine_meldung() -> void:
	var host: Host = await _starten([_platz_l4()])
	assert_bool(host.start_ergebnis().meldung_schirm.band().visible).is_false()
	_fake = FakeAdapter.new()
	_fake.ist_app = true

	var leer: Host = await _starten([])

	assert_bool(leer.start_ergebnis().meldung_schirm.visible).is_false()
