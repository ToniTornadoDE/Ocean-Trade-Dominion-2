## Prüft Import: Prüfen und Vergleich (Spielstand-Story 018; GDD AC-28 bis AC-30, Regel 16;
## ADR-0002 §13). Reine Byte-Logik gegen `export_st.lws`. Die Prüfung kennt keinen Adapter und
## kann strukturell nicht schreiben; die Tests belegen das mit dem Protokoll eines danebenstehenden
## FakeAdapters (nur Zählprobe) und damit, dass der lokale Stand nach der Prüfung unverändert ist.
extends GdUnitTestSuite

const EXPORT_PFAD: String = "res://tests/fixtures/spielstand/export_st.lws"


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
var _lokal: SpielstandExport
var _systeme: Array[AbschnittMigration.Fachabschnitt]
var _quellen: Dictionary


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_lokal = SpielstandExport.new()
	_systeme = [StubSystem.new(&"alpha", 2), StubSystem.new(&"beta", 1)]
	_quellen = {}
	for k: StringName in [&"messung", &"logbuch", &"einstieg"]:
		_quellen[k] = StubQuelle.new(k)


func _fixture() -> PackedByteArray:
	# Wie die Datei EXPORT_PFAD, aber mit Abschnitt `kern`: ohne ihn scheitert die Migration mit L5.
	var quelle: SpielstandExport = SpielstandExport.new()
	quelle.platz_merken(&"A", PlatzFormat.bauen(StFixture.kopf(), StFixture.abschnitte_mit_kern(), StFixture.uhr()).bytes, 0)
	return quelle.exportieren()


func _pruefen(block: PackedByteArray) -> ImportPruefung:
	return _lokal.importieren_pruefen(block, _systeme, _quellen)


func _platz(nummer: int, sekunde: int) -> PackedByteArray:
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.sicherungsnummer = nummer
	var abschnitte: Dictionary = StFixture.abschnitte(false)
	abschnitte["kern"] = StFixture.kern_abschnitt()
	return PlatzFormat.bauen(kopf, abschnitte, FakeUhr.new(sekunde)).bytes


func _lokal_mit(platz: PackedByteArray) -> void:
	_lokal.platz_merken(&"A", platz, 0)


func _schreibvorgaenge() -> int:
	var anzahl: int = 0
	for eintrag: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		if eintrag.geschrieben:
			anzahl += 1
	return anzahl


func _block_mit_pruefsumme(block: PackedByteArray) -> PackedByteArray:
	block.encode_s64(SpielstandExport.OFFSET_PRUEFSUMME, SpielstandExport.pruefsumme_fuer(block))
	return block


# Fixture

func test_fixture_ist_der_export_von_platz_st_mit_fester_uhr() -> void:
	# Arrange
	var e: SpielstandExport = SpielstandExport.new()
	e.platz_merken(&"A", FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD), 0)
	# Act / Assert
	var datei: PackedByteArray = FileAccess.get_file_as_bytes(EXPORT_PFAD)
	assert_array(datei).is_equal(e.exportieren())
	assert_array(datei.slice(SpielstandExport.KOPF_BYTES)).is_equal(
			FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD))


# AC-28

func test_gekipptes_byte_ist_beschaedigt_an_jeder_stelle() -> void:
	# Arrange
	var vorher: PackedByteArray = _lokal.exportieren()
	for stelle: int in [0, 4, 13, 24, 30, SpielstandExport.KOPF_BYTES + 10, _fixture().size() - 1]:
		var block: PackedByteArray = _fixture()
		block[stelle] = block[stelle] ^ 0x01
		# Act
		var pruefung: ImportPruefung = _pruefen(block)
		# Assert
		assert_int(pruefung.grund).override_failure_message("Stelle %d" % stelle).is_equal(
				ImportPruefung.Grund.DATEI_BESCHAEDIGT)
		assert_bool(pruefung.ersetzen_erlaubt()).is_false()
	assert_int(_schreibvorgaenge()).is_equal(0)
	assert_array(_lokal.exportieren()).is_equal(vorher)


func test_abgeschnittener_block_ist_beschaedigt() -> void:
	for laenge: int in [0, 3, 4, 20, SpielstandExport.KOPF_BYTES, _fixture().size() - 1]:
		var pruefung: ImportPruefung = _pruefen(_fixture().slice(0, laenge))
		assert_int(pruefung.grund).override_failure_message("Länge %d" % laenge).is_equal(
				ImportPruefung.Grund.DATEI_BESCHAEDIGT)
	assert_int(_schreibvorgaenge()).is_equal(0)


func test_halber_base64_text_ist_beschaedigt() -> void:
	# Arrange
	var text: String = SpielstandExport.text_aus_block(_fixture())
	var halb: String = text.substr(0, (text.length() / 8) * 4)
	# Act
	var pruefung: ImportPruefung = _pruefen(SpielstandExport.block_aus_text(halb))
	# Assert
	assert_int(pruefung.grund).is_equal(ImportPruefung.Grund.DATEI_BESCHAEDIGT)
	assert_int(_schreibvorgaenge()).is_equal(0)


func test_ganzer_base64_text_wird_angenommen() -> void:
	var text: String = SpielstandExport.text_aus_block(_fixture())
	var pruefung: ImportPruefung = _pruefen(SpielstandExport.block_aus_text(text))
	assert_int(pruefung.grund).is_equal(ImportPruefung.Grund.OK)


func test_neueres_format_ergibt_bitte_aktualisieren_auch_mit_gueltiger_pruefsumme() -> void:
	# Arrange
	var block: PackedByteArray = _fixture()
	block.encode_s64(4, SpielstandExport.FORMAT_VERSION + 1)
	var neu_gueltig: PackedByteArray = _block_mit_pruefsumme(block.duplicate())
	# Act / Assert
	assert_int(_pruefen(block).grund).is_equal(ImportPruefung.Grund.BITTE_AKTUALISIEREN)
	assert_int(_pruefen(neu_gueltig).grund).is_equal(ImportPruefung.Grund.BITTE_AKTUALISIEREN)
	assert_int(_schreibvorgaenge()).is_equal(0)


func test_platz_neuerer_formatversion_ergibt_bitte_aktualisieren() -> void:
	# Arrange
	var block: PackedByteArray = _fixture()
	block.encode_s64(SpielstandExport.KOPF_BYTES + 4, PlatzFormat.FORMAT_VERSION + 1)
	# Act / Assert
	assert_int(_pruefen(_block_mit_pruefsumme(block)).grund).is_equal(
			ImportPruefung.Grund.BITTE_AKTUALISIEREN)


func test_abschnitt_neuerer_version_ergibt_bitte_aktualisieren() -> void:
	# Arrange: das System kennt alpha nur in Version 1, der Block trägt 2
	_systeme = [StubSystem.new(&"alpha", 1), StubSystem.new(&"beta", 1)]
	# Act / Assert
	assert_int(_pruefen(_fixture()).grund).is_equal(ImportPruefung.Grund.BITTE_AKTUALISIEREN)


func test_rohexport_wird_abgelehnt() -> void:
	# Arrange
	var roh: SpielstandExport = SpielstandExport.new()
	roh.platz_merken(&"A", _fixture().slice(0, 30), 0)
	# Act / Assert
	assert_int(_pruefen(roh.exportieren()).grund).is_equal(ImportPruefung.Grund.ROHEXPORT)


func test_eintrag_mit_falscher_pruefsumme_ist_beschaedigt() -> void:
	# Arrange: Block mit einem Eintrag, dessen Bytes nicht lesbar sind, aber gültiger Blockprüfsumme
	var block: PackedByteArray = _fixture()
	block.encode_s64(36, 1)
	var rest: PackedByteArray = PackedByteArray()
	rest.resize(8)
	rest.encode_s64(0, 5)
	rest.append_array(PackedByteArray([1, 2, 3, 4, 5]))
	block.append_array(rest)
	block.encode_s64(12, block.size())
	# Act / Assert
	assert_int(_pruefen(_block_mit_pruefsumme(block)).grund).is_equal(
			ImportPruefung.Grund.DATEI_BESCHAEDIGT)


# AC-29

func test_leerer_speicher_laedt_ohne_rueckfrage() -> void:
	# Act
	var pruefung: ImportPruefung = _pruefen(_fixture())
	# Assert
	assert_int(pruefung.grund).is_equal(ImportPruefung.Grund.OK)
	assert_bool(pruefung.lokal_vorhanden).is_false()
	assert_bool(pruefung.ohne_rueckfrage()).is_true()
	assert_bool(pruefung.export_zuerst_anbieten()).is_false()
	assert_bool(pruefung.ersetzen_erlaubt()).is_true()
	assert_array(pruefung.block).is_equal(_fixture())
	assert_int(pruefung.import_spielzeit).is_equal(1200)
	assert_int(pruefung.import_gruendungszeit).is_equal(StFixture.kopf().gruendungszeit)
	assert_int(pruefung.import_sicherungszeit).is_equal(StFixture.UHR_SEKUNDE)


# Story 054: Der feste Export vor der Formatversion 2 bleibt lesbar; er scheitert erst am fehlenden Abschnitt `kern`
# (Fixture ohne Kern), nicht am Format. Der Vergleich kennt seine Gründungszeit nicht.
func test_alter_export_ist_lesbar_und_seine_gruendungszeit_unbekannt() -> void:
	var fest: PackedByteArray = FileAccess.get_file_as_bytes(StFixture.EXPORT_V1_PFAD)
	assert_int(_pruefen(fest).grund).is_equal(_pruefen(FileAccess.get_file_as_bytes(EXPORT_PFAD)).grund)
	var quelle: SpielstandExport = SpielstandExport.new()
	quelle.platz_merken(&"A", FormatAltFixture.alt_aus(_platz(7, StFixture.UHR_SEKUNDE), 1), 0)

	var pruefung: ImportPruefung = _pruefen(quelle.exportieren())

	assert_int(pruefung.grund).is_equal(ImportPruefung.Grund.OK)
	assert_int(pruefung.import_spielzeit).is_equal(1200)
	assert_int(pruefung.import_gruendungszeit).is_equal(0)
	assert_int(pruefung.import_sicherungszeit).is_equal(StFixture.UHR_SEKUNDE)


func test_vergleich_zeigt_beide_staende_und_markiert_den_frueheren_als_aelter() -> void:
	# Arrange: lokaler Stand ist 1000 s jünger als der Import
	_lokal_mit(_platz(9, StFixture.UHR_SEKUNDE + 1000))
	var vorher: PackedByteArray = _lokal.exportieren()
	# Act
	var pruefung: ImportPruefung = _pruefen(_fixture())
	# Assert
	assert_bool(pruefung.lokal_vorhanden).is_true()
	assert_int(pruefung.lokal_spielzeit).is_equal(1200)
	assert_int(pruefung.lokal_gruendungszeit).is_equal(StFixture.kopf().gruendungszeit)
	assert_int(pruefung.lokal_sicherungszeit).is_equal(StFixture.UHR_SEKUNDE + 1000)
	assert_int(pruefung.import_sicherungszeit).is_equal(StFixture.UHR_SEKUNDE)
	assert_bool(pruefung.import_aelter).is_true()
	assert_bool(pruefung.lokal_aelter).is_false()
	assert_bool(pruefung.export_zuerst_anbieten()).is_true()
	assert_bool(pruefung.ohne_rueckfrage()).is_false()
	# Abbruch ändert nichts
	assert_array(_lokal.exportieren()).is_equal(vorher)
	assert_int(_schreibvorgaenge()).is_equal(0)


func test_juengerer_import_markiert_den_lokalen_stand_als_aelter() -> void:
	# Arrange
	_lokal_mit(_platz(9, StFixture.UHR_SEKUNDE - 1000))
	# Act
	var pruefung: ImportPruefung = _pruefen(_fixture())
	# Assert
	assert_bool(pruefung.lokal_aelter).is_true()
	assert_bool(pruefung.import_aelter).is_false()


func test_gleiche_sicherungszeit_markiert_keinen_als_aelter() -> void:
	# Arrange: andere Sicherungsnummer, damit der Block nicht bytegleich ist
	_lokal_mit(_platz(9, StFixture.UHR_SEKUNDE))
	# Act
	var pruefung: ImportPruefung = _pruefen(_fixture())
	# Assert
	assert_int(pruefung.grund).is_equal(ImportPruefung.Grund.OK)
	assert_bool(pruefung.import_aelter).is_false()
	assert_bool(pruefung.lokal_aelter).is_false()
	assert_bool(pruefung.ersetzen_erlaubt()).is_true()


func test_zwei_mal_sicherungszeit_0_markiert_keinen_als_aelter() -> void:
	# Arrange: Importblock aus einem Stand mit Sicherungszeit 0, lokal ebenfalls 0, anderer Platz
	var quelle: SpielstandExport = SpielstandExport.new()
	quelle.platz_merken(&"A", _platz(5, -1), 0)
	var block: PackedByteArray = quelle.exportieren()
	_lokal_mit(_platz(9, -1))
	# Act
	var pruefung: ImportPruefung = _pruefen(block)
	# Assert
	assert_int(pruefung.grund).is_equal(ImportPruefung.Grund.OK)
	assert_int(pruefung.import_sicherungszeit).is_equal(0)
	assert_int(pruefung.lokal_sicherungszeit).is_equal(0)
	assert_bool(pruefung.import_aelter).is_false()
	assert_bool(pruefung.lokal_aelter).is_false()


func test_pruefen_aendert_den_lokalen_stand_nie() -> void:
	# Arrange
	_lokal_mit(_platz(9, StFixture.UHR_SEKUNDE + 86400))
	var vorher: PackedByteArray = _lokal.exportieren()
	var kaputt: PackedByteArray = _fixture()
	kaputt[kaputt.size() - 1] ^= 0xFF
	# Act
	_pruefen(_fixture())
	_pruefen(kaputt)
	# Assert
	assert_bool(_lokal.exportieren() == vorher).is_true()


func test_sicherungszeit_0_gilt_als_frueher() -> void:
	# Arrange: lokaler Platz mit Sicherungszeit 0 (außerhalb des Wertebereichs der Uhr)
	_lokal_mit(_platz(9, -1))
	# Act
	var pruefung: ImportPruefung = _pruefen(_fixture())
	# Assert
	assert_int(pruefung.lokal_sicherungszeit).is_equal(0)
	assert_bool(pruefung.lokal_aelter).is_true()


# AC-30

func test_aelterer_importblock_wird_markiert_und_ersetzen_ist_erlaubt() -> void:
	# Arrange
	_lokal_mit(_platz(9, StFixture.UHR_SEKUNDE + 86400))
	# Act
	var pruefung: ImportPruefung = _pruefen(_fixture())
	# Assert
	assert_bool(pruefung.import_aelter).is_true()
	assert_bool(pruefung.ersetzen_erlaubt()).is_true()


func test_bytegleicher_block_meldet_schon_geladen_ohne_schreiben() -> void:
	# Arrange: lokaler Stand ist der Platz von export_st.lws
	_lokal_mit(PlatzFormat.bauen(StFixture.kopf(), StFixture.abschnitte_mit_kern(), StFixture.uhr()).bytes)
	# Act
	var pruefung: ImportPruefung = _pruefen(_fixture())
	# Assert
	assert_int(pruefung.grund).is_equal(ImportPruefung.Grund.SCHON_GELADEN)
	assert_bool(pruefung.gueltig()).is_true()
	assert_bool(pruefung.ersetzen_erlaubt()).is_false()
	assert_bool(pruefung.export_zuerst_anbieten()).is_false()
	assert_int(_schreibvorgaenge()).is_equal(0)
