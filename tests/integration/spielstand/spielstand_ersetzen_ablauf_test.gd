## Prüft das Ersetzen: Ablauf mit neuer Generation (Spielstand-Story 019; GDD AC-31, Regel 17;
## ADR-0002 §13, §18). Reine Logik gegen FakeAdapter; das Neuladen ist hier ein Signal.
extends GdUnitTestSuite

const BLOCK_UHR_S: int = 1797163200
const GERAET_UHR_S: int = 1900000000


class StubSystem extends AbschnittMigration.Fachabschnitt:
	var _schluessel: StringName
	var _version: int

	func _init(schluessel_: StringName, version_: int) -> void:
		_schluessel = schluessel_
		_version = version_

	func schluessel() -> StringName:
		return _schluessel

	func version() -> int:
		return _version

	func migrieren(_von_version: int, wert: Variant) -> Variant:
		return wert


class StubQuelle extends EigenabschnittQuelle:
	var _schluessel: StringName

	func _init(schluessel_: StringName) -> void:
		_schluessel = schluessel_

	func schluessel() -> StringName:
		return _schluessel

	func version() -> int:
		return 1

	func wert_lesen() -> Variant:
		return null

	func migrieren(_von: int, wert: Variant) -> Variant:
		return wert

	func leer() -> Variant:
		return {}

	func neue_welt_wert() -> Variant:
		return null

	func laden(_wert: Variant) -> void:
		pass


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _ersetzen: SpielstandErsetzen
var _ergebnisse: Array[StringName]
var _neu_geladen: int


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_ersetzen = SpielstandErsetzen.new(_spielstand, _adapter, 7, 8)
	_ergebnisse = []
	_neu_geladen = 0
	_ersetzen.ersetzt.connect(func(_id: int, e: StringName) -> void: _ergebnisse.append(e))
	_ersetzen.neu_laden_angefordert.connect(func() -> void: _neu_geladen += 1)


func _pruefung(anzahl_eintraege: int) -> ImportPruefung:
	var lokal: SpielstandExport = SpielstandExport.new()
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	var abschnitte: Dictionary = StFixture.abschnitte(false)
	abschnitte["kern"] = StFixture.kern_abschnitt()
	var platz: PackedByteArray = PlatzFormat.bauen(kopf, abschnitte, FakeUhr.new(BLOCK_UHR_S)).bytes
	var quelle: SpielstandExport = SpielstandExport.new()
	quelle.platz_merken(&"A", platz, 0)
	for i: int in anzahl_eintraege:
		quelle.eintrag_merken(i, kopf.journal_basis,
				Journal.eintrag_bauen(i, kopf.journal_basis, JournalFixture.kommando(i)))
	var systeme: Array[AbschnittMigration.Fachabschnitt] = [StubSystem.new(&"alpha", 2), StubSystem.new(&"beta", 1)]
	var quellen: Dictionary = {}
	for k: StringName in [&"messung", &"logbuch", &"einstieg"]:
		quellen[k] = StubQuelle.new(k)
	return lokal.importieren_pruefen(quelle.exportieren(), systeme, quellen)


func _platz_lesen(name: String) -> LadePipeline.GelesenerPlatz:
	return LadePipeline.platz_pruefen(StringName(name),
			_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer()))


func _arten() -> Array[StringName]:
	var arten: Array[StringName] = []
	for e: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		arten.append(e.art)
	return arten


func _marke() -> bool:
	return _adapter.hat_schluessel(AdapterFormat.STORE_JOURNAL,
			AdapterFormat.text_schluessel(AdapterFormat.SCHLUESSEL_ERSETZEN_OFFEN))


func _eintrags_schluessel() -> Array[PackedByteArray]:
	var antworten: Array[AdapterFormat.LesenAntwort] = []
	var gelesen: Array[PackedByteArray] = []
	_adapter.fertig.connect(func(_i: int, _e: StringName, d: PackedByteArray) -> void:
		antworten.append(AdapterFormat.antwort_lesen(d)))
	_adapter.lesen_alle(999, AdapterFormat.STORE_JOURNAL)
	gelesen.append_array(antworten[0].schluessel)
	return gelesen


# AC-31: Reihenfolge im Protokoll, Nummern 9 und 10

func test_reihenfolge_generation_platz_a_platz_b_journal_dann_neuladen() -> void:
	# Arrange
	var pruefung: ImportPruefung = _pruefung(3)

	# Act
	var id: int = _ersetzen.ersetzen(pruefung)

	# Assert
	assert_int(id).is_greater(0)
	assert_array(_arten()).is_equal([&"beanspruchen", &"schreiben", &"schreiben", &"journal_ersetzen"])
	var protokoll: Array[FakeAdapter.ProtokollEintrag] = _adapter.protokoll()
	assert_str(String(protokoll[1].store)).is_equal("plaetze")
	assert_str(String(protokoll[2].store)).is_equal("plaetze")
	assert_str(String(protokoll[3].store)).is_equal("journal")
	assert_array(_ergebnisse).is_equal([&"ok"])
	assert_int(_neu_geladen).is_equal(1)
	assert_bool(_ersetzen.offen()).is_false()


func test_platz_a_traegt_nummer_9_platz_b_nummer_10_mit_neuer_generation() -> void:
	# Arrange / Act
	_ersetzen.ersetzen(_pruefung(1))

	# Assert
	var a: LadePipeline.GelesenerPlatz = _platz_lesen("A")
	var b: LadePipeline.GelesenerPlatz = _platz_lesen("B")
	assert_object(a).is_not_null()
	assert_object(b).is_not_null()
	assert_int(a.sicherungsnummer).is_equal(9)
	assert_int(b.sicherungsnummer).is_equal(10)
	assert_int(a.generation).is_equal(1)
	assert_int(b.generation).is_equal(1)
	assert_int(a.journal_basis).is_equal(1)
	assert_int(b.journal_basis).is_equal(1)


# AC-31 (Sicherungszeit)

func test_beide_plaetze_tragen_die_sicherungszeit_des_blocks_nicht_der_geraeteuhr() -> void:
	# Arrange
	var pruefung: ImportPruefung = _pruefung(1)

	# Act (die Geräteuhr U zeigt eine andere Zeit; der Ablauf liest sie nie)
	var uhr: FakeUhr = FakeUhr.new(GERAET_UHR_S)
	_ersetzen.ersetzen(pruefung)

	# Assert
	assert_int(uhr.jetzt_s()).is_not_equal(BLOCK_UHR_S)
	assert_int(_platz_lesen("A").sicherungszeit).is_equal(BLOCK_UHR_S)
	assert_int(_platz_lesen("B").sicherungszeit).is_equal(BLOCK_UHR_S)
	assert_int(_platz_lesen("A").spielzeit).is_equal(pruefung.import_spielzeit)


# Journal-Transaktion

func test_journal_transaktion_loescht_altes_journal_und_stempelt_neue_generation() -> void:
	# Arrange: altes Journal (Generation 0 zählt als vorhanden) und fremde Marke
	_adapter.schreiben(500, AdapterFormat.STORE_JOURNAL, AdapterFormat.journal_schluessel(40, 0),
			PackedByteArray([1]), 0)

	# Act
	_ersetzen.ersetzen(_pruefung(3))

	# Assert
	var schluessel: Array[PackedByteArray] = _eintrags_schluessel()
	assert_int(schluessel.size()).is_equal(3)
	for i: int in 3:
		assert_array(schluessel[i]).is_equal(AdapterFormat.journal_schluessel(i, 1))
		var wert: PackedByteArray = _adapter.wert_lesen(AdapterFormat.STORE_JOURNAL, schluessel[i])
		var eintrag: Journal.Eintrag = Journal.eintrag_lesen(wert)
		assert_bool(eintrag.ok).is_true()
		assert_int(eintrag.generation).is_equal(1)
		assert_int(eintrag.log_index).is_equal(i)
		assert_str(String(eintrag.kommando["art"])).is_equal(String(JournalFixture.kommando(i).art))
	assert_bool(_marke()).is_false()


func test_marke_wird_nur_bei_mindestens_einem_eintrag_geschrieben_und_am_ende_geloescht() -> void:
	# Arrange: Journal-Transaktion scheitert, dann bleibt die Marke (Auftrag 5 = Journal)
	_adapter.plan_setzen(5, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))

	# Act
	_ersetzen.ersetzen(_pruefung(2))

	# Assert
	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	assert_int(_neu_geladen).is_equal(1)
	assert_bool(_marke()).is_true()


func test_ohne_eintraege_keine_marke_und_journal_wird_geleert() -> void:
	# Arrange / Act
	_ersetzen.ersetzen(_pruefung(0))

	# Assert
	assert_bool(_marke()).is_false()
	assert_int(_eintrags_schluessel().size()).is_equal(0)
	assert_array(_ergebnisse).is_equal([&"ok"])


# Wächter und Sperre

func test_gesperrter_spielstand_beginnt_nichts() -> void:
	# Arrange
	var ergebnis: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	ergebnis.status = LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT
	_spielstand.laden_auswerten(ergebnis)

	# Act
	var id: int = _ersetzen.ersetzen(_pruefung(1))

	# Assert
	assert_int(id).is_equal(-1)
	assert_int(_adapter.protokoll().size()).is_equal(0)


func test_zweites_ersetzen_waehrend_des_ersten_beginnt_nicht() -> void:
	# Arrange: das Beanspruchen schweigt
	_adapter.plan_setzen(2, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	var pruefung: ImportPruefung = _pruefung(1)

	# Act
	var erste: int = _ersetzen.ersetzen(pruefung)
	var zweite: int = _ersetzen.ersetzen(pruefung)

	# Assert
	assert_int(erste).is_greater(0)
	assert_int(zweite).is_equal(-1)
	assert_bool(_ersetzen.offen()).is_true()


func test_schon_geladener_block_darf_nicht_ersetzen() -> void:
	# Arrange
	var pruefung: ImportPruefung = _pruefung(1)
	pruefung.grund = ImportPruefung.Grund.SCHON_GELADEN

	# Act / Assert
	assert_int(_ersetzen.ersetzen(pruefung)).is_equal(-1)


# Fehlerpfad und Bündelformat der Brücke

func test_unlesbarer_block_eintrag_scheitert_ohne_journal_transaktion() -> void:
	# Arrange
	var pruefung: ImportPruefung = _pruefung(2)
	pruefung.eintraege[1] = PackedByteArray([1, 2, 3])

	# Act
	_ersetzen.ersetzen(pruefung)

	# Assert
	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	assert_int(_neu_geladen).is_equal(1)
	assert_bool(_arten().has(&"journal_ersetzen")).is_false()
	assert_bool(_ersetzen.offen()).is_false()


func test_paare_buendeln_schreibt_anzahl_und_laengen_big_endian() -> void:
	# Arrange
	var k: Array[PackedByteArray] = [PackedByteArray([1, 2]), PackedByteArray([3])]
	var w: Array[PackedByteArray] = [PackedByteArray([9]), PackedByteArray([7, 8, 6])]

	# Act
	var bytes: PackedByteArray = AdapterFormat.paare_buendeln(k, w)

	# Assert
	assert_array(bytes).is_equal([0, 0, 0, 2,
			0, 0, 0, 2, 1, 2, 0, 0, 0, 1, 9,
			0, 0, 0, 1, 3, 0, 0, 0, 3, 7, 8, 6])
