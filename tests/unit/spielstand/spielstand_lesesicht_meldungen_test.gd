## Prüft die Meldungen zur Sicherung in der Lesesicht des Spielstands (Spielstand-Story 038, GDD UI Requirements
## „Meldungen“, AC-35 und AC-34 Logikteil): Vorrang der Bänder, Sperre „Sichern hängt“, Grund und gesperrte Einträge
## des Menüs ohne Speicher. Die Bilder zu AC-40 entstehen in der Szene `tests/web/spielstand_meldungen_sicherung_test.tscn`
## (Chromium) und liegen unter `production/qa/evidence/`.
extends GdUnitTestSuite

const FRIST_MS: int = 5000

class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _umgebung: SpeicherUmgebung
var _kern_status: KernStatus
var _sicht: SpielstandLesesicht
var _schreiber: PlatzSchreiber


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_kern_status = KernStatus.new()
	_umgebung = SpeicherUmgebung.new(_adapter, AuftragsZaehler.new())
	_sicht = SpielstandLesesicht.new(_umgebung, _spielstand, _kern_status)


## Lädt eine leere Welt und baut den Platzschreiber.
func _bereit(adapter: FakeAdapter = null) -> void:
	if adapter != null:
		_adapter = adapter
	_umgebung = SpeicherUmgebung.new(_adapter, AuftragsZaehler.new())
	_sicht = SpielstandLesesicht.new(_umgebung, _spielstand, _kern_status)
	var pipeline: LadePipeline = LadePipeline.new(_adapter, StubPruefer.new(), 500)
	pipeline.starten()
	var e: LadePipeline.Ergebnis = pipeline.ergebnis()
	_spielstand.laden_auswerten(e)
	_schreiber = _spielstand.platz_schreiber_bauen(_adapter, StFixture.uhr(), FRIST_MS, e.generation,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)


func _schreiben(modus: FakeAdapter.Modus) -> void:
	_adapter.plan_setzen(_schreiber.naechste_auftrag_id(), FakeAdapter.Fehlerplan.neu(modus))
	_schreiber.schreiben({"x": PlatzFormat.Abschnitt.new(1, {"a": 1})}, PlatzKopf.new())


func test_gesichert_im_tab_zeigt_nur_probe_im_browser() -> void:
	_bereit()
	_umgebung.pruefen()

	assert_str(String(_sicht.band())).is_equal("probe_im_browser")
	assert_str(String(_sicht.sperre())).is_equal("")


func test_gescheitertes_platzschreiben_zeigt_nicht_gesichert_vor_probe() -> void:
	_bereit()
	_umgebung.pruefen()

	_schreiben(FakeAdapter.Modus.ONABORT)

	assert_str(String(_sicht.band())).is_equal("nicht_gesichert")


func test_ein_bestaetigter_platz_nimmt_nicht_gesichert_zurueck() -> void:
	_bereit()
	_umgebung.pruefen()
	_schreiben(FakeAdapter.Modus.ONABORT)

	_schreiben(FakeAdapter.Modus.NORMAL)

	assert_str(String(_sicht.band())).is_equal("probe_im_browser")


# AC-35: Quota-Fehler zeigt Speicher voll statt Nicht gesichert
func test_quota_fehler_zeigt_speicher_voll_statt_nicht_gesichert() -> void:
	_bereit()
	_umgebung.pruefen()

	_schreiben(FakeAdapter.Modus.SPEICHER_VOLL)

	assert_str(String(_sicht.band())).is_equal("speicher_voll")


# AC-35: ein Tipp öffnet das Menü Spielstand mit dem Export
func test_tipp_auf_speicher_voll_oeffnet_das_menue_mit_dem_grund_und_dem_export() -> void:
	_bereit()
	_schreiben(FakeAdapter.Modus.SPEICHER_VOLL)

	assert_bool(_sicht.tipp_wirkt(true)).is_true()
	assert_bool(_sicht.tipp_wirkt(false)).is_false()
	assert_str(String(_sicht.menue_grund(true))).is_equal("speicher_voll")
	assert_str(String(_sicht.eintraege_reihenfolge()[0])).is_equal("exportieren")


func test_tipp_auf_nicht_gesichert_oeffnet_das_menue_mit_dem_grund() -> void:
	_bereit()
	_schreiben(FakeAdapter.Modus.ONABORT)

	assert_bool(_sicht.tipp_wirkt(true)).is_true()
	assert_str(String(_sicht.menue_grund(true))).is_equal("nicht_gesichert")


func test_ohne_speicher_zeigt_speichern_nicht_moeglich_vor_allen_anderen() -> void:
	_bereit(FakeAdapter.ohne_datenbank())
	_umgebung.pruefen()

	assert_str(String(_sicht.band())).is_equal("speichern_nicht_moeglich")
	assert_bool(_sicht.tipp_wirkt(true)).is_true()
	assert_bool(_sicht.tipp_wirkt(false)).is_false()


# AC-34 (Anzeige)
func test_ohne_speicher_nennt_das_menue_den_grund_und_hat_keine_stand_zeile() -> void:
	_bereit(FakeAdapter.ohne_datenbank())

	assert_str(String(_sicht.menue_grund(true))).is_equal("ohne_speicher")
	assert_str(String(_sicht.menue_grund(false))).is_equal("ohne_speicher")
	assert_bool(_sicht.stand_zeile_da()).is_false()


# AC-34 (Anzeige)
func test_ohne_speicher_sind_exportieren_importieren_neue_welt_und_der_link_gesperrt() -> void:
	_bereit(FakeAdapter.ohne_datenbank())

	for eintrag: StringName in SpielstandLesesicht.EINTRAEGE:
		assert_bool(_sicht.eintrag_gesperrt(eintrag)).is_true()
		assert_bool(_sicht.eintrag_oeffnet(eintrag)).is_false()
	assert_bool(_sicht.download_moeglich()).is_false()
	assert_int(SpielstandLesesicht.EINTRAEGE.size()).is_equal(4)


func test_mit_speicher_ist_kein_eintrag_gesperrt() -> void:
	_bereit()

	for eintrag: StringName in SpielstandLesesicht.EINTRAEGE:
		assert_bool(_sicht.eintrag_gesperrt(eintrag)).is_false()
	assert_bool(_sicht.stand_zeile_da()).is_true()
	assert_bool(_sicht.download_moeglich()).is_true()


func test_ein_unbekannter_eintrag_ist_nicht_gesperrt_und_oeffnet_nicht() -> void:
	_bereit(FakeAdapter.ohne_datenbank())

	assert_bool(_sicht.eintrag_gesperrt(&"messung_teilen")).is_false()
	assert_bool(_sicht.eintrag_oeffnet(&"messung_teilen")).is_false()


func test_sichern_haengt_ist_eine_sperre_und_blendet_das_band_aus() -> void:
	_bereit()
	_umgebung.pruefen()
	_schreiben(FakeAdapter.Modus.SPEICHER_VOLL)

	_kern_status.grund = &"sichern_haengt"

	assert_str(String(_sicht.sperre())).is_equal("sichern_haengt")
	assert_str(String(_sicht.band())).is_equal("")
	assert_bool(_sicht.tipp_wirkt(true)).is_false()
	assert_array(_sicht.sperre_aktionen()).is_equal([&"neu_laden", &"exportieren"] as Array[StringName])


func test_ohne_sperre_gibt_es_keine_aktionen() -> void:
	_bereit()

	assert_str(String(_sicht.sperre())).is_equal("")
	assert_array(_sicht.sperre_aktionen()).is_empty()


# Ohne Band öffnet kein Tipp das Menü: kein Grund (GDD UI Requirements, „Grund“)
func test_ein_menue_ohne_band_nennt_keinen_grund() -> void:
	_bereit()

	assert_str(String(_sicht.menue_grund(false))).is_equal("")
	assert_str(String(_sicht.menue_grund(true))).is_equal("")


# AC-34: Jeder gesperrte Eintrag trägt den Grund
func test_jeder_gesperrte_eintrag_traegt_den_grund_ohne_speicher() -> void:
	_bereit(FakeAdapter.ohne_datenbank())

	for eintrag: StringName in SpielstandLesesicht.EINTRAEGE:
		assert_str(String(_sicht.eintrag_grund(eintrag))).is_equal("ohne_speicher")


func test_mit_speicher_tragen_die_eintraege_keinen_grund() -> void:
	_bereit()

	for eintrag: StringName in SpielstandLesesicht.EINTRAEGE:
		assert_str(String(_sicht.eintrag_grund(eintrag))).is_equal("")


# AC-35: Exportieren steht oben
func test_die_reihenfolge_der_eintraege_beginnt_mit_exportieren() -> void:
	_bereit()

	assert_array(_sicht.eintraege_reihenfolge()).is_equal(
			[&"exportieren", &"importieren", &"neue_welt"] as Array[StringName])


# AC-34: Der Spielstand hat keinen eigenen Export-Pfad (Export gehört
# `SpielstandExport` und dem Menü, Presentation-Epic). Hier gilt: Die Lesesicht erzeugt keinen Schreibvorgang.
func test_die_sicht_loest_ohne_speicher_keine_schreibvorgaenge_aus() -> void:
	_bereit(FakeAdapter.ohne_datenbank())
	var vorher: int = _adapter.schreibvorgaenge()

	for eintrag: StringName in SpielstandLesesicht.EINTRAEGE:
		_sicht.eintrag_oeffnet(eintrag)
		_sicht.eintrag_gesperrt(eintrag)
	_sicht.download_moeglich()
	_sicht.band()

	assert_int(_adapter.schreibvorgaenge()).is_equal(vorher)
	assert_int(_adapter.schreibvorgaenge()).is_equal(0)


# Die Sperre „Woanders geöffnet“ selbst folgt mit Story 039; hier nur: Gesperrt blendet das Band aus.
func test_woanders_geoeffnet_blendet_das_band_aus() -> void:
	_bereit()
	_umgebung.pruefen()
	var e: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	e.status = LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT
	e.adapter_ergebnis = &"woanders_geoeffnet"
	_spielstand.laden_auswerten(e)

	assert_str(String(_sicht.band())).is_equal("")
