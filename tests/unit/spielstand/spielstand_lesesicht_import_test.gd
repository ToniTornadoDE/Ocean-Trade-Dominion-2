## Prüft die Meldungen zu Import und Sperre in der Lesesicht des Spielstands (Spielstand-Story 039, GDD UI Requirements
## „Meldungen“, AC-40 Teil 2, AC-32 Anzeige): Grund-Zeile des Import-Sheets, Vergleichszeilen, Sperre „Woanders
## geöffnet“ und das Sheet „Einträge fehlen“. Die Bilder entstehen in
## `tests/web/spielstand_meldungen_import_test.tscn` (Chromium) unter `production/qa/evidence/`.
extends GdUnitTestSuite

var _sicht: SpielstandLesesicht
var _spielstand: Spielstand
var _kern_status: KernStatus


func before_test() -> void:
	_spielstand = Spielstand.new()
	_kern_status = KernStatus.new()
	_sicht = SpielstandLesesicht.new(SpeicherUmgebung.new(FakeAdapter.new(), AuftragsZaehler.new()), _spielstand,
			_kern_status)


func _pruefung(grund: ImportPruefung.Grund, lokal: bool = false, import_zeit: int = 100,
		lokal_zeit: int = 200) -> ImportPruefung:
	var p: ImportPruefung = ImportPruefung.new()
	p.grund = grund
	p.lokal_vorhanden = lokal
	p.import_sicherungszeit = import_zeit
	p.lokal_sicherungszeit = lokal_zeit
	p.import_spielzeit = 1000
	p.import_gruendungszeit = 400
	p.lokal_spielzeit = 2000
	p.lokal_gruendungszeit = 500
	p.import_aelter = import_zeit < lokal_zeit
	p.lokal_aelter = lokal_zeit < import_zeit
	return p


# Grund-Zeile des Import-Sheets, keine eigene Meldung
func test_die_importgruende_ergeben_je_eine_grund_zeile() -> void:
	assert_str(String(_sicht.import_meldung(_pruefung(ImportPruefung.Grund.BITTE_AKTUALISIEREN)))) \
			.is_equal("bitte_aktualisieren")
	assert_str(String(_sicht.import_meldung(_pruefung(ImportPruefung.Grund.DATEI_BESCHAEDIGT)))) \
			.is_equal("datei_beschaedigt")
	assert_str(String(_sicht.import_meldung(_pruefung(ImportPruefung.Grund.SCHON_GELADEN, true)))) \
			.is_equal("schon_geladen")


func test_rohexport_und_gescheiterte_migration_gelten_als_datei_beschaedigt() -> void:
	assert_str(String(_sicht.import_meldung(_pruefung(ImportPruefung.Grund.ROHEXPORT)))) \
			.is_equal("datei_beschaedigt")
	assert_str(String(_sicht.import_meldung(_pruefung(ImportPruefung.Grund.MIGRATION_GESCHEITERT)))) \
			.is_equal("datei_beschaedigt")


func test_eine_bestandene_pruefung_und_keine_pruefung_haben_keine_grund_zeile() -> void:
	assert_str(String(_sicht.import_meldung(_pruefung(ImportPruefung.Grund.OK, true)))).is_equal("")
	assert_str(String(_sicht.import_meldung(null))).is_equal("")


func test_das_import_sheet_bleibt_nach_einem_fehler_offen() -> void:
	assert_bool(_sicht.import_sheet_bleibt_offen(_pruefung(ImportPruefung.Grund.DATEI_BESCHAEDIGT))).is_true()
	assert_bool(_sicht.import_sheet_bleibt_offen(_pruefung(ImportPruefung.Grund.SCHON_GELADEN, true))).is_true()
	assert_bool(_sicht.import_sheet_bleibt_offen(_pruefung(ImportPruefung.Grund.OK, true))).is_false()
	assert_bool(_sicht.import_sheet_bleibt_offen(null)).is_false()


# Vergleich
func test_die_spielzeit_ist_die_dauer_seit_der_gruendung_oder_unbekannt() -> void:
	var p: ImportPruefung = _pruefung(ImportPruefung.Grund.OK, true)
	var zeilen: Array[SpielstandLesesicht.VergleichsZeile] = _sicht.vergleichszeilen(p)
	assert_int(zeilen[0].spielzeit_s).is_equal(1500)
	assert_int(zeilen[1].spielzeit_s).is_equal(600)
	p.import_gruendungszeit = 0
	assert_int(_sicht.vergleichszeilen(p)[1].spielzeit_s).is_equal(-1)


func test_der_vergleich_steht_nur_bei_bestandener_pruefung_mit_lokalem_stand() -> void:
	assert_bool(_sicht.vergleich_zeigen(_pruefung(ImportPruefung.Grund.OK, true))).is_true()
	assert_bool(_sicht.vergleich_zeigen(_pruefung(ImportPruefung.Grund.OK, false))).is_false()
	assert_bool(_sicht.vergleich_zeigen(_pruefung(ImportPruefung.Grund.SCHON_GELADEN, true))).is_false()
	assert_bool(_sicht.vergleich_zeigen(_pruefung(ImportPruefung.Grund.DATEI_BESCHAEDIGT, true))).is_false()
	assert_bool(_sicht.vergleich_zeigen(null)).is_false()


func test_der_vergleich_hat_zwei_zeilen_und_der_stand_mit_frueherer_sicherung_ist_aelter() -> void:
	var zeilen: Array[SpielstandLesesicht.VergleichsZeile] = _sicht.vergleichszeilen(
			_pruefung(ImportPruefung.Grund.OK, true, 100, 200))

	assert_int(zeilen.size()).is_equal(2)
	assert_str(String(zeilen[0].stand)).is_equal("diese_welt")
	assert_int(zeilen[0].spielzeit_s).is_equal(1500)
	assert_int(zeilen[0].sicherungszeit).is_equal(200)
	assert_bool(zeilen[0].aelter).is_false()
	assert_str(String(zeilen[1].stand)).is_equal("import")
	assert_int(zeilen[1].spielzeit_s).is_equal(600)
	assert_bool(zeilen[1].aelter).is_true()


func test_bei_gleicher_sicherungszeit_traegt_kein_stand_aelter() -> void:
	var zeilen: Array[SpielstandLesesicht.VergleichsZeile] = _sicht.vergleichszeilen(
			_pruefung(ImportPruefung.Grund.OK, true, 300, 300))

	assert_bool(zeilen[0].aelter).is_false()
	assert_bool(zeilen[1].aelter).is_false()


func test_sicherungszeit_null_ist_unbekannt_und_traegt_kein_aelter() -> void:
	var zeilen: Array[SpielstandLesesicht.VergleichsZeile] = _sicht.vergleichszeilen(
			_pruefung(ImportPruefung.Grund.OK, true, 0, 200))

	assert_bool(zeilen[1].sicherung_bekannt()).is_false()
	assert_bool(zeilen[0].sicherung_bekannt()).is_true()
	assert_bool(zeilen[0].aelter).is_false()
	assert_bool(zeilen[1].aelter).is_false()


func test_unbekannte_lokale_sicherungszeit_gegen_bekannten_import_traegt_kein_aelter() -> void:
	var zeilen: Array[SpielstandLesesicht.VergleichsZeile] = _sicht.vergleichszeilen(
			_pruefung(ImportPruefung.Grund.OK, true, 100, 0))

	assert_bool(zeilen[0].sicherung_bekannt()).is_false()
	assert_bool(zeilen[0].aelter).is_false()
	assert_bool(zeilen[1].aelter).is_false()


func test_ohne_vergleich_gibt_es_keine_zeilen() -> void:
	assert_array(_sicht.vergleichszeilen(null)).is_empty()
	assert_array(_sicht.vergleichszeilen(_pruefung(ImportPruefung.Grund.DATEI_BESCHAEDIGT, true))).is_empty()


func test_der_vergleich_bietet_den_export_zuerst_an_und_erlaubt_das_ersetzen() -> void:
	var p: ImportPruefung = _pruefung(ImportPruefung.Grund.OK, true)

	assert_bool(_sicht.export_zuerst_anbieten(p)).is_true()
	assert_bool(_sicht.ersetzen_erlaubt(p)).is_true()
	assert_bool(_sicht.ersetzen_erlaubt(_pruefung(ImportPruefung.Grund.SCHON_GELADEN, true))).is_false()
	assert_bool(_sicht.export_zuerst_anbieten(null)).is_false()
	assert_bool(_sicht.ersetzen_erlaubt(null)).is_false()


# Sperre „Woanders geöffnet“
func _woanders() -> void:
	var e: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	e.status = LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT
	e.adapter_ergebnis = &"woanders_geoeffnet"
	_spielstand.laden_auswerten(e)


func test_woanders_geoeffnet_ist_eine_sperre_ohne_band_und_ohne_tipp() -> void:
	_woanders()

	assert_str(String(_sicht.sperre())).is_equal("woanders_geoeffnet")
	assert_str(String(_sicht.band())).is_equal("")
	assert_bool(_sicht.tipp_wirkt(true)).is_false()
	assert_array(_sicht.sperre_aktionen()).is_equal([&"neu_laden", &"exportieren"] as Array[StringName])


func test_woanders_geoeffnet_hat_vorrang_vor_sichern_haengt() -> void:
	_woanders()
	_kern_status.grund = &"sichern_haengt"

	assert_str(String(_sicht.sperre())).is_equal("woanders_geoeffnet")


func test_ohne_speicher_ist_keine_sperre() -> void:
	var e: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	e.status = LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT
	e.adapter_ergebnis = &"beanspruchen_gescheitert"
	_spielstand.laden_auswerten(e)

	assert_str(String(_sicht.sperre())).is_equal("")


# AC-32 (Anzeige): über den echten Weg Spielstand.lade_ergebnis_bauen
func test_eintraege_fehlen_erscheint_nach_dem_neuladen_als_sheet() -> void:
	var gelesen: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	gelesen.status = LadePipeline.Status.GEWAEHLT
	gelesen.platz = LadePipeline.GelesenerPlatz.new()
	gelesen.platz.generation = 7
	gelesen.marke_generation = 7
	var le: LadeErgebnis = _spielstand.lade_ergebnis_bauen(gelesen)

	assert_str(le.code).is_equal("L1")

	assert_bool(_sicht.sheet_eintraege_fehlen(le)).is_true()


func test_mit_anderer_generation_der_marke_gibt_es_kein_sheet() -> void:
	var gelesen: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	gelesen.status = LadePipeline.Status.GEWAEHLT
	gelesen.platz = LadePipeline.GelesenerPlatz.new()
	gelesen.platz.generation = 6
	gelesen.marke_generation = 7

	assert_bool(_sicht.sheet_eintraege_fehlen(_spielstand.lade_ergebnis_bauen(gelesen))).is_false()


func test_ohne_das_kennzeichen_oder_ohne_ergebnis_gibt_es_kein_sheet() -> void:
	assert_bool(_sicht.sheet_eintraege_fehlen(LadeErgebnis.new())).is_false()
	assert_bool(_sicht.sheet_eintraege_fehlen(null)).is_false()
