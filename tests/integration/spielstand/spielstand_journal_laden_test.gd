## Story spielstand/051, AC-4 bis AC-6: Die Ladepipeline liest das Journal nach Platzwahl und Migration (ADR-0002 §9
## Schritt 6) und der [LadeStand] trägt die Einträge, die nach dem Platz gelten. Reine Logik gegen [FakeAdapter].
extends GdUnitTestSuite

const LOG_ENDE: int = 5
const BASIS: int = 3
const ZEIT_S: int = 1000


class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _id: int


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_id = 500


func _schreiben(store: StringName, schluessel: PackedByteArray, wert: PackedByteArray) -> void:
	_id += 1
	_adapter.schreiben(_id, store, schluessel, wert, 0)


# Platz A mit Abschnitt `kern`, der die Log-Grenzen trägt.
func _platz(generation: int = BASIS) -> void:
	var kern: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(kern, 0, Besitz.new(), EreignisWarteschlange.new(), LOG_ENDE, LOG_ENDE, 7, ZufallZustand.new())
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.generation = generation
	kopf.journal_basis = BASIS
	kopf.sicherungsnummer = 1
	var bytes: PackedByteArray = PlatzFormat.bauen(kopf,
			{"kern": PlatzFormat.Abschnitt.new(KernAbschnitt.VERSION, kern.werte())}, StFixture.uhr()).bytes
	_schreiben(AdapterFormat.STORE_PLAETZE, AdapterFormat.text_schluessel("A"), bytes)


func _kommando(eingriff_id: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = &"probe"
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = ZEIT_S
	k.eingriff_id = eingriff_id
	return k


func _eintrag(log_index: int, generation: int) -> void:
	_schreiben(AdapterFormat.STORE_JOURNAL, AdapterFormat.journal_schluessel(log_index, generation),
			Journal.eintrag_bauen(log_index, generation, _kommando(log_index)))


func _beschaedigt(log_index: int, generation: int, bytes: PackedByteArray = PackedByteArray([1, 2, 3])) -> void:
	_schreiben(AdapterFormat.STORE_JOURNAL, AdapterFormat.journal_schluessel(log_index, generation), bytes)


func _laden() -> LadePipeline.Ergebnis:
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, StubPruefer.new())
	pipeline.abschnitte_setzen([] as Array[AbschnittMigration.Fachabschnitt], {})
	pipeline.starten()
	return pipeline.ergebnis()


# `[log_index, generation]` der Einträge, die der Kern einspielen würde.
func _wirksam() -> Array:
	var e: LadePipeline.Ergebnis = _laden()
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	var stand: LadeStand = _spielstand.lade_stand_bauen(e)
	assert_int(stand.log_ende).is_equal(LOG_ENDE)
	var liste: Array = []
	for eintrag: JournalWiedergabe.Eintrag in JournalWiedergabe.auswaehlen(
			stand.eintraege, stand.log_ende, stand.kopf.journal_basis):
		liste.append([eintrag.log_index, eintrag.generation])
	return liste


# AC-4

func test_leeres_journal_ergibt_keine_eintraege() -> void:
	_platz()
	assert_array(_wirksam()).is_empty()


func test_eintraege_ab_log_ende_und_basis_gelten_in_reihenfolge() -> void:
	_platz()
	_eintrag(6, 3)
	_eintrag(5, 3)
	_eintrag(4, 3)
	_eintrag(7, 2)
	assert_array(_wirksam()).is_equal([[5, 3], [6, 3]])


func test_je_log_index_gilt_die_hoehere_generation() -> void:
	_platz()
	_eintrag(5, 3)
	_eintrag(5, 4)
	assert_array(_wirksam()).is_equal([[5, 4]])


func test_journal_wird_nach_den_plaetzen_und_nur_bei_gewaehltem_platz_gelesen() -> void:
	_eintrag(5, 3)
	var e: LadePipeline.Ergebnis = _laden()
	assert_int(e.status).is_equal(LadePipeline.Status.LEER)
	assert_array(e.journal).is_empty()


func test_gescheitertes_journal_lesen_ist_kein_leeres_journal() -> void:
	_platz()
	_eintrag(5, 3)
	# Aufträge der Pipeline: 1 Beanspruchen, 2 Plätze, 3 klein, 4 Journal.
	_adapter.plan_setzen(4, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))
	var e: LadePipeline.Ergebnis = _laden()
	assert_int(e.status).is_equal(LadePipeline.Status.LESEN_GESCHEITERT)
	assert_object(e.platz).is_null()


# AC-5

func test_beschaedigter_eintrag_schneidet_dort_ab() -> void:
	_platz()
	_eintrag(5, 3)
	_beschaedigt(6, 3)
	_eintrag(7, 3)
	assert_array(_wirksam()).is_equal([[5, 3]])


func test_gekippter_wert_und_fremder_kopf_gelten_als_beschaedigt() -> void:
	_platz()
	_eintrag(5, 3)
	var fremd: PackedByteArray = Journal.eintrag_bauen(9, 3, _kommando(9))
	_beschaedigt(6, 3, fremd)
	assert_array(_wirksam()).is_equal([[5, 3]])


func test_beschaedigter_eintrag_vor_dem_log_ende_oder_unter_der_basis_stoert_nicht() -> void:
	_platz()
	_beschaedigt(4, 3)
	_beschaedigt(5, 2)
	_eintrag(5, 3)
	assert_array(_wirksam()).is_equal([[5, 3]])


# Nach dem Abschneiden bei 6 begann Generation 4 dort neu; der alte Rest (6 beschädigt, 7) kommt nicht zurück.
func test_abgeschnittener_rest_kommt_nach_einem_neuen_eintrag_nicht_zurueck() -> void:
	_platz()
	_eintrag(5, 3)
	_beschaedigt(6, 3)
	_eintrag(7, 3)
	_eintrag(6, 4)
	assert_array(_wirksam()).is_equal([[5, 3], [6, 4]])


# AC-6

func test_marken_im_journal_sind_keine_eintraege() -> void:
	_platz()
	_eintrag(5, 3)
	_schreiben(AdapterFormat.STORE_JOURNAL, AdapterFormat.text_schluessel(AdapterFormat.SCHLUESSEL_IMPORT_GELADEN),
			AdapterFormat.int_zu_bytes(BASIS))
	_schreiben(AdapterFormat.STORE_JOURNAL, AdapterFormat.text_schluessel(AdapterFormat.SCHLUESSEL_ERSETZEN_OFFEN),
			AdapterFormat.int_zu_bytes(BASIS))
	assert_array(_wirksam()).is_equal([[5, 3]])


func test_marke_zwischenstand_hier_kommt_unveraendert_im_stand_an() -> void:
	_platz()
	var k: Kommando = _kommando(5)
	k.nutzdaten[ZwischenstandAblauf.NUTZ_MARKE] = 172_800
	_schreiben(AdapterFormat.STORE_JOURNAL, AdapterFormat.journal_schluessel(5, 3), Journal.eintrag_bauen(5, 3, k))
	var stand: LadeStand = _spielstand.lade_stand_bauen(_laden())
	assert_int(JournalWiedergabe.kommando_lesen(stand.eintraege[0].baum).nutzdaten[ZwischenstandAblauf.NUTZ_MARKE]) \
			.is_equal(172_800)


# Abgebrochenes Ersetzen (§18): Der neue Platz gilt, die alten Einträge tragen eine kleinere Generation.
func test_offenes_ersetzen_spielt_kein_kommando_der_alten_welt_ein() -> void:
	_platz()
	_eintrag(5, 2)
	_eintrag(6, 2)
	_schreiben(AdapterFormat.STORE_JOURNAL, AdapterFormat.text_schluessel(AdapterFormat.SCHLUESSEL_ERSETZEN_OFFEN),
			AdapterFormat.int_zu_bytes(BASIS))
	var e: LadePipeline.Ergebnis = _laden()
	assert_bool(e.eintraege_fehlen()).is_true()
	assert_array(_spielstand.lade_stand_bauen(e).eintraege).is_empty()


func test_eintraege_eines_imports_gelten_nach_dem_neuladen() -> void:
	# Arrange: Ersetzen mit zwei Einträgen, eine ältere Welt liegt darunter
	_eintrag(90, 0)
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(_spielstand, _adapter, 7, 8)
	var pruefung: ImportPruefung = ErsetzenAufbau.pruefung(2)
	ersetzen.ersetzen(pruefung)

	# Act
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, StubPruefer.new())
	pipeline.starten()
	var e: LadePipeline.Ergebnis = pipeline.ergebnis()

	# Assert
	assert_bool(e.import_geladen()).is_true()
	assert_int(e.journal.size()).is_equal(2)
	for eintrag: JournalWiedergabe.Eintrag in e.journal:
		assert_bool(eintrag.ok).is_true()
		assert_int(eintrag.generation).is_equal(e.platz.journal_basis)
