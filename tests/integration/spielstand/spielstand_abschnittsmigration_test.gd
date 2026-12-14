## Prüft Ladepipeline Schritt 5 (Spielstand-Story 014; ADR-0002 §8, §9; Spielstand AC-23):
## Abschnitte prüfen und migrieren, gegen den FakeAdapter mit Stub-Systemen und Stub-Quellen.
extends GdUnitTestSuite


class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


## Stub-System: Version, Migrationszähler und wahlweise vorgesehener Startzustand.
class StubSystem extends AbschnittMigration.Fachabschnitt:
	var _schluessel: StringName
	var _version: int
	var _start_ab_schema: int
	var migrationen: Array[int] = []

	func _init(schluessel_: StringName, version_: int, start_ab_schema: int = -1) -> void:
		_schluessel = schluessel_
		_version = version_
		_start_ab_schema = start_ab_schema

	func schluessel() -> StringName:
		return _schluessel

	func version() -> int:
		return _version

	func migrieren(von_version: int, wert: Variant) -> Variant:
		migrationen.append(von_version)
		var neu: Dictionary = (wert as Dictionary).duplicate(true)
		neu["migriert_von"] = von_version
		return neu

	func startzustand_vorgesehen(schema_version: int) -> bool:
		return _start_ab_schema >= 0 and schema_version >= _start_ab_schema

	func startzustand() -> Variant:
		return {"start": true}


## Stub-Quelle für `messung`, `logbuch`, `einstieg` und den Eintrag `prognose`.
class StubQuelle extends EigenabschnittQuelle:
	var _schluessel: StringName
	var _version: int
	var geladen: int = 0

	func _init(schluessel_: StringName, version_: int = 1) -> void:
		_schluessel = schluessel_
		_version = version_

	func schluessel() -> StringName:
		return _schluessel

	func version() -> int:
		return _version

	func wert_lesen() -> Variant:
		return null

	func migrieren(_von: int, wert: Variant) -> Variant:
		return wert

	func leer() -> Variant:
		return {"leer": String(_schluessel)}

	func neue_welt_wert() -> Variant:
		return null

	func laden(_wert: Variant) -> void:
		geladen += 1


var _adapter: FakeAdapter
var _alpha: StubSystem
var _beta: StubSystem
var _quellen: Dictionary
var _schreib_id: int = 1000


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_alpha = StubSystem.new(&"alpha", 2)
	_beta = StubSystem.new(&"beta", 1)
	_quellen = {}
	for k: StringName in [&"messung", &"logbuch", &"einstieg", &"prognose"]:
		_quellen[k] = StubQuelle.new(k)
	_schreib_id = 1000


func _standard() -> Dictionary:
	return {
		"kern": StFixture.kern_abschnitt(),
		"alpha": PlatzFormat.Abschnitt.new(2, {"stand": 5}),
		"beta": PlatzFormat.Abschnitt.new(1, {"stand": 6}),
		"messung": PlatzFormat.Abschnitt.new(1, {"m": 1}),
		"logbuch": PlatzFormat.Abschnitt.new(1, {"zeilen": []}),
		"einstieg": PlatzFormat.Abschnitt.new(1, {"teil1_fertig": 1}),
		"verwaltung": PlatzFormat.Abschnitt.new(1, {"prognose": {"version": 1, "inhalt": {"eintraege": [1]}}}),
	}


func _laden(abschnitte: Dictionary, systeme: Array[AbschnittMigration.Fachabschnitt] = []) -> LadePipeline.Ergebnis:
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	var bytes: PackedByteArray = PlatzFormat.bauen(kopf, abschnitte, StFixture.uhr()).bytes
	_schreib_id += 1
	_adapter.schreiben(_schreib_id, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), bytes, 0)
	if systeme.is_empty():
		systeme = [_alpha, _beta]
	var pipeline: LadePipeline = LadePipeline.new(_adapter, StubPruefer.new())
	pipeline.abschnitte_setzen(systeme, _quellen)
	pipeline.starten()
	return pipeline.ergebnis()


func _schreibzugriffe_nach(index: int) -> int:
	var n: int = 0
	var p: Array[FakeAdapter.ProtokollEintrag] = _adapter.protokoll()
	for i: int in range(index, p.size()):
		if p[i].art == FakeAdapter.ART_SCHREIBEN:
			n += 1
	return n


func _ohne(abschnitte: Dictionary, schluessel: String) -> Dictionary:
	abschnitte.erase(schluessel)
	return abschnitte


# AC-23: alpha Version 1

func test_alpha_version_1_migriert_genau_einmal_auf_kopie() -> void:
	var a: Dictionary = _standard()
	a["alpha"] = PlatzFormat.Abschnitt.new(1, {"stand": 5})

	var e: LadePipeline.Ergebnis = _laden(a)

	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_array(_alpha.migrationen).is_equal([1])
	assert_dict(e.migration.abschnitte[&"alpha"]).is_equal({"stand": 5, "migriert_von": 1})
	assert_array(_beta.migrationen).is_empty()


func test_gewaehlter_platz_bleibt_bytegleich() -> void:
	var a: Dictionary = _standard()
	a["alpha"] = PlatzFormat.Abschnitt.new(1, {"stand": 5})

	var e: LadePipeline.Ergebnis = _laden(a)

	var erwartet: PackedByteArray = PlatzFormat.bauen(StFixture.kopf(), a, StFixture.uhr()).bytes
	assert_array(e.platz.bytes).is_equal(erwartet)


# AC-23: zu neue Version, unbekannter Schlüssel

func test_alpha_version_3_ergibt_bitte_aktualisieren_ohne_teilweises_laden() -> void:
	var a: Dictionary = _standard()
	a["alpha"] = PlatzFormat.Abschnitt.new(3, {"stand": 5})
	var vorher: int = _adapter.protokoll().size()

	var e: LadePipeline.Ergebnis = _laden(a)

	assert_int(e.status).is_equal(LadePipeline.Status.BITTE_AKTUALISIEREN)
	assert_str(e.migration.schluessel).is_equal("alpha")
	assert_dict(e.migration.abschnitte).is_empty()
	assert_array(_beta.migrationen).is_empty()
	assert_int((_quellen[&"messung"] as StubQuelle).geladen).is_equal(0)
	assert_int(_schreibzugriffe_nach(vorher + 1)).is_equal(0)


func test_unbekannter_schluessel_gamma_ergibt_bitte_aktualisieren() -> void:
	var a: Dictionary = _standard()
	a["gamma"] = PlatzFormat.Abschnitt.new(1, {})

	var e: LadePipeline.Ergebnis = _laden(a)

	assert_int(e.status).is_equal(LadePipeline.Status.BITTE_AKTUALISIEREN)
	assert_str(e.migration.schluessel).is_equal("gamma")
	assert_dict(e.migration.abschnitte).is_empty()
	assert_array(_alpha.migrationen).is_empty()


func test_messung_und_prognose_mit_neuerer_version_ergeben_bitte_aktualisieren() -> void:
	var a: Dictionary = _standard()
	a["messung"] = PlatzFormat.Abschnitt.new(2, {})
	assert_int(_laden(a).status).is_equal(LadePipeline.Status.BITTE_AKTUALISIEREN)

	var b: Dictionary = _standard()
	b["verwaltung"] = PlatzFormat.Abschnitt.new(1, {"prognose": {"version": 2, "inhalt": {}}})
	assert_int(_laden(b).status).is_equal(LadePipeline.Status.BITTE_AKTUALISIEREN)


# AC-23: beta fehlt

func test_beta_fehlt_mit_vorgesehener_migration_laedt_mit_startzustand() -> void:
	_beta = StubSystem.new(&"beta", 1, 1)

	var e: LadePipeline.Ergebnis = _laden(_ohne(_standard(), "beta"), [_alpha, _beta])

	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_dict(e.migration.abschnitte[&"beta"]).is_equal({"start": true})


func test_beta_fehlt_ohne_vorgesehene_migration_scheitert_ohne_teilweises_laden() -> void:
	var e: LadePipeline.Ergebnis = _laden(_ohne(_standard(), "beta"))

	assert_int(e.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
	assert_str(e.migration.schluessel).is_equal("beta")
	assert_dict(e.migration.abschnitte).is_empty()


func test_startzustand_nur_ab_der_vorgesehenen_schema_version() -> void:
	_beta = StubSystem.new(&"beta", 1, 3)

	var e: LadePipeline.Ergebnis = _laden(_ohne(_standard(), "beta"), [_alpha, _beta])

	assert_int(e.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)


# AC-23: Eigenabschnitte und prognose fehlen

func test_messung_fehlt_laedt_mit_leerem_wert() -> void:
	var e: LadePipeline.Ergebnis = _laden(_ohne(_standard(), "messung"))

	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_dict(e.migration.abschnitte[&"messung"]).is_equal({"leer": "messung"})


func test_logbuch_fehlt_laedt_mit_leerem_wert() -> void:
	var e: LadePipeline.Ergebnis = _laden(_ohne(_standard(), "logbuch"))

	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_dict(e.migration.abschnitte[&"logbuch"]).is_equal({"leer": "logbuch"})


func test_prognose_fehlt_in_verwaltung_laedt_mit_leerer_ablage() -> void:
	var a: Dictionary = _standard()
	a["verwaltung"] = PlatzFormat.Abschnitt.new(1, {})

	var e: LadePipeline.Ergebnis = _laden(a)

	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	var verwaltung: Dictionary = e.migration.abschnitte[&"verwaltung"]
	assert_dict(verwaltung["prognose"]).is_equal({"leer": "prognose"})


func test_prognose_vorhanden_bleibt_unveraendert() -> void:
	var e: LadePipeline.Ergebnis = _laden(_standard())

	var verwaltung: Dictionary = e.migration.abschnitte[&"verwaltung"]
	assert_dict(verwaltung["prognose"]).is_equal({"eintraege": [1]})


# Ohne eingerichteten Schritt 5 bleibt das Verhalten aus Story 010

func test_ohne_abschnitte_setzen_laeuft_schritt_5_nicht() -> void:
	var bytes: PackedByteArray = PlatzFormat.bauen(StFixture.kopf(), _standard(), StFixture.uhr()).bytes
	_adapter.schreiben(1001, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), bytes, 0)
	var pipeline: LadePipeline = LadePipeline.new(_adapter, StubPruefer.new())

	pipeline.starten()

	assert_int(pipeline.ergebnis().status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_object(pipeline.ergebnis().migration).is_null()
