## Prüft die Zustände „Ohne Speicher“, „Gesperrt“, „Laden gescheitert“ und „Speicher voll“
## (Spielstand-Story 022; Spielstand AC-34 Teil, AC-35 Teil, AC-36; ADR-0002 §4, §17) gegen den
## FakeAdapter und die Ladepipeline.
extends GdUnitTestSuite

const FRIST_MS: int = 5000


class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _pipeline: LadePipeline
var _schreiber: PlatzSchreiber
var _journal: Journal


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()


func _laden(erste_id: int = 500) -> LadePipeline.Ergebnis:
	_pipeline = LadePipeline.new(_adapter, StubPruefer.new(), erste_id)
	_pipeline.starten()
	var e: LadePipeline.Ergebnis = _pipeline.ergebnis()
	_spielstand.laden_auswerten(e)
	return e


func _bauen(generation: int) -> void:
	_schreiber = _spielstand.platz_schreiber_bauen(_adapter, StFixture.uhr(), FRIST_MS, generation,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	_journal = _spielstand.journal_bauen(_adapter, generation, SicherungRegeln.UNGUELTIG,
			SicherungRegeln.UNGUELTIG)


func _abschnitte() -> Dictionary:
	return {"x": PlatzFormat.Abschnitt.new(1, {"a": 1})}


func _schreibversuche() -> Array[int]:
	var ids: Array[int] = []
	ids.append(_schreiber.schreiben(_abschnitte(), PlatzKopf.new()))
	ids.append(_journal.anhaengen(0, JournalFixture.kommando(0)))
	return ids


func _export_gelingt() -> bool:
	var export: SpielstandExport = SpielstandExport.new()
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	var bytes: PackedByteArray = PlatzFormat.bauen(kopf, StFixture.abschnitte(false), StFixture.uhr()).bytes
	export.platz_merken(&"A", bytes, 0)
	return export.hat_gueltigen_platz() and export.exportieren().size() > 0


# SpeicherStatus: Rangfolge

func test_status_rangfolge_ist_ohne_speicher_gesperrt_voll_nicht_gesichert() -> void:
	assert_int(SpeicherStatus.auswerten(true, true, true, true)).is_equal(SpeicherStatus.Wert.OHNE_SPEICHER)
	assert_int(SpeicherStatus.auswerten(false, true, true, true)).is_equal(SpeicherStatus.Wert.GESPERRT)
	assert_int(SpeicherStatus.auswerten(false, false, true, true)).is_equal(SpeicherStatus.Wert.SPEICHER_VOLL)
	assert_int(SpeicherStatus.auswerten(false, false, false, true)).is_equal(SpeicherStatus.Wert.NICHT_GESICHERT)
	assert_int(SpeicherStatus.auswerten(false, false, false, false)).is_equal(SpeicherStatus.Wert.GESICHERT)


# AC-34 (Teil): leerer FS meldet leer ohne Fehler

func test_leerer_fs_meldet_leer_und_der_spielstand_darf_schreiben() -> void:
	# Act
	var e: LadePipeline.Ergebnis = _laden()
	_bauen(e.generation)

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.LEER)
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.GESICHERT)
	assert_bool(_spielstand.schreiben_gesperrt()).is_false()
	assert_int(_schreiber.schreiben(_abschnitte(), PlatzKopf.new())).is_greater(0)


# AC-34 (Teil): FS ohne Datenbank

func test_fs_ohne_datenbank_endet_mit_l10_und_schreibt_nie() -> void:
	# Arrange
	_adapter = FakeAdapter.ohne_datenbank()

	# Act
	var e: LadePipeline.Ergebnis = _laden()
	_bauen(0)
	var ids: Array[int] = _schreibversuche()

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT)
	assert_str(String(e.ursache)).is_equal("keine_datenbank")
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.OHNE_SPEICHER)
	assert_array(ids).is_equal([-1, -1] as Array[int])
	assert_int(_adapter.schreibvorgaenge()).is_equal(0)
	assert_int(_adapter.protokoll().size()).is_equal(0)
	assert_bool(_export_gelingt()).is_true()


# §17: Wiederholungsweg

func test_zweimal_gescheitertes_beanspruchen_setzt_l10_mit_ursache_und_schliesst_einmal() -> void:
	# Arrange: ID 500 beanspruchen, 501 öffnen, 502 beanspruchen
	_adapter.plan_setzen(500, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))
	_adapter.plan_setzen(502, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))

	# Act
	var e: LadePipeline.Ergebnis = _laden()
	_bauen(0)
	var ids: Array[int] = _schreibversuche()

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT)
	assert_str(String(e.ursache)).is_equal("beanspruchen_gescheitert")
	assert_int(_adapter.schliessen_zahl()).is_equal(1)
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.OHNE_SPEICHER)
	assert_array(ids).is_equal([-1, -1] as Array[int])
	for z: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		assert_bool(z.art == FakeAdapter.ART_LESEN_ALLE).is_false()
	assert_int(_adapter.schreibvorgaenge()).is_equal(0)


func test_gelingt_der_zweite_versuch_laedt_die_welt_normal() -> void:
	# Arrange
	_adapter.plan_setzen(500, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))

	# Act
	var e: LadePipeline.Ergebnis = _laden()

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.LEER)
	assert_int(e.generation).is_greater(0)
	assert_int(_adapter.schliessen_zahl()).is_equal(1)
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.GESICHERT)


# AC-35 (Teil): Speicher voll hat Vorrang vor Nicht gesichert

func test_quota_fehler_beim_platz_meldet_speicher_voll_vor_nicht_gesichert() -> void:
	# Arrange
	var e: LadePipeline.Ergebnis = _laden()
	_bauen(e.generation)
	_adapter.plan_setzen(_schreiber.naechste_auftrag_id(),
			FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SPEICHER_VOLL))

	# Act
	_schreiber.schreiben(_abschnitte(), PlatzKopf.new())

	# Assert
	assert_bool(_schreiber.nicht_gesichert()).is_true()
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.SPEICHER_VOLL)


func test_ein_bestaetigter_platz_nimmt_speicher_voll_zurueck() -> void:
	# Arrange
	var e: LadePipeline.Ergebnis = _laden()
	_bauen(e.generation)
	_adapter.plan_setzen(_schreiber.naechste_auftrag_id(),
			FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SPEICHER_VOLL))
	_schreiber.schreiben(_abschnitte(), PlatzKopf.new())

	# Act
	_schreiber.schreiben(_abschnitte(), PlatzKopf.new())

	# Assert
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.GESICHERT)


# AC-36: Gesperrt

func test_gesperrt_nach_hoeherem_waechter_schreibt_nichts_mehr_und_export_gelingt() -> void:
	# Arrange: ein anderer Tab beansprucht Generation 1; dieser Tab schreibt mit Generation 0
	_adapter.beanspruchen(900, false)
	var basis: int = _adapter.schreibvorgaenge()
	_bauen(0)

	# Act: der Platzversuch trifft den höheren Wächter
	_schreiber.schreiben(_abschnitte(), PlatzKopf.new())
	var vorher: int = _adapter.protokoll().size()
	var ids: Array[int] = _schreibversuche()

	# Assert
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.GESPERRT)
	assert_array(ids).is_equal([-1, -1] as Array[int])
	assert_int(_adapter.protokoll().size()).is_equal(vorher)
	assert_int(_adapter.schreibvorgaenge()).is_equal(basis)
	assert_bool(_export_gelingt()).is_true()


func test_gesperrt_nach_woanders_geoeffnet_im_journal() -> void:
	# Arrange
	_adapter.beanspruchen(900, false)
	_bauen(0)

	# Act
	_journal.anhaengen(0, JournalFixture.kommando(0))

	# Assert
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.GESPERRT)
	assert_int(_schreiber.schreiben(_abschnitte(), PlatzKopf.new())).is_equal(-1)


# AC-36: Laden gescheitert

func test_laden_gescheitert_schreibt_nichts_und_der_export_gelingt() -> void:
	# Arrange: Platz A mit Müll
	_adapter.beanspruchen(900, false)
	_adapter.schreiben(901, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(),
			PackedByteArray([1, 2, 3]), 1)

	# Act
	var e: LadePipeline.Ergebnis = _laden()
	var vorher: int = _adapter.schreibvorgaenge()
	_bauen(e.generation)
	var ids: Array[int] = _schreibversuche()

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.BESCHAEDIGT)
	assert_bool(_spielstand.schreiben_gesperrt()).is_true()
	assert_array(ids).is_equal([-1, -1] as Array[int])
	assert_int(_adapter.schreibvorgaenge()).is_equal(vorher)
	assert_bool(_export_gelingt()).is_true()


func test_nach_bestaetigter_neuer_welt_ist_laden_gescheitert_vorbei() -> void:
	# Arrange
	_adapter.beanspruchen(900, false)
	_adapter.schreiben(901, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(),
			PackedByteArray([1, 2, 3]), 1)
	var e: LadePipeline.Ergebnis = _laden()
	_bauen(e.generation)

	# Act
	_spielstand.welt_bestaetigt()

	# Assert
	assert_bool(_spielstand.schreiben_gesperrt()).is_false()
	assert_int(_schreiber.schreiben(_abschnitte(), PlatzKopf.new())).is_greater(0)
