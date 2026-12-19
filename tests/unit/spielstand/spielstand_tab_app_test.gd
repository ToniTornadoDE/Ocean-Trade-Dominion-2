## Prüft Tab/App-Erkennung, persist() und storage.estimate (Spielstand-Story 028, GDD Regel 18,
## TR-spielstand-014) gegen den FakeAdapter, dazu die Prüfung der Brücken-Antworten im IdbAdapter
## (Review-Punkt aus Story 027). Die Brückenseite im Browser deckt Story 037.
extends GdUnitTestSuite

var _adapter: FakeAdapter
var _umgebung: SpeicherUmgebung
var _auftraege: Array[int]


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_auftraege = []
	_adapter.fertig.connect(func(id: int, _e: StringName, _d: PackedByteArray) -> void:
		_auftraege.append(id))
	_umgebung = SpeicherUmgebung.new(_adapter, AuftragsZaehler.new())


# AC 1
func test_standalone_schalter_gibt_die_anzeigeart_vor() -> void:
	# Arrange
	_adapter.ist_app = true

	# Act
	_umgebung.pruefen()

	# Assert
	assert_bool(_umgebung.ist_app).is_true()
	assert_bool(_umgebung.band_probe_im_browser()).is_false()


func test_ohne_standalone_ist_es_ein_tab_und_das_band_bleibt() -> void:
	_umgebung.pruefen()

	assert_bool(_umgebung.ist_app).is_false()
	assert_bool(_umgebung.band_probe_im_browser()).is_true()


# AC 2
func test_in_der_app_wird_persist_angefragt_und_true_wird_gemerkt() -> void:
	_adapter.ist_app = true
	_adapter.persist_antwort = true

	_umgebung.pruefen()

	assert_int(_adapter.persist_anfragen_zahl()).is_equal(1)
	assert_bool(_umgebung.persist_gewaehrt).is_true()
	assert_bool(_umgebung.band_probe_im_browser()).is_false()


func test_in_der_app_bleibt_bei_persist_false_die_anfrage_fuer_den_naechsten_start() -> void:
	# Arrange
	_adapter.ist_app = true
	_adapter.persist_antwort = false

	# Act: erster Start false, zweiter Start true
	_umgebung.pruefen()
	var nach_start_1: bool = _umgebung.persist_gewaehrt
	_adapter.persist_antwort = true
	var zweiter: SpeicherUmgebung = SpeicherUmgebung.new(_adapter, AuftragsZaehler.new())
	zweiter.pruefen()

	# Assert: false ist kein Band in der App; jeder Start fragt neu
	assert_bool(nach_start_1).is_false()
	assert_bool(_umgebung.band_probe_im_browser()).is_false()
	assert_bool(zweiter.persist_gewaehrt).is_true()
	assert_int(_adapter.persist_anfragen_zahl()).is_equal(2)


func test_im_tab_wird_persist_nicht_angefragt_und_das_band_bleibt() -> void:
	_adapter.ist_app = false
	_adapter.persist_antwort = true

	_umgebung.pruefen()

	assert_int(_adapter.persist_anfragen_zahl()).is_equal(0)
	assert_bool(_umgebung.band_probe_im_browser()).is_true()


# AC 3
func test_estimate_liefert_quota_und_belegt() -> void:
	_adapter.quota_bytes = 41231686042
	_adapter.belegt_bytes = 123456

	_umgebung.pruefen()

	assert_bool(_umgebung.schaetzung_vorhanden).is_true()
	assert_int(_umgebung.quota_bytes).is_equal(41231686042)
	assert_int(_umgebung.belegt_bytes).is_equal(123456)
	assert_int(_umgebung.frei_bytes()).is_equal(41231686042 - 123456)


func test_fehlt_die_speicher_api_gilt_das_spiel_als_tab_und_das_band_bleibt() -> void:
	# Arrange: auch ein Adapter, der "App" meldet, gilt ohne Speicher-API als Tab
	_adapter.speicher_api_vorhanden = false
	_adapter.ist_app = true

	# Act
	_umgebung.pruefen()

	# Assert
	assert_bool(_umgebung.ist_app).is_false()
	assert_bool(_umgebung.band_probe_im_browser()).is_true()
	assert_bool(_umgebung.schaetzung_vorhanden).is_false()
	assert_int(_adapter.persist_anfragen_zahl()).is_equal(0)


func test_pruefen_vergibt_je_auftrag_eine_neue_id() -> void:
	_adapter.ist_app = true

	_umgebung.pruefen()

	assert_array(_auftraege).is_equal([1, 2, 3])


# Review-Punkt 027: Brücken-Antworten ohne Array oder mit weniger als 3 Feldern verwerfen
func test_antwort_mit_drei_feldern_wird_gelesen() -> void:
	var antwort: Array = IdbAdapter.antwort_aus_feldern([7, "ok", "AQ=="])

	assert_int(antwort.size()).is_equal(3)
	assert_int(antwort[0] as int).is_equal(7)
	assert_str(String(antwort[1] as StringName)).is_equal("ok")
	assert_array(Array(antwort[2] as PackedByteArray)).is_equal([1])


func test_antwort_mit_weniger_als_drei_feldern_wird_verworfen() -> void:
	for felder: Array in [[], [7], [7, "ok"], [null, "ok", ""], ["x", "ok", ""]]:
		assert_array(IdbAdapter.antwort_aus_feldern(felder)).is_empty()


func test_anzeigeart_bleibt_unbekannt_bis_die_antwort_kam() -> void:
	assert_bool(_umgebung.anzeigeart_bekannt).is_false()

	_umgebung.pruefen()

	assert_bool(_umgebung.anzeigeart_bekannt).is_true()
