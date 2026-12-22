## Prüft Ladepipeline Schritt 4 (Spielstand-Storys 015 und 054; ADR-0002 §8, §9; Spielstand AC-25):
## Formatmigration vor allen Abschnitten, „Bitte aktualisieren“ bei neuerer Formatversion.
extends GdUnitTestSuite


class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


## Stub-System: zählt Migrationen.
class StubSystem extends AbschnittMigration.Fachabschnitt:
	var _schluessel: StringName
	var _version: int
	var migrationen: Array[int] = []

	func _init(schluessel_: StringName, version_: int) -> void:
		_schluessel = schluessel_
		_version = version_

	func schluessel() -> StringName:
		return _schluessel

	func version() -> int:
		return _version

	func migrieren(von_version: int, wert: Variant) -> Variant:
		migrationen.append(von_version)
		var neu: Dictionary = (wert as Dictionary).duplicate(true)
		neu["migriert_von"] = von_version
		return neu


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
var _alpha: StubSystem
var _beta: StubSystem
var _quellen: Dictionary
var _id: int = 1000


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_alpha = StubSystem.new(&"alpha", 2)
	_beta = StubSystem.new(&"beta", 1)
	_quellen = {}
	for k: StringName in [&"messung", &"logbuch", &"einstieg", &"prognose"]:
		_quellen[k] = StubQuelle.new(k)
	_id = 1000


func _abschnitte() -> Dictionary:
	return {
		"kern": StFixture.kern_abschnitt(),
		"alpha": PlatzFormat.Abschnitt.new(1, {"stand": 5}),
		"beta": PlatzFormat.Abschnitt.new(1, {"stand": 6}),
		"messung": PlatzFormat.Abschnitt.new(1, {"m": 1}),
		"logbuch": PlatzFormat.Abschnitt.new(1, {"zeilen": []}),
		"einstieg": PlatzFormat.Abschnitt.new(1, {"teil1_fertig": 1}),
		"verwaltung": PlatzFormat.Abschnitt.new(1, {"prognose": {"version": 1, "inhalt": {}}}),
	}


func _neu() -> PackedByteArray:
	return PlatzFormat.bauen(StFixture.kopf(), _abschnitte(), StFixture.uhr()).bytes


func _ablegen(name: String, bytes: PackedByteArray) -> void:
	_id += 1
	_adapter.schreiben(_id, AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer(), bytes, 0)


func _im_store(name: String) -> PackedByteArray:
	var antwort: Array = []
	var f: Callable = func(_i: int, _e: StringName, daten: PackedByteArray) -> void:
		antwort.append(daten)
	_adapter.fertig.connect(f)
	_id += 1
	_adapter.lesen_alle(_id, AdapterFormat.STORE_PLAETZE)
	_adapter.fertig.disconnect(f)
	var l: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(antwort[0])
	return l.texte[name]


func _laden() -> LadePipeline.Ergebnis:
	var systeme: Array[AbschnittMigration.Fachabschnitt] = [_alpha, _beta]
	var pipeline: LadePipeline = LadePipeline.new(_adapter, StubPruefer.new())
	pipeline.abschnitte_setzen(systeme, _quellen)
	pipeline.starten()
	return pipeline.ergebnis()


# AC-25: ältere Formatversion

func test_aelterer_kopf_wird_migriert_vor_den_abschnitten() -> void:
	var alt: PackedByteArray = FormatAltFixture.alt_aus(_neu())
	assert_int(alt.size()).is_equal(_neu().size() - 16)
	_ablegen("A", alt)

	var e: LadePipeline.Ergebnis = _laden()

	# Schritt 5 liest nur das neue Layout; GEWAEHLT mit gelaufener alpha-Migration
	# belegt, dass Schritt 4 vorher lief.
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_array(_alpha.migrationen).is_equal([1])
	assert_dict(e.migration.abschnitte[&"alpha"]).is_equal({"stand": 5, "migriert_von": 1})
	assert_int(e.platz.formatversion).is_equal(PlatzFormat.FORMAT_VERSION)


# Feste alte Blöcke der Formatversionen 0 und 1: Die fehlenden Felder sind 0, alles andere bleibt.
func test_feste_alte_bloecke_werden_zum_heutigen_format() -> void:
	for version: int in StFixture.ALT_PFADE.size():
		var alt: PackedByteArray = FileAccess.get_file_as_bytes(StFixture.ALT_PFADE[version])
		assert_int(alt.decode_s64(4)).is_equal(version)
		var kopf: PlatzFormat.Kopf = StFixture.kopf()
		kopf.gruendungszeit = 0
		var uhr: FakeUhr = StFixture.uhr() if version == 1 else FakeUhr.new(-1)

		var platz: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"A", alt)

		assert_object(platz).is_not_null()
		assert_int(platz.gruendungszeit).is_equal(0)
		assert_array(platz.bytes).is_equal(PlatzFormat.bauen(kopf, StFixture.abschnitte(false), uhr).bytes)
		assert_array(platz.roh_bytes).is_equal(alt)


func test_heutiger_platz_behaelt_die_gruendungszeit() -> void:
	_ablegen("A", _neu())

	assert_int(_laden().platz.gruendungszeit).is_equal(StFixture.kopf().gruendungszeit)


func test_migrierter_platz_traegt_sicherungszeit_0_und_sonst_gleiche_felder() -> void:
	var neu: PackedByteArray = _neu()
	_ablegen("A", FormatAltFixture.alt_aus(neu))

	var e: LadePipeline.Ergebnis = _laden()

	assert_int(e.platz.sicherungszeit).is_equal(0)
	assert_int(e.platz.sicherungsnummer).is_equal(StFixture.kopf().sicherungsnummer)
	assert_int(e.platz.spielzeit).is_equal(StFixture.kopf().spielzeit)
	# Gleicher Block wie ein neu gebauter mit Sicherungszeit und Gründungszeit 0.
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.gruendungszeit = 0
	var ohne_zeit: PackedByteArray = PlatzFormat.bauen(kopf, _abschnitte(), FakeUhr.new(-1)).bytes
	assert_array(e.platz.bytes).is_equal(ohne_zeit)


func test_aelterer_platz_bleibt_im_store_bytegleich() -> void:
	var alt: PackedByteArray = FormatAltFixture.alt_aus(_neu())
	_ablegen("A", alt)

	var e: LadePipeline.Ergebnis = _laden()

	assert_array(_im_store("A")).is_equal(alt)
	assert_array(e.platz.roh_bytes).is_equal(alt)


func test_aelterer_platz_mit_falscher_summe_ist_beschaedigt() -> void:
	var alt: PackedByteArray = FormatAltFixture.alt_aus(_neu())
	alt[alt.size() - 1] ^= 0xFF
	_ablegen("A", alt)

	assert_int(_laden().status).is_equal(LadePipeline.Status.BESCHAEDIGT)


# AC-25: neuere Formatversion

func test_neuere_formatversion_ergibt_bitte_aktualisieren_und_aendert_nichts() -> void:
	var neuer: PackedByteArray = FormatAltFixture.mit_version(_neu(), PlatzFormat.FORMAT_VERSION + 1)
	_ablegen("A", neuer)
	_ablegen("B", neuer)
	var vorher: int = _adapter.protokoll().size()

	var e: LadePipeline.Ergebnis = _laden()

	assert_int(e.status).is_equal(LadePipeline.Status.BITTE_AKTUALISIEREN)
	assert_object(e.platz).is_null()
	assert_array(_im_store("A")).is_equal(neuer)
	assert_array(_im_store("B")).is_equal(neuer)
	assert_int(_schreibzugriffe_nach(vorher + 1)).is_equal(0)
	assert_int((_alpha.migrationen).size()).is_equal(0)


func test_neuer_platz_neben_gueltigem_aelteren_ergibt_bitte_aktualisieren() -> void:
	_ablegen("A", _neu())
	_ablegen("B", FormatAltFixture.mit_version(_neu(), PlatzFormat.FORMAT_VERSION + 1))

	assert_int(_laden().status).is_equal(LadePipeline.Status.BITTE_AKTUALISIEREN)


func _schreibzugriffe_nach(index: int) -> int:
	var n: int = 0
	var p: Array[FakeAdapter.ProtokollEintrag] = _adapter.protokoll()
	for i: int in range(index, p.size()):
		if p[i].art == FakeAdapter.ART_SCHREIBEN:
			n += 1
	return n
