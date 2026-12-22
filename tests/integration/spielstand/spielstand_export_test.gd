## Prüft den Export `LWEX` (Spielstand-Story 016; Spielstand AC-27 Teil 1, Regel 15; ADR-0002 §13).
## Der Export ist reine Byte-Logik: Kern und Weltdaten-Lader kommen in diesen Tests nicht vor.
extends GdUnitTestSuite

const BASIS_B: int = 3
const LOG_ENDE_B: int = 101

var _export: SpielstandExport


func before_test() -> void:
	_export = SpielstandExport.new()


func _platz(nummer: int, basis: int) -> PackedByteArray:
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.sicherungsnummer = nummer
	kopf.journal_basis = basis
	return PlatzFormat.bauen(kopf, StFixture.abschnitte(false), StFixture.uhr()).bytes


func _eintrag(log_index: int, generation: int) -> PackedByteArray:
	return Journal.eintrag_bauen(log_index, generation, JournalFixture.kommando(log_index))


func _beschaedigt(bytes: PackedByteArray) -> PackedByteArray:
	var kopie: PackedByteArray = bytes.duplicate()
	kopie[kopie.size() - 1] = kopie[kopie.size() - 1] ^ 0xFF
	return kopie


func _feld(block: PackedByteArray, index: int) -> int:
	return block.decode_s64(4 + 8 * index)


# Zerlegt einen LWEX-Block: [platz, eintrag, eintrag, ...].
func _zerlegen(block: PackedByteArray) -> Array[PackedByteArray]:
	var teile: Array[PackedByteArray] = []
	var pos: int = SpielstandExport.KOPF_BYTES
	var platz_laenge: int = _feld(block, 3)
	teile.append(block.slice(pos, pos + platz_laenge))
	pos += platz_laenge
	for i: int in _feld(block, 4):
		var laenge: int = block.decode_s64(pos)
		teile.append(block.slice(pos + 8, pos + 8 + laenge))
		pos += 8 + laenge
	return teile


# AC-27 (Block): Platz 6 bytegleich, genau die gültigen Einträge 101 und 102

func test_export_enthaelt_platz_6_und_nur_die_gueltigen_eintraege() -> void:
	# Arrange
	var platz_5: PackedByteArray = _platz(5, 2)
	var platz_6: PackedByteArray = _platz(6, BASIS_B)
	_export.platz_merken(&"A", platz_5, 90)
	_export.platz_merken(&"B", platz_6, LOG_ENDE_B)
	var e101: PackedByteArray = _eintrag(101, 4)
	var e102: PackedByteArray = _eintrag(102, 5)
	_export.eintrag_merken(101, 4, e101)
	_export.eintrag_merken(102, 5, e102)
	_export.eintrag_merken(103, 5, _beschaedigt(_eintrag(103, 5)))
	_export.eintrag_merken(104, 5, _eintrag(104, 5))
	_export.eintrag_merken(102, BASIS_B, _eintrag(102, BASIS_B))

	# Act
	var block: PackedByteArray = _export.exportieren()

	# Assert
	assert_array(block.slice(0, 4)).is_equal(Array(SpielstandExport.KENNUNG))
	assert_int(_feld(block, 0)).is_equal(SpielstandExport.FORMAT_VERSION)
	assert_int(_feld(block, 1)).is_equal(block.size())
	assert_int(_feld(block, 2)).is_equal(SpielstandExport.pruefsumme_fuer(block))
	var teile: Array[PackedByteArray] = _zerlegen(block)
	assert_int(teile.size()).is_equal(3)
	assert_bool(teile[0] == platz_6).is_true()
	assert_bool(teile[1] == e101).is_true()
	assert_bool(teile[2] == e102).is_true()


func test_export_nimmt_nur_die_hoechste_generation_je_log_index() -> void:
	# Arrange
	_export.platz_merken(&"B", _platz(6, BASIS_B), LOG_ENDE_B)
	var alt: PackedByteArray = _eintrag(102, BASIS_B)
	var neu: PackedByteArray = _eintrag(102, 9)
	_export.eintrag_merken(102, BASIS_B, alt)
	_export.eintrag_merken(102, 9, neu)

	# Act
	var teile: Array[PackedByteArray] = _zerlegen(_export.exportieren())

	# Assert
	assert_int(teile.size()).is_equal(2)
	assert_bool(teile[1] == neu).is_true()


# Story 051: 102 begann nach einem Schnitt in Generation 5 neu; 103 aus Generation 4 ist der alte Rest dahinter.
func test_export_laesst_den_rest_hinter_einer_abgeschnittenen_stelle_weg() -> void:
	# Arrange
	_export.platz_merken(&"B", _platz(6, BASIS_B), LOG_ENDE_B)
	var e102: PackedByteArray = _eintrag(102, 5)
	_export.eintrag_merken(101, 4, _eintrag(101, 4))
	_export.eintrag_merken(102, 5, e102)
	_export.eintrag_merken(103, 4, _eintrag(103, 4))

	# Act
	var teile: Array[PackedByteArray] = _zerlegen(_export.exportieren())

	# Assert
	assert_int(teile.size()).is_equal(3)
	assert_bool(teile[2] == e102).is_true()


func test_export_laesst_eintraege_unter_log_ende_und_basis_weg() -> void:
	# Arrange
	_export.platz_merken(&"B", _platz(6, BASIS_B), LOG_ENDE_B)
	_export.eintrag_merken(100, 5, _eintrag(100, 5))
	_export.eintrag_merken(101, BASIS_B - 1, _eintrag(101, BASIS_B - 1))

	# Act
	var block: PackedByteArray = _export.exportieren()

	# Assert
	assert_int(_feld(block, 4)).is_equal(0)


func test_export_waehlt_den_neueren_gueltigen_platz_auch_wenn_der_andere_beschaedigt_ist() -> void:
	# Arrange
	_export.platz_merken(&"A", _platz(5, 2), 90)
	_export.platz_merken(&"B", _beschaedigt(_platz(6, BASIS_B)), LOG_ENDE_B)

	# Act
	var block: PackedByteArray = _export.exportieren()

	# Assert
	assert_bool(_export.hat_gueltigen_platz()).is_true()
	assert_bool(_zerlegen(block)[0] == _platz(5, 2)).is_true()


# AC-27 (Rohexport): ohne gültigen Platz beide Plätze und das Journal

func test_ohne_gueltigen_platz_entsteht_ein_rohexport() -> void:
	# Arrange
	var a: PackedByteArray = _beschaedigt(_platz(5, 2))
	var b: PackedByteArray = _beschaedigt(_platz(6, BASIS_B))
	var e101: PackedByteArray = _eintrag(101, 4)
	var e103: PackedByteArray = _beschaedigt(_eintrag(103, 4))
	_export.platz_merken(&"A", a, 90)
	_export.platz_merken(&"B", b, LOG_ENDE_B)
	_export.eintrag_merken(101, 4, e101)
	_export.eintrag_merken(103, 4, e103)

	# Act
	var block: PackedByteArray = _export.exportieren()

	# Assert
	assert_bool(_export.hat_gueltigen_platz()).is_false()
	assert_array(block.slice(0, 4)).is_equal(Array(SpielstandExport.KENNUNG_ROH))
	assert_int(_feld(block, 1)).is_equal(block.size())
	assert_int(_feld(block, 2)).is_equal(SpielstandExport.pruefsumme_fuer(block))
	assert_int(_feld(block, 3)).is_equal(a.size())
	assert_int(_feld(block, 4)).is_equal(b.size())
	assert_int(_feld(block, 5)).is_equal(2)
	var pos: int = SpielstandExport.KOPF_ROH_BYTES
	assert_bool(block.slice(pos, pos + a.size()) == a).is_true()
	assert_bool(block.slice(pos + a.size(), pos + a.size() + b.size()) == b).is_true()


func test_ohne_jeden_platz_ist_der_rohexport_leer_aber_gueltig_gebaut() -> void:
	# Act
	var block: PackedByteArray = _export.exportieren()

	# Assert
	assert_array(block.slice(0, 4)).is_equal(Array(SpielstandExport.KENNUNG_ROH))
	assert_int(_feld(block, 1)).is_equal(SpielstandExport.KOPF_ROH_BYTES)
	assert_int(_feld(block, 5)).is_equal(0)


# AC-27 (Warten): ein Platzschreiben ohne Antwort hält den Export nicht auf

func test_export_gelingt_waehrend_ein_platzschreiben_schweigt() -> void:
	# Arrange
	var adapter: FakeAdapter = FakeAdapter.new()
	var schreiber: PlatzSchreiber = Spielstand.new().platz_schreiber_bauen(adapter,
			StFixture.uhr(), 5000, 3, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	var abschnitte: Dictionary = StFixture.abschnitte(false)
	schreiber.platz_bestaetigt.connect(func(platz: int, log_ende: int) -> void:
		var name: String = PlatzSchreiber.PLATZNAMEN[platz]
		_export.platz_merken(StringName(name), adapter.wert_lesen(
				AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer()), log_ende))
	schreiber.schreiben(abschnitte, PlatzKopf.new(), 7)
	var bestaetigt: PackedByteArray = adapter.wert_lesen(AdapterFormat.STORE_PLAETZE,
			"A".to_utf8_buffer())
	adapter.plan_setzen(schreiber.naechste_auftrag_id(),
			FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	schreiber.schreiben(abschnitte, PlatzKopf.new(), 9)

	# Act
	var block: PackedByteArray = _export.exportieren()

	# Assert
	assert_bool(schreiber.schreibt()).is_true()
	assert_bool(bestaetigt.is_empty()).is_false()
	assert_array(block.slice(0, 4)).is_equal(Array(SpielstandExport.KENNUNG))
	assert_bool(_zerlegen(block)[0] == bestaetigt).is_true()
