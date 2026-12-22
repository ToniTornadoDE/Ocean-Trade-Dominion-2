## [HostMerkAdapter]: merkt gelesene und bestätigte Bytes für Export und Import-Vergleich (GDD Spielstand Regeln 15 und 16,
## AC-27, AC-29; ADR-0002 §13). Fake-Speicher; geprüft wird nur, was nach dem Laden, Sichern, Gründen, Kürzen und nach
## gescheiterten Schreibversuchen gemerkt ist.
extends GdUnitTestSuite

const FRIST_MS: int = 5000
const GENERATION: int = 3
const LOG_ENDE: int = 4


class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


var _fake: FakeAdapter
var _merker: HostMerkAdapter


func before_test() -> void:
	_fake = FakeAdapter.new()
	_merker = HostMerkAdapter.new(_fake)


func _abschnitte(log_ende: int) -> Dictionary:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(schreiber, 0, Besitz.new(), EreignisWarteschlange.new(), log_ende, log_ende)
	return {"kern": PlatzFormat.Abschnitt.new(KernAbschnitt.VERSION, schreiber.werte())}


func _platz(nummer: int, log_ende: int = LOG_ENDE) -> PackedByteArray:
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.sicherungsnummer = nummer
	return PlatzFormat.bauen(kopf, _abschnitte(log_ende), StFixture.uhr()).bytes


func _eintrag(log_index: int) -> PackedByteArray:
	return Journal.eintrag_bauen(log_index, GENERATION, JournalFixture.kommando(log_index))


func _schreiben(id: int, store: StringName, schluessel: PackedByteArray, wert: PackedByteArray) -> void:
	_merker.schreiben(id, store, schluessel, wert, GENERATION)


func _gemerkte_eintraege() -> int:
	return _merker.lokaler_stand().exportieren().decode_s64(4 + 8 * 4)


func test_ohne_gelesene_plaetze_ist_der_merker_leer() -> void:
	assert_bool(_merker.leer()).is_true()
	assert_bool(_merker.lokaler_stand().hat_gueltigen_platz()).is_false()


func test_gelesene_plaetze_sind_nach_dem_laden_gemerkt() -> void:
	# Arrange: ein früherer Lauf hat beide Plätze geschrieben
	_fake.schreiben(900, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), _platz(7), GENERATION)
	_fake.schreiben(901, AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer(), _platz(8), GENERATION)

	# Act
	LadePipeline.new(_merker, StubPruefer.new()).starten()

	# Assert
	assert_bool(_merker.leer()).is_false()
	assert_int(_merker.lokaler_stand().gewaehlter_platz().sicherungsnummer).is_equal(8)


func test_beschaedigte_plaetze_gelten_nicht_als_leer_und_gehen_in_den_rohexport() -> void:
	_fake.schreiben(900, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), PackedByteArray([1, 2, 3]), GENERATION)

	LadePipeline.new(_merker, StubPruefer.new()).starten()

	assert_bool(_merker.leer()).is_false()
	assert_bool(_merker.lokaler_stand().hat_gueltigen_platz()).is_false()
	assert_array(_merker.lokaler_stand().exportieren().slice(0, 4)).is_equal(SpielstandExport.KENNUNG_ROH)


func test_ein_bestaetigter_platz_ist_gemerkt() -> void:
	_schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), _platz(7))

	assert_array(_merker.lokaler_stand().gewaehlter_platz().roh_bytes).is_equal(_platz(7))


func test_ein_gescheiterter_platz_aendert_den_gemerkten_stand_nicht() -> void:
	_schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), _platz(7))
	_fake.plan_setzen(2, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))

	_schreiben(2, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), _platz(9))

	assert_int(_merker.lokaler_stand().gewaehlter_platz().sicherungsnummer).is_equal(7)


func test_ein_offener_platz_zaehlt_noch_nicht() -> void:
	_schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), _platz(7))
	_fake.plan_setzen(2, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))

	_schreiben(2, AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer(), _platz(9))

	assert_int(_merker.lokaler_stand().gewaehlter_platz().sicherungsnummer).is_equal(7)


func test_nur_eintraege_ab_dem_log_ende_des_platzes_gehen_in_den_export() -> void:
	_schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), _platz(7))
	for i: int in range(LOG_ENDE - 2, LOG_ENDE + 3):
		_schreiben(10 + i, AdapterFormat.STORE_JOURNAL, AdapterFormat.journal_schluessel(i, GENERATION), _eintrag(i))

	assert_int(_gemerkte_eintraege()).is_equal(3)


func test_gekuerzte_eintraege_sind_vergessen() -> void:
	_schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), _platz(7, 0))
	for i: int in 3:
		_schreiben(10 + i, AdapterFormat.STORE_JOURNAL, AdapterFormat.journal_schluessel(i, GENERATION), _eintrag(i))
	assert_int(_gemerkte_eintraege()).is_equal(3)

	_merker.loeschen_bis(20, AdapterFormat.STORE_JOURNAL, AdapterFormat.journal_schluessel(2, Journal.GENERATION_MAX), GENERATION)

	assert_int(_gemerkte_eintraege()).is_equal(0)


func test_die_gruendung_ist_gemerkt_bevor_der_spielstand_einen_schreiber_hat() -> void:
	var spielstand: Spielstand = Spielstand.new()
	var gruendung: SpielstandGruendung = SpielstandGruendung.new(spielstand, _merker, StFixture.uhr(), FRIST_MS)
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.schema_version = 1

	gruendung.welt_anlegen(_abschnitte(0), kopf)

	assert_bool(_merker.lokaler_stand().hat_gueltigen_platz()).is_true()


func test_antworten_kommen_unveraendert_beim_aufrufer_an() -> void:
	var antworten: Array = []
	_merker.fertig.connect(func(id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
		antworten.append([id, ergebnis, daten.size()]))

	_merker.beanspruchen(5, false)

	assert_array(antworten).is_equal([[5, &"ok", 8]])
