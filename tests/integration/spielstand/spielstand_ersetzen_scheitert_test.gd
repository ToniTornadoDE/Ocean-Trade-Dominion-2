## Prüft das gescheiterte Ersetzen (Spielstand-Story 020; GDD AC-32, Edge Cases; ADR-0002 §18):
## Neuladen nach dem ersten Platz, Marke `ersetzen_offen` über das Neuladen, `eintraege_fehlen`,
## `woanders_geoeffnet` und der Wächter in `FakeAdapter.journal_ersetzen`. Reine Logik gegen
## FakeAdapter; das Neuladen ist hier ein Signal.
extends GdUnitTestSuite

const ALT_NUMMER_A: int = 7
const ALT_NUMMER_B: int = 8
const ALTER_EINTRAG_LOG_INDEX: int = 40
## Auftrags-IDs des Ablaufs: 2 Beanspruchen, 3 erster Platz, 4 zweiter Platz, 5 Journal.
const AUFTRAG_BEANSPRUCHEN: int = 2
const AUFTRAG_PLATZ_ERSTER: int = 3
const AUFTRAG_PLATZ_ZWEITER: int = 4
const AUFTRAG_JOURNAL: int = 5
const FREMDER_AUFTRAG: int = 900


class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _ersetzen: SpielstandErsetzen
var _ereignisse: Array[StringName]
var _fremd_ausgeloest: bool


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_ereignisse = []
	_fremd_ausgeloest = false
	# Alter lokaler Stand: beide Plätze Generation 0, ein altes Journal-Eintrag.
	_adapter.schreiben(500, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), _alter_platz(ALT_NUMMER_A), 0)
	_adapter.schreiben(501, AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer(), _alter_platz(ALT_NUMMER_B), 0)
	_adapter.schreiben(502, AdapterFormat.STORE_JOURNAL,
			AdapterFormat.journal_schluessel(ALTER_EINTRAG_LOG_INDEX, 0), PackedByteArray([1]), 0)
	_ersetzen = _neues_ersetzen(ALT_NUMMER_A, ALT_NUMMER_B)


func _neues_ersetzen(a: int, b: int) -> SpielstandErsetzen:
	var e: SpielstandErsetzen = SpielstandErsetzen.new(_spielstand, _adapter, a, b)
	e.ersetzt.connect(func(_id: int, ergebnis: StringName) -> void: _ereignisse.append(ergebnis))
	e.neu_laden_angefordert.connect(func() -> void: _ereignisse.append(&"neu_laden"))
	return e


func _alter_platz(nummer: int) -> PackedByteArray:
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.sicherungsnummer = nummer
	kopf.generation = 0
	return PlatzFormat.bauen(kopf, {"x": PlatzFormat.Abschnitt.new(1, {"a": nummer})}, StFixture.uhr()).bytes


# Ein anderes Fenster beansprucht (mit Marke) in dem Moment, in dem Auftrag [param nach_auftrag]
# fertig ist; es steht in der Schlange vor dem nächsten Schritt des Ersetzens.
func _fremdes_fenster_nach(nach_auftrag: int) -> void:
	_adapter.fertig.connect(func(id: int, _e: StringName, _d: PackedByteArray) -> void:
		if id == nach_auftrag and not _fremd_ausgeloest:
			_fremd_ausgeloest = true
			_adapter.beanspruchen(FREMDER_AUFTRAG, true))


func _neu_laden() -> LadePipeline.Ergebnis:
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, StubPruefer.new())
	pipeline.starten()
	return pipeline.ergebnis()


func _marke_da() -> bool:
	return _adapter.hat_schluessel(AdapterFormat.STORE_JOURNAL,
			AdapterFormat.text_schluessel(AdapterFormat.SCHLUESSEL_ERSETZEN_OFFEN))


func _block_eintrag_da(log_index: int, generation: int) -> bool:
	return _adapter.hat_schluessel(AdapterFormat.STORE_JOURNAL,
			AdapterFormat.journal_schluessel(log_index, generation))


func _platz(name: String) -> LadePipeline.GelesenerPlatz:
	return LadePipeline.platz_pruefen(StringName(name),
			_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer()))


# AC-32: Abbruch nach dem ersten Platz

func test_abbruch_nach_dem_ersten_platz_meldet_gescheitert_dann_neu_laden() -> void:
	# Arrange
	_adapter.plan_setzen(AUFTRAG_PLATZ_ZWEITER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))

	# Act
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(3))

	# Assert
	assert_array(_ereignisse).is_equal([&"gescheitert", &"neu_laden"])
	assert_bool(_ersetzen.offen()).is_false()
	assert_bool(_marke_da()).is_true()


func test_nach_abbruch_gilt_der_importierte_platz_und_eintraege_fehlen() -> void:
	# Arrange
	_adapter.plan_setzen(AUFTRAG_PLATZ_ZWEITER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(3))

	# Act (das Neuladen)
	var e: LadePipeline.Ergebnis = _neu_laden()

	# Assert: A trägt den Block (Nummer 9, Generation 1), B noch den alten Stand
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_int(e.platz.sicherungsnummer).is_equal(ALT_NUMMER_B + 1)
	assert_int(e.platz.generation).is_equal(1)
	assert_int(_platz("B").sicherungsnummer).is_equal(ALT_NUMMER_B)
	assert_bool(e.eintraege_fehlen()).is_true()
	for i: int in 3:
		assert_bool(_block_eintrag_da(i, 1)).is_false()
	assert_bool(_marke_da()).is_false()


func test_naechste_sicherung_ueberschreibt_den_alten_platz_und_neuer_import_bringt_eintraege() -> void:
	# Arrange: Abbruch, Neuladen (Nummern jetzt A 9, B 8)
	_adapter.plan_setzen(AUFTRAG_PLATZ_ZWEITER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(3))
	_neu_laden()
	var nummern: Array[int] = [ALT_NUMMER_B + 1, ALT_NUMMER_B]

	# Assert (Folge 1): die nächste Sicherung trifft den alten Platz B
	assert_int(SicherungRegeln.platz_waehlen(nummern)).is_equal(1)

	# Act (Folge 2): derselbe Block noch einmal
	_ereignisse.clear()
	var zweites: SpielstandErsetzen = _neues_ersetzen(nummern[0], nummern[1])
	zweites.ersetzen(ErsetzenAufbau.pruefung(3))

	# Assert
	assert_array(_ereignisse).is_equal([&"ok", &"neu_laden"])
	var e: LadePipeline.Ergebnis = _neu_laden()
	assert_bool(e.eintraege_fehlen()).is_false()
	assert_int(e.marke_generation).is_equal(-1)
	for i: int in 3:
		assert_bool(_block_eintrag_da(i, e.generation - 1)).is_true()


# AC-32: Journal-Transaktion scheitert

func test_scheitern_der_journal_transaktion_meldet_neu_laden_und_eintraege_fehlen() -> void:
	# Arrange
	_adapter.plan_setzen(AUFTRAG_JOURNAL, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))

	# Act
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(2))
	var e: LadePipeline.Ergebnis = _neu_laden()

	# Assert: beide Plätze tragen den Block, das alte Journal bleibt
	assert_array(_ereignisse).is_equal([&"gescheitert", &"neu_laden"])
	assert_int(_platz("A").generation).is_equal(1)
	assert_int(_platz("B").generation).is_equal(1)
	assert_bool(e.eintraege_fehlen()).is_true()
	assert_bool(_block_eintrag_da(0, 1)).is_false()
	assert_bool(_block_eintrag_da(ALTER_EINTRAG_LOG_INDEX, 0)).is_true()


func test_unlesbarer_block_eintrag_nach_beiden_plaetzen_verlangt_neu_laden() -> void:
	# Arrange
	var pruefung: ImportPruefung = ErsetzenAufbau.pruefung(2)
	pruefung.eintraege[1] = PackedByteArray([1, 2, 3])

	# Act
	_ersetzen.ersetzen(pruefung)

	# Assert
	assert_array(_ereignisse).is_equal([&"gescheitert", &"neu_laden"])
	assert_bool(_neu_laden().eintraege_fehlen()).is_true()


# Scheitern des ersten Platzes: die alte Welt bleibt

func test_scheitern_des_ersten_platzes_laedt_nicht_neu_und_meldet_nichts() -> void:
	# Arrange
	_adapter.plan_setzen(AUFTRAG_PLATZ_ERSTER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))

	# Act
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(3))
	var e: LadePipeline.Ergebnis = _neu_laden()

	# Assert: Marke bestand, aber der gewählte Platz trägt ihre Generation nicht
	assert_array(_ereignisse).is_equal([&"gescheitert"])
	assert_int(e.marke_generation).is_equal(1)
	assert_int(e.platz.generation).is_equal(0)
	assert_bool(e.eintraege_fehlen()).is_false()


func test_block_ohne_eintraege_scheitert_ohne_marke_und_ohne_meldung() -> void:
	# Arrange
	_adapter.plan_setzen(AUFTRAG_PLATZ_ZWEITER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))

	# Act
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(0))
	var e: LadePipeline.Ergebnis = _neu_laden()

	# Assert
	assert_array(_ereignisse).is_equal([&"gescheitert", &"neu_laden"])
	assert_int(e.marke_generation).is_equal(-1)
	assert_bool(e.eintraege_fehlen()).is_false()


# eintraege_fehlen nur bei gewähltem Platz

func test_eintraege_fehlen_ist_falsch_ohne_gewaehlten_platz() -> void:
	# Arrange
	var e: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	e.status = LadePipeline.Status.BESCHAEDIGT
	e.marke_generation = 1

	# Act / Assert
	assert_bool(e.eintraege_fehlen()).is_false()


# woanders_geoeffnet im Ersetzen-Ablauf (offener Punkt aus dem Review zu Story 019)

func test_woanders_geoeffnet_beim_ersten_platz_endet_ohne_neu_laden() -> void:
	# Arrange: ein anderes Fenster beansprucht, bevor der erste Platz schreibt
	_fremdes_fenster_nach(AUFTRAG_BEANSPRUCHEN)

	# Act
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(2))

	# Assert
	assert_array(_ereignisse).is_equal([&"woanders_geoeffnet"])
	assert_bool(_ersetzen.offen()).is_false()
	assert_int(_platz("A").generation).is_equal(0)


func test_woanders_geoeffnet_in_der_journal_transaktion_laesst_alten_stand_und_laedt_nicht_neu() -> void:
	# Arrange: das andere Fenster beansprucht nach dem zweiten Platz
	_fremdes_fenster_nach(AUFTRAG_PLATZ_ZWEITER)

	# Act
	_ersetzen.ersetzen(ErsetzenAufbau.pruefung(2))

	# Assert: das andere Fenster besitzt den Speicher; das alte Journal ist unberührt
	assert_array(_ereignisse).is_equal([&"woanders_geoeffnet"])
	assert_bool(_ersetzen.offen()).is_false()
	assert_bool(_block_eintrag_da(ALTER_EINTRAG_LOG_INDEX, 0)).is_true()
	assert_bool(_block_eintrag_da(0, 1)).is_false()


# Wächter in FakeAdapter.journal_ersetzen (offener Punkt aus dem Review zu Story 019)

func test_fake_journal_ersetzen_mit_alter_generation_bricht_ab_und_rollt_nichts_ein() -> void:
	# Arrange: zwei Beanspruchen mit Marke; die zweite Generation (2) ist der Wächter
	_adapter.beanspruchen(600, true)
	_adapter.beanspruchen(601, true)
	var ergebnisse: Array[StringName] = []
	_adapter.fertig.connect(func(id: int, e: StringName, _d: PackedByteArray) -> void:
		if id == 602:
			ergebnisse.append(e))
	var neu_schluessel: Array[PackedByteArray] = [AdapterFormat.journal_schluessel(0, 1)]
	var neu_werte: Array[PackedByteArray] = [PackedByteArray([9])]

	# Act: Generation 1 ist kleiner als der Wächter 2
	_adapter.journal_ersetzen(602, neu_schluessel, neu_werte, 1)

	# Assert
	assert_array(ergebnisse).is_equal([FakeAdapter.WOANDERS_GEOEFFNET])
	assert_bool(_marke_da()).is_true()
	assert_bool(_block_eintrag_da(ALTER_EINTRAG_LOG_INDEX, 0)).is_true()
	assert_bool(_block_eintrag_da(0, 1)).is_false()


func test_fake_journal_ersetzen_mit_aktueller_generation_gelingt_und_loescht_marke() -> void:
	# Arrange
	_adapter.beanspruchen(600, true)
	var ergebnisse: Array[StringName] = []
	_adapter.fertig.connect(func(id: int, e: StringName, _d: PackedByteArray) -> void:
		if id == 602:
			ergebnisse.append(e))
	var neu_schluessel: Array[PackedByteArray] = [AdapterFormat.journal_schluessel(0, 1)]
	var neu_werte: Array[PackedByteArray] = [PackedByteArray([9])]

	# Act
	_adapter.journal_ersetzen(602, neu_schluessel, neu_werte, 1)

	# Assert
	assert_array(ergebnisse).is_equal([FakeAdapter.OK])
	assert_bool(_marke_da()).is_false()
	assert_bool(_block_eintrag_da(ALTER_EINTRAG_LOG_INDEX, 0)).is_false()
	assert_bool(_block_eintrag_da(0, 1)).is_true()
