## Prüft die Lesesicht des Spielstands für das Band „Probe im Browser“ (Spielstand-Story 037, GDD Regel 18,
## AC-39 Logikteil) und die Werte-Datei des Bands. Die Bilder aus Chromium stehen unter
## `production/qa/evidence/`.
extends GdUnitTestSuite

const GUELTIG: String = """{"baender": {"probe_im_browser": "Probe"}, "grund": "#184C58", "kante": "#648084", "kante_px": 1,
"druck_grund": "#0C3440", "druck_kante": "#ECE4D4", "druck_kante_px": 2, "schrift": "#ECE4D4", "schrift_groesse": 13,
"pfeil": "x", "pille_hoehe": 32, "treffer_hoehe": 44, "rand": 16, "radius": 16, "oben": 47, "hintergrund": "#0C3440"}"""

## Fake, dessen Antworten der Test steuert: `persist()` bleibt offen, die Anzeigeart kann scheitern.
class SteuerAdapter extends FakeAdapter:
	var persist_ohne_antwort: bool = false
	var anzeigeart_ergebnis: StringName = &"ok"

	func anzeigeart_abfragen(auftrag_id: int) -> void:
		if anzeigeart_ergebnis != &"ok":
			fertig.emit(auftrag_id, anzeigeart_ergebnis, PackedByteArray())
			return
		super(auftrag_id)

	func persist_anfragen(auftrag_id: int) -> void:
		if persist_ohne_antwort:
			return
		super(auftrag_id)


var _adapter: SteuerAdapter
var _umgebung: SpeicherUmgebung
var _sicht: SpielstandLesesicht


func before_test() -> void:
	_adapter = SteuerAdapter.new()
	_umgebung = SpeicherUmgebung.new(_adapter, AuftragsZaehler.new())
	_sicht = SpielstandLesesicht.new(_umgebung, Spielstand.new(), KernStatus.new())


# AC-39: ohne Emulation steht das Band
func test_im_tab_steht_das_band_probe_im_browser() -> void:
	_umgebung.pruefen()

	assert_str(String(_sicht.band())).is_equal("probe_im_browser")


# AC-39: mit Emulation fehlt es, persist() wird angefragt
func test_in_der_app_fehlt_das_band_und_persist_wurde_angefragt() -> void:
	_adapter.ist_app = true
	_adapter.persist_antwort = true

	_umgebung.pruefen()

	assert_str(String(_sicht.band())).is_equal("")
	assert_bool(_sicht.persist_gewaehrt()).is_true()
	assert_int(_adapter.persist_anfragen_zahl()).is_equal(1)


func test_in_der_app_ohne_gewaehrtes_persist_bleibt_das_band_aus() -> void:
	_adapter.ist_app = true
	_adapter.persist_antwort = false

	_umgebung.pruefen()

	assert_str(String(_sicht.band())).is_equal("")
	assert_bool(_sicht.persist_gewaehrt()).is_false()


func test_ohne_speicher_api_gilt_tab_und_das_band_steht() -> void:
	_adapter.speicher_api_vorhanden = false

	_umgebung.pruefen()

	assert_str(String(_sicht.band())).is_equal("probe_im_browser")


# Vor der Antwort der Brücke ist die Anzeigeart unbekannt: kein Band, damit es in der App nicht aufblitzt.
func test_vor_der_antwort_steht_kein_band() -> void:
	assert_bool(_sicht.anzeigeart_bekannt()).is_false()
	assert_str(String(_sicht.band())).is_equal("")


func test_nach_der_antwort_ist_die_anzeigeart_bekannt() -> void:
	_umgebung.pruefen()

	assert_bool(_sicht.anzeigeart_bekannt()).is_true()


func test_ohne_welt_wirkt_das_band_nicht_als_tipp() -> void:
	_umgebung.pruefen()

	assert_bool(_sicht.tipp_wirkt(false)).is_false()
	assert_bool(_sicht.tipp_wirkt(true)).is_true()


func test_ohne_band_wirkt_kein_tipp() -> void:
	assert_bool(_sicht.tipp_wirkt(true)).is_false()


# Werte (Inline-Text, keine Datei)
func test_gueltige_werte_ergeben_den_text_der_kennung() -> void:
	var w: HinweisbandWerte = HinweisbandWerte.aus_text(GUELTIG)

	assert_object(w).is_not_null()
	assert_str(w.text_fuer(&"probe_im_browser")).is_equal("Probe")
	assert_int(w.treffer_hoehe).is_equal(44)


func test_ein_fehlendes_feld_ergibt_keine_werte() -> void:
	assert_object(HinweisbandWerte.aus_text("{\"grund\": \"#184C58\"}")).is_null()
	assert_object(HinweisbandWerte.aus_text("[]")).is_null()


func test_fehlende_kennung_probe_im_browser_wird_abgelehnt() -> void:
	assert_object(HinweisbandWerte.aus_text(GUELTIG.replace("probe_im_browser", "anderes"))).is_null()
	assert_object(HinweisbandWerte.aus_text(GUELTIG.replace("\"Probe\"", "\"\""))).is_null()


func test_ungueltige_werte_werden_abgelehnt() -> void:
	assert_object(HinweisbandWerte.aus_text(GUELTIG.replace("#184C58", "kein-hex"))).is_null()
	assert_object(HinweisbandWerte.aus_text(GUELTIG.replace("\"rand\": 16", "\"rand\": 16.5"))).is_null()
	assert_object(HinweisbandWerte.aus_text(GUELTIG.replace("\"schrift_groesse\": 13", "\"schrift_groesse\": 0"))).is_null()
	assert_object(HinweisbandWerte.aus_text(GUELTIG.replace("\"treffer_hoehe\": 44", "\"treffer_hoehe\": 20"))).is_null()


# Randfälle der Umgebung
func test_app_mit_offenem_persist_hat_noch_keine_antwort() -> void:
	_adapter.ist_app = true
	_adapter.persist_ohne_antwort = true

	_umgebung.pruefen()

	assert_bool(_sicht.ist_app()).is_true()
	assert_bool(_umgebung.persist_beantwortet).is_false()
	assert_str(String(_sicht.band())).is_equal("")


func test_gescheiterte_anzeigeart_gilt_als_tab_und_ist_bekannt() -> void:
	_adapter.anzeigeart_ergebnis = &"gescheitert"

	_umgebung.pruefen()

	assert_bool(_sicht.anzeigeart_bekannt()).is_true()
	assert_str(String(_sicht.band())).is_equal("probe_im_browser")
