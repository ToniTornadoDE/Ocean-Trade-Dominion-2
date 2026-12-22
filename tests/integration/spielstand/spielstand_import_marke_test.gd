## Spielstand-Story 050, AC-1 bis AC-3: Marke `import_geladen` im Store `journal` (ADR-0002 §19, Nachtrag 2026-12-22).
## Die Journal-Transaktion des Ersetzens schreibt sie, das nächste Beanspruchen liest und löscht sie, und bei L1 trägt das
## Ergebnis der Ladepipeline `import_geladen`, wenn der gewählte Platz ihre Generation hat. Reine Logik gegen [FakeAdapter].
extends GdUnitTestSuite

const ALT_NUMMER_A: int = 7
const ALT_NUMMER_B: int = 8
## Auftrags-IDs des Ablaufs: 2 Beanspruchen, 3 erster Platz, 4 zweiter Platz, 5 Journal.
const AUFTRAG_PLATZ_ERSTER: int = 3
const AUFTRAG_PLATZ_ZWEITER: int = 4
const AUFTRAG_JOURNAL: int = 5


class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _ersetzen: SpielstandErsetzen
var _ereignisse: Array[StringName]


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_ereignisse = []
	_adapter.schreiben(500, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), _alter_platz(ALT_NUMMER_A), 0)
	_adapter.schreiben(501, AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer(), _alter_platz(ALT_NUMMER_B), 0)
	_ersetzen = SpielstandErsetzen.new(_spielstand, _adapter, ALT_NUMMER_A, ALT_NUMMER_B)
	_ersetzen.ersetzt.connect(func(_id: int, ergebnis: StringName) -> void: _ereignisse.append(ergebnis))


func _alter_platz(nummer: int) -> PackedByteArray:
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.sicherungsnummer = nummer
	kopf.generation = 0
	return PlatzFormat.bauen(kopf, {"x": PlatzFormat.Abschnitt.new(1, {"a": nummer})}, StFixture.uhr()).bytes


func _neu_laden() -> LadePipeline.Ergebnis:
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, StubPruefer.new())
	pipeline.starten()
	return pipeline.ergebnis()


func _marke(schluessel: String) -> PackedByteArray:
	return _adapter.wert_lesen(AdapterFormat.STORE_JOURNAL, AdapterFormat.text_schluessel(schluessel))


# AC-1

func test_gelungenes_ersetzen_mit_eintraegen_schreibt_die_marke_mit_der_generation() -> void:
	# Act
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(2))

	# Assert
	assert_array(_ereignisse).is_equal([&"ok"])
	assert_array(_marke(AdapterFormat.SCHLUESSEL_IMPORT_GELADEN)).is_equal(AdapterFormat.int_zu_bytes(1))
	assert_array(_marke(AdapterFormat.SCHLUESSEL_ERSETZEN_OFFEN)).is_empty()


func test_gelungenes_ersetzen_ohne_eintraege_schreibt_die_marke_ebenfalls() -> void:
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(0))

	assert_array(_ereignisse).is_equal([&"ok"])
	assert_array(_marke(AdapterFormat.SCHLUESSEL_IMPORT_GELADEN)).is_equal(AdapterFormat.int_zu_bytes(1))


func test_gescheiterte_journal_transaktion_hinterlaesst_keine_marke() -> void:
	# Arrange
	_adapter.plan_setzen(AUFTRAG_JOURNAL, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))

	# Act
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(2))

	# Assert
	assert_array(_marke(AdapterFormat.SCHLUESSEL_IMPORT_GELADEN)).is_empty()


# AC-2

func test_naechstes_laden_liest_und_loescht_die_marke_und_meldet_den_import() -> void:
	# Arrange
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(2))

	# Act
	var e: LadePipeline.Ergebnis = _neu_laden()

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_int(e.platz.generation).is_equal(1)
	assert_bool(e.import_geladen()).is_true()
	assert_bool(e.eintraege_fehlen()).is_false()
	assert_array(_marke(AdapterFormat.SCHLUESSEL_IMPORT_GELADEN)).is_empty()


func test_zweites_laden_meldet_keinen_import_mehr() -> void:
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(2))
	_neu_laden()

	assert_bool(_neu_laden().import_geladen()).is_false()


func test_marke_einer_anderen_generation_meldet_keinen_import() -> void:
	# Arrange: Marke mit einer Generation, die kein Platz trägt
	_adapter.schreiben(600, AdapterFormat.STORE_JOURNAL, AdapterFormat.text_schluessel(AdapterFormat.SCHLUESSEL_IMPORT_GELADEN),
			AdapterFormat.int_zu_bytes(42), 0)

	# Act
	var e: LadePipeline.Ergebnis = _neu_laden()

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_bool(e.import_geladen()).is_false()
	assert_array(_marke(AdapterFormat.SCHLUESSEL_IMPORT_GELADEN)).is_empty()


func test_lade_ergebnis_des_spielstands_traegt_den_import_bei_l1() -> void:
	# Arrange
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(1))

	# Act
	var le: LadeErgebnis = _spielstand.lade_ergebnis_bauen(_neu_laden())

	# Assert
	assert_str(String(le.code)).is_equal("L1")
	assert_bool(le.import_geladen).is_true()


# AC-3

func test_ohne_importmarke_bleibt_die_antwort_des_beanspruchens_8_byte() -> void:
	var antwort: Array = []
	_adapter.fertig.connect(func(id: int, _e: StringName, daten: PackedByteArray) -> void:
		if id == 700:
			antwort.append(daten))

	_adapter.beanspruchen(700, false)

	assert_int((antwort[0] as PackedByteArray).size()).is_equal(8)


func test_beide_marken_liefern_24_byte_und_beide_merkmale() -> void:
	# Arrange: Abbruch nach dem ersten Platz hinterlässt ersetzen_offen; danach steht eine Importmarke derselben Generation
	_adapter.plan_setzen(AUFTRAG_PLATZ_ZWEITER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(3))
	_adapter.schreiben(600, AdapterFormat.STORE_JOURNAL, AdapterFormat.text_schluessel(AdapterFormat.SCHLUESSEL_IMPORT_GELADEN),
			AdapterFormat.int_zu_bytes(1), 1)
	var antwort: Array = []
	_adapter.fertig.connect(func(id: int, _e: StringName, daten: PackedByteArray) -> void:
		if id == 1:
			antwort.append(daten))

	# Act
	var e: LadePipeline.Ergebnis = _neu_laden()

	# Assert
	assert_int((antwort[0] as PackedByteArray).size()).is_equal(24)
	assert_bool(e.eintraege_fehlen()).is_true()
	assert_bool(e.import_geladen()).is_true()


func test_nur_ersetzen_offen_liefert_weiter_16_byte() -> void:
	_adapter.plan_setzen(AUFTRAG_PLATZ_ZWEITER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(3))
	var antwort: Array = []
	_adapter.fertig.connect(func(id: int, _e: StringName, daten: PackedByteArray) -> void:
		if id == 1:
			antwort.append(daten))

	var e: LadePipeline.Ergebnis = _neu_laden()

	assert_int((antwort[0] as PackedByteArray).size()).is_equal(16)
	assert_bool(e.eintraege_fehlen()).is_true()
	assert_bool(e.import_geladen()).is_false()
