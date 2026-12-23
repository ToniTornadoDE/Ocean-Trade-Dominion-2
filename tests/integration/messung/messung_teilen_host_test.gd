## Test-Messung Story 011, AC-3 und AC-24 (GDD `test-messung.md` Regeln 2 und 12): „Messung teilen“ vom Menü bis zur
## Tippfläche. Echte Hauptszene mit Fake-Adapter, Fake-Uhr und fester Plattform.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const SCHEIBEN_SCHRITT_US: int = 1000
const MAX_SCHRITTE: int = 14
const NAME: String = "Nordsee Linie"

var _fake: FakeAdapter
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _feste: FestePlattform


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_feste = FestePlattform.new()


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _aufbauen(messung_aktiv: bool) -> Host:
	_fake = FakeAdapter.new()
	_fake.ist_app = true
	var fake: FakeAdapter = _fake
	var feste: FestePlattform = _feste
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
		e.plattform = feste
		if not messung_aktiv:
			for feld: StringName in [&"vorgaben_roh", &"stellschrauben_roh"]:
				e.set(feld, String(e.get(feld)).replace("\"messung_aktiv\": \"1\"", "\"messung_aktiv\": \"0\""))
		e.adapter_fabrik = func() -> SpeicherAdapter: return fake
	add_child(host)
	await get_tree().process_frame
	auto_free(host)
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


func _menue_oeffnen(host: Host) -> MenueSpielstand:
	# Nach der Gründung steht der erste Schritt des Einstiegs und sperrt die Eingabe.
	_o(host).einstieg_schritt(false)
	_o(host).call("_kontor_oeffnen")
	_o(host).spielstand_aus_kontor()
	await get_tree().process_frame
	return _o(host).menue_spielstand()


func _teilen_oeffnen(host: Host) -> void:
	(await _menue_oeffnen(host)).knopf(&"messung_teilen").pressed.emit()
	await get_tree().process_frame


# Text eines Eintrags ohne Leerraum: Der Umbruch hängt an der Breite des Testfensters.
func _eintrag_text(host: Host, knoten: String) -> String:
	return _knopf(host, knoten).text.replace("\n", "").replace(" ", "")


func _inhalt(host: Host, kennung: int) -> String:
	return (_o(host).spielstand_inhalt.call(kennung) as PackedByteArray).get_string_from_utf8()


func test_ac3_ohne_messung_aktiv_fehlt_der_eintrag_im_menue() -> void:
	var host: Host = await _aufbauen(false)

	var menue: MenueSpielstand = await _menue_oeffnen(host)

	assert_array(menue.eintraege()).contains_exactly([&"exportieren", &"importieren", &"neue_welt"])


func test_ac3_mit_messung_aktiv_steht_der_eintrag_vor_neue_welt() -> void:
	var host: Host = await _aufbauen(true)

	var menue: MenueSpielstand = await _menue_oeffnen(host)

	assert_array(menue.eintraege()).contains_exactly(
			[&"exportieren", &"importieren", &"messung_teilen", &"neue_welt"])


# AC-24: gültiges JSON mit `fmt` 1 aus der laufenden Messung, ohne Spielstand; Text und Datei sind gleich
func test_ac24_beide_tippflaechen_tragen_den_lwme_text() -> void:
	var host: Host = await _aufbauen(true)

	await _teilen_oeffnen(host)

	assert_that(_o(host).offene_oberflaeche()).is_equal(EoSpielstandSheets.MESSUNG)
	var text: String = _inhalt(host, PlattformPort.TIPPFLAECHE_MESSUNG_TEXT)
	var d: Variant = JSON.parse_string(text)
	assert_bool(d is Dictionary).is_true()
	if not (d is Dictionary):
		return
	assert_int(int(d["fmt"])).is_equal(1)
	assert_int((d["besuche"] as Array).size()).is_equal(1)
	assert_int(int(d["erzeugt"][0])).is_equal(UHR_START_S)
	assert_bool((d as Dictionary).has("log") or (d as Dictionary).has("verwaltung")).is_false()
	var stand: MessungStand = host.start_ergebnis().messung.quelle().stand()
	assert_str(text).is_equal(LwmeText.bauen(stand, UHR_START_S, int(d["erzeugt"][1]), int(d["test_tage"])))
	assert_int(int(d["test_tage"])).is_equal(host.start_ergebnis().befund.messung_einstellungen.test_tage)
	assert_str(_inhalt(host, PlattformPort.TIPPFLAECHE_MESSUNG_DATEI)).is_equal(text)
	assert_str(_eintrag_text(host, "Datei")).ends_with(LwmeText.dateiname(UHR_START_S, int(d["erzeugt"][1])))


# Der Text bleibt, wie die Vorschau ihn zeigt, auch wenn die Messung weiterschreibt
func test_der_inhalt_ist_der_stand_beim_oeffnen() -> void:
	var host: Host = await _aufbauen(true)
	await _teilen_oeffnen(host)
	var vorher: String = _inhalt(host, PlattformPort.TIPPFLAECHE_MESSUNG_TEXT)

	host.start_ergebnis().messung.quelle().aendern(func(s: MessungStand) -> void: s.besuche_verworfen += 1)
	assert_int(host.start_ergebnis().messung.quelle().stand().besuche_verworfen).is_equal(1)

	assert_str(_inhalt(host, PlattformPort.TIPPFLAECHE_MESSUNG_TEXT)).is_equal(vorher)


func test_das_ergebnis_des_tipps_steht_am_eintrag() -> void:
	var host: Host = await _aufbauen(true)
	await _teilen_oeffnen(host)

	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_MESSUNG_TEXT, PlattformPort.TIPP_ABGEBROCHEN)
	assert_str(_eintrag_text(host, "Text")).contains("indieZwischenablage")
	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_MESSUNG_TEXT, PlattformPort.TIPP_OK)
	assert_str(_eintrag_text(host, "Text")).ends_with("Kopiert")
	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_MESSUNG_DATEI, PlattformPort.TIPP_OK)
	assert_str(_eintrag_text(host, "Datei")).ends_with("GesichertalsDatei")
	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_MESSUNG_DATEI, PlattformPort.TIPP_GESCHEITERT)
	assert_bool(_knopf(host, "Datei").has_node("Kerbe")).is_false()
