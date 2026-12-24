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
## Obergrenze der Bilder, in denen der Kern den Vorlauf nachholt.
const VORLAUF_BILDER: int = 200
const NAME: String = "Nordsee Linie"
const NEUER_NAME: String = "Andere Linie"

var _fake: FakeAdapter
var _uhr_us: int = 0
var _neu_geladen: int = 0
var _max_fps_vorher: int = 0
var _feste: FestePlattform


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_neu_geladen = 0
	_feste = FestePlattform.new()


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _aufbauen(gruenden: bool = true, plaetze: Array[PackedByteArray] = [], speicher: bool = true) -> Host:
	_fake = FakeAdapter.new() if speicher else FakeAdapter.ohne_datenbank()
	_fake.ist_app = true
	for i: int in plaetze.size():
		_fake.schreiben(5000 + i, AdapterFormat.STORE_PLAETZE, ["A", "B"][i].to_utf8_buffer(), plaetze[i], 0)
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
	await _bis_vorlauf_gesichert(host)


func _bis_karte(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame
		await get_tree().process_frame
		if host.start_ergebnis().einstieg.bildschirm() == Verteilung.Bildschirm.KARTE:
			break
	assert_int(host.start_ergebnis().einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)


# Der Kern holt den Vorlauf nach der Gründung nach und sichert an seinem Ende noch einmal (spielstand/055); erst danach
# stehen die Plätze still.
func _bis_vorlauf_gesichert(host: Host) -> void:
	var kern: Kern = host.start_ergebnis().kern
	for _i: int in VORLAUF_BILDER:
		if kern.zustand() == KernZustand.LIVE:
			break
		await get_tree().process_frame
	assert_str(String(kern.zustand())).is_equal(String(KernZustand.LIVE))
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame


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


# UX `spielstand.md`, „Wird angelegt“: Bis die neue Welt da ist, bleibt der Streifen mit dem Wartetext stehen, und Abbrechen,
# Karte und Systemgeste wirken nicht. Danach geht er von selbst.
func test_neue_welt_wartet_mit_wird_angelegt_bis_die_karte_der_neuen_welt_steht() -> void:
	var host: Host = await _aufbauen()
	await _neue_welt_bis_streifen(host)

	_knopf(host, "Ausfuehren").pressed.emit()

	assert_str(_knopf(host, "Ausfuehren").text).is_equal("Wird angelegt …")
	assert_bool(_o(host).eingabe_frei()).is_false()
	_o(host).zurueck()
	assert_that(_o(host).offene_oberflaeche()).is_equal(EoSpielstandSheets.NEUE_WELT)
	await _bis_karte(host)
	assert_that(_o(host).offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_bool(_o(host).eingabe_frei()).is_true()


func test_neue_welt_scheitert_schliesst_den_wartenden_streifen() -> void:
	var host: Host = await _aufbauen()
	await _neue_welt_bis_streifen(host)
	_knopf(host, "Ausfuehren").pressed.emit()

	host.start_ergebnis().einstieg.welt_angelegt(&"gescheitert")

	assert_that(_o(host).offene_oberflaeche()).is_equal(Oberflaeche.KEINE)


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


# AC-33: Der Host meldet dem Import-Weg den Fristablauf eines offenen Journal-Eintrags.
func test_fristablauf_des_journals_erreicht_den_import_weg() -> void:
	var host: Host = await _aufbauen()
	var ergebnis: Host.Ergebnis = host.start_ergebnis()

	assert_bool(ergebnis.kern.journal_frist_abgelaufen.is_connected(ergebnis.import.frist_abgelaufen)).is_true()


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


# --- Tippflächen des Plattform-Ports (ADR-0009 §13; web-plattform/010). Die Flächen legt die Oberfläche; hier meldet der
# Port ihre Ergebnisse, und der Host liefert den Inhalt.

func _export_oeffnen(host: Host) -> void:
	_o(host).spielstand_eintrag_gewaehlt.emit(SpielstandLesesicht.EINTRAG_EXPORTIEREN)
	await get_tree().process_frame


func _import_oeffnen(host: Host) -> void:
	_o(host).spielstand_eintrag_gewaehlt.emit(SpielstandLesesicht.EINTRAG_IMPORTIEREN)
	await get_tree().process_frame


func _export_ergebnis(host: Host) -> StringName:
	var o: Oberflaeche = _o(host)
	var sheets: EoSpielstandSheets = o.get("_spielstand")
	return sheets.stand((o.get("_stapel") as SheetStapel).oben()).ergebnis


func test_inhalt_der_tippflaechen_ist_der_stand_beim_oeffnen_des_exports() -> void:
	var host: Host = await _aufbauen()
	await _export_oeffnen(host)
	var ablauf: HostSpielstandAblauf = host.start_ergebnis().spielstand_ablauf
	var block: PackedByteArray = ablauf.export_block()
	var text: String = ablauf.export_text()

	_fake.schreiben(6000, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), PackedByteArray([1]), 0)
	host.start_ergebnis().merker.schreiben(6001, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), PackedByteArray([1]), 0)
	host.start_ergebnis().merker.schreiben(6002, AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer(), PackedByteArray([1]), 0)

	assert_array(_o(host).spielstand_inhalt.call(PlattformPort.TIPPFLAECHE_EXPORT_DATEI)).is_equal(block)
	assert_str((_o(host).spielstand_inhalt.call(PlattformPort.TIPPFLAECHE_EXPORT_TEXT) as PackedByteArray)
			.get_string_from_utf8()).is_equal(text)
	assert_array(_o(host).spielstand_inhalt.call(PlattformPort.TIPPFLAECHE_IMPORT_DATEI)).is_empty()


func test_ok_setzt_die_kerbe_am_getippten_eintrag() -> void:
	var host: Host = await _aufbauen()
	await _export_oeffnen(host)

	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_EXPORT_DATEI, PlattformPort.TIPP_OK)
	assert_that(_export_ergebnis(host)).is_equal(EoSpielstandSheets.ERGEBNIS_DATEI)
	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_EXPORT_TEXT, PlattformPort.TIPP_OK)
	assert_that(_export_ergebnis(host)).is_equal(EoSpielstandSheets.ERGEBNIS_TEXT)


func test_abgebrochen_aendert_nichts_und_gescheitert_wird_gemeldet() -> void:
	var host: Host = await _aufbauen()
	await _export_oeffnen(host)

	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_EXPORT_DATEI, PlattformPort.TIPP_ABGEBROCHEN)
	assert_that(_export_ergebnis(host)).is_equal(&"")
	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_EXPORT_DATEI, PlattformPort.TIPP_GESCHEITERT)
	assert_that(_export_ergebnis(host)).is_equal(EoSpielstandSheets.ERGEBNIS_GESCHEITERT)


func test_tipp_am_html_element_vorbei_meldet_nicht_geklappt() -> void:
	var host: Host = await _aufbauen()
	await _export_oeffnen(host)

	_knopf(host, "Datei").pressed.emit()
	await get_tree().process_frame

	assert_that(_export_ergebnis(host)).is_equal(EoSpielstandSheets.ERGEBNIS_GESCHEITERT)


# ADR-0009 §13: Fehlt die Tippfläche über „Datei wählen“, meldet auch der Import „nicht geklappt“.
func test_datei_waehlen_am_html_element_vorbei_meldet_nicht_geklappt() -> void:
	var host: Host = await _aufbauen()
	await _import_oeffnen(host)

	_knopf(host, "Datei").pressed.emit()
	await get_tree().process_frame

	var texte: Array = _o(host).find_children("Zeile*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_str("\n".join(PackedStringArray(texte))).contains("nicht geklappt")
	assert_that(_o(host).offene_oberflaeche()).is_equal(EoSpielstandSheets.IMPORT)


func test_gewaehlte_datei_fuehrt_zum_vergleich_und_schreibt_nichts() -> void:
	var quelle: Host = await _aufbauen()
	var block: PackedByteArray = quelle.start_ergebnis().spielstand_ablauf.export_block()
	remove_child(quelle)
	var host: Host = await _aufbauen()
	var vorher: Array[PackedByteArray] = _plaetze()
	await _import_oeffnen(host)

	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_IMPORT_DATEI, PlattformPort.TIPP_ABGEBROCHEN)
	assert_that(_o(host).offene_oberflaeche()).is_equal(EoSpielstandSheets.IMPORT)
	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_IMPORT_DATEI, PlattformPort.TIPP_OK, block)

	assert_that(_o(host).offene_oberflaeche()).is_equal(EoSpielstandSheets.VERGLEICH)
	assert_array(_plaetze()).is_equal(vorher)


func test_zu_grosse_oder_unlesbare_datei_nennt_den_grund_im_import() -> void:
	var host: Host = await _aufbauen()
	for ergebnis: StringName in [PlattformPort.TIPP_ZU_GROSS, PlattformPort.TIPP_GESCHEITERT]:
		await _import_oeffnen(host)
		_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_IMPORT_DATEI, ergebnis)
		var sheets: EoSpielstandSheets = _o(host).get("_spielstand")
		var stand: EoSpielstandSheets.Stand = sheets.stand((_o(host).get("_stapel") as SheetStapel).oben())
		assert_that(stand.art).is_equal(EoSpielstandSheets.IMPORT)
		assert_that(stand.grund).is_equal(&"datei_beschaedigt")


func test_spaete_datei_nach_dem_schliessen_oeffnet_nichts() -> void:
	var host: Host = await _aufbauen()
	var block: PackedByteArray = host.start_ergebnis().spielstand_ablauf.export_block()
	await _import_oeffnen(host)
	_o(host).spielstand_sheet_schliessen()

	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_IMPORT_DATEI, PlattformPort.TIPP_OK, block)

	assert_that(_o(host).offene_oberflaeche()).is_not_equal(EoSpielstandSheets.VERGLEICH)


# Der Zeitraffer liegt im Baum über der Oberfläche: Unter der Sperre bleiben Pille, Halbblatt und Logbuch verdeckt und still.
func _zeitraffer_verdeckt(host: Host) -> bool:
	var z: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	return not (z.streifen.visible or z.halbblatt.visible or z.logbuch.visible or z.takt.can_process() or z.eingabe.can_process())


# AC-40: Ein anderes Fenster hat die Generation übernommen; das nächste Schreiben scheitert.
func test_woanders_geoeffnet_zeigt_die_sperre_statt_des_laufs_und_laedt_neu() -> void:
	var host: Host = await _aufbauen()
	host.start_ergebnis().zeitraffer_anschluss.zustand().zustand_geaendert.emit(
			ZeitrafferZustand.Zustand.RUHE, ZeitrafferZustand.Zustand.LAUF)
	host.start_ergebnis().spielstand._ergebnis_vermerken(&"woanders_geoeffnet")
	await get_tree().process_frame
	await get_tree().process_frame

	var sperre: SpielstandSperre = _o(host).sperre_ueber_der_karte()
	assert_bool(sperre.is_visible_in_tree()).is_true()
	assert_bool(_zeitraffer_verdeckt(host)).is_true()
	sperre.knopf(&"neu_laden").pressed.emit()
	assert_int(_neu_geladen).is_equal(1)
	sperre.knopf(&"exportieren").pressed.emit()
	await get_tree().process_frame
	assert_str(_knopf(host, "Datei").text).not_contains("Rohexport")
	assert_bool(sperre.is_visible_in_tree()).is_true()


func test_sichern_haengt_im_kern_zeigt_die_sperre() -> void:
	var host: Host = await _aufbauen()
	assert_bool(host.start_ergebnis().kern.zustandsmaschine().sichern_haengt()).is_true()
	await get_tree().process_frame
	await get_tree().process_frame

	assert_bool(_o(host).sperre_ueber_der_karte().is_visible_in_tree()).is_true()
	assert_bool(_zeitraffer_verdeckt(host)).is_true()


# --- Link „Spielstand importieren“ auf dem Gründungsblatt (GDD Einstieg, Edge Case Umzug, AC-14; UX EI-UX-AC-4, -18) ---

func test_import_link_abbrechen_bringt_das_blatt_mit_eingaben_zurueck() -> void:
	var host: Host = await _aufbauen(false)
	await get_tree().process_frame
	var blatt: Gruendungsblatt = host.start_ergebnis().gruendungsblatt
	blatt.namensfeld().text = NEUER_NAME
	blatt.namensfeld().text_changed.emit(NEUER_NAME)
	assert_str(blatt.import_link().link_text()).is_equal("Spielstand importieren")
	assert_bool(blatt.import_link().disabled).is_false()

	blatt.import_link().pressed.emit()
	await get_tree().process_frame
	assert_bool(blatt.visible).is_false()
	assert_that(_o(host).offene_oberflaeche()).is_equal(EoSpielstandSheets.IMPORT)
	_o(host).abbruch_geste()
	await get_tree().process_frame

	assert_bool(blatt.visible).is_true()
	assert_bool(host.start_ergebnis().gruendungsblatt_abdeckung.visible).is_true()
	assert_str(blatt.namensfeld().text).is_equal(NEUER_NAME)
	assert_int(_neu_geladen).is_equal(0)


func test_import_link_gueltiger_stand_schreibt_bei_leerem_speicher_und_laedt_neu() -> void:
	var quelle: Host = await _aufbauen()
	var text: String = quelle.start_ergebnis().spielstand_ablauf.export_text()
	remove_child(quelle)
	var host: Host = await _aufbauen(false)
	await get_tree().process_frame
	host.start_ergebnis().gruendungsblatt.import_link().pressed.emit()
	await get_tree().process_frame

	_o(host).spielstand_import_text_geprueft.emit(text)
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame

	assert_int(_neu_geladen).is_equal(1)
	assert_int(_nummern().max()).is_greater(SicherungRegeln.UNGUELTIG)
	assert_bool(host.start_ergebnis().gruendungsblatt.visible).is_false()


# Schlösse der Spieler das Sheet während des Schreibens, stünde das Gründungsblatt wieder da und eine Gründung liefe gegen
# den Import (Review 2026-12-23 zu Story 038).
func test_import_datei_bei_leerem_speicher_sperrt_bis_zum_neuladen() -> void:
	var quelle: Host = await _aufbauen()
	var block: PackedByteArray = quelle.start_ergebnis().spielstand_ablauf.export_block()
	remove_child(quelle)
	var host: Host = await _aufbauen(false)
	await get_tree().process_frame
	host.start_ergebnis().gruendungsblatt.import_link().pressed.emit()
	await get_tree().process_frame

	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_IMPORT_DATEI, PlattformPort.TIPP_OK, block)

	assert_bool(_o(host).eingabe_frei()).is_false()
	assert_bool(_knopf(host, "Datei").disabled).is_true()
	assert_bool(_knopf(host, "Text").disabled).is_true()
	_o(host).zurueck()
	_o(host).systemgeste_zurueck()
	assert_that(_o(host).offene_oberflaeche()).is_equal(EoSpielstandSheets.IMPORT)
	assert_bool(host.start_ergebnis().gruendungsblatt.visible).is_false()
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame
	assert_int(_neu_geladen).is_equal(1)
	assert_int(host.bestaetigungs_aufrufe()).is_equal(0)


func test_import_datei_bei_leerem_speicher_gescheitert_nimmt_wieder_eingaben_an() -> void:
	var quelle: Host = await _aufbauen()
	var block: PackedByteArray = quelle.start_ergebnis().spielstand_ablauf.export_block()
	remove_child(quelle)
	var host: Host = await _aufbauen(false)
	await get_tree().process_frame
	host.start_ergebnis().gruendungsblatt.import_link().pressed.emit()
	await get_tree().process_frame
	_feste.ergebnis_einspeisen(PlattformPort.TIPPFLAECHE_IMPORT_DATEI, PlattformPort.TIPP_OK, block)

	host.start_ergebnis().spielstand_ablauf._on_ersetzt(&"gescheitert")

	assert_bool(_o(host).eingabe_frei()).is_true()
	assert_bool(_knopf(host, "Datei").disabled).is_false()


func test_import_link_beschaedigter_stand_nennt_den_grund_und_schreibt_nichts() -> void:
	var host: Host = await _aufbauen(false)
	await get_tree().process_frame
	host.start_ergebnis().gruendungsblatt.import_link().pressed.emit()
	await get_tree().process_frame

	_o(host).spielstand_import_text_geprueft.emit("kein Spielstand")
	await get_tree().process_frame

	assert_that(_o(host).offene_oberflaeche()).is_equal(EoSpielstandSheets.IMPORT)
	assert_int(_neu_geladen).is_equal(0)
	assert_array(_plaetze()[0]).is_empty()


func test_import_link_fehlt_auf_dem_blatt_ueber_einer_bestehenden_welt() -> void:
	var host: Host = await _aufbauen()
	_o(host).spielstand_bestaetigung_gewuenscht.emit(SpielstandLesesicht.EINTRAG_NEUE_WELT)
	await get_tree().process_frame
	assert_object(host.start_ergebnis().gruendungsblatt.import_link()).is_null()


func test_import_link_ohne_speicher_ist_gesperrt_und_nennt_den_grund() -> void:
	var host: Host = await _aufbauen(false, [], false)
	var e: Einstieg = host.start_ergebnis().einstieg
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame
	e.sheet_schliessen()
	await get_tree().process_frame
	var blatt: Gruendungsblatt = host.start_ergebnis().gruendungsblatt
	assert_object(blatt).is_not_null()

	blatt.import_tippen()
	await get_tree().process_frame

	assert_bool(blatt.import_link().disabled).is_true()
	assert_str(blatt.import_link().grund_text()).is_equal("In diesem Fenster wird nichts gesichert.")
	assert_bool(blatt.visible).is_true()
	assert_that(_o(host).offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
