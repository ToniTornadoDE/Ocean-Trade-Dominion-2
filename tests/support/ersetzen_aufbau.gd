## Aufbau für die Tests des Ersetzens (Spielstand-Stories 019 und 020): ein geprüfter Importblock
## mit Stub-Systemen und Stub-Quellen, gegen den [SpielstandErsetzen] läuft.
class_name ErsetzenAufbau
extends RefCounted

## Sicherungszeit des Blocks (Sekunden).
const BLOCK_UHR_S: int = 1797163200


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


## Der Importblock mit [param anzahl_eintraege] Journal-Einträgen (Story 050: Prüfen über den Host).
static func block(anzahl_eintraege: int) -> PackedByteArray:
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	var platz: PackedByteArray = PlatzFormat.bauen(kopf, StFixture.abschnitte_mit_kern(),
			FakeUhr.new(BLOCK_UHR_S)).bytes
	var quelle: SpielstandExport = SpielstandExport.new()
	quelle.platz_merken(&"A", platz, 0)
	for i: int in anzahl_eintraege:
		quelle.eintrag_merken(i, kopf.journal_basis,
				Journal.eintrag_bauen(i, kopf.journal_basis, JournalFixture.kommando(i)))
	return quelle.exportieren()


## Die Fachabschnitte der Stub-Systeme, passend zu [method block].
static func systeme() -> Array[AbschnittMigration.Fachabschnitt]:
	return [StubSystem.new(&"alpha", 2), StubSystem.new(&"beta", 1)]


## Die Stub-Quellen der Eigenabschnitte, passend zu [method block].
static func quellen() -> Dictionary:
	var q: Dictionary = {}
	for k: StringName in [&"messung", &"logbuch", &"einstieg"]:
		q[k] = StubQuelle.new(k)
	return q


## Die Prüfung eines Blocks mit [param anzahl_eintraege] Journal-Einträgen.
static func pruefung(anzahl_eintraege: int) -> ImportPruefung:
	var lokal: SpielstandExport = SpielstandExport.new()
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	var platz: PackedByteArray = PlatzFormat.bauen(kopf, StFixture.abschnitte_mit_kern(),
			FakeUhr.new(BLOCK_UHR_S)).bytes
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
