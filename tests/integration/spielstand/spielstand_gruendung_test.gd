## Prüft die Gründung einer neuen Welt (Spielstand-Story 021; ADR-0002 §15, §16; Spielstand
## Regel 1, AC-14 ohne Kern) gegen den FakeAdapter, Stub-Quellen und eine Fake-Uhr.
extends GdUnitTestSuite

const FRIST_MS: int = 5000
## Erste Auftrags-ID der Gründung: 1 ist die Gründung, 2 das Beanspruchen, 3 und 4 die Plätze.
const ID_BEANSPRUCHEN: int = 2
const ID_PLATZ_1: int = 3
const ID_PLATZ_2: int = 4


class StubQuelle extends EigenabschnittQuelle:
	var key: StringName
	var neu: Variant
	var geladen: Array = []
	var log: Array

	func _init(k: StringName, neuer_wert: Variant, protokoll: Array) -> void:
		key = k
		neu = neuer_wert
		log = protokoll

	func schluessel() -> StringName:
		return key

	func version() -> int:
		return 3

	func wert_lesen() -> Variant:
		return "alt"

	func migrieren(_von_version: int, w: Variant) -> Variant:
		return w

	func leer() -> Variant:
		return null

	func neue_welt_wert() -> Variant:
		return neu

	func laden(w: Variant) -> void:
		geladen.append(w)
		log.append(key)


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _gruendung: SpielstandGruendung
var _ergebnisse: Array[StringName]
var _ereignisse: Array
var _quellen: Array[StubQuelle]


func before_test() -> void:
	_ereignisse = []
	_ergebnisse = []
	_quellen = []
	_spielstand = Spielstand.new()
	for k: StringName in [&"messung", &"einstieg", &"logbuch"]:
		var q: StubQuelle = StubQuelle.new(k, {"neu": String(k)}, _ereignisse)
		_quellen.append(q)
		_spielstand.eigenabschnitt_anmelden(q)
	_adapter = FakeAdapter.new()


func _gruenden(a: int = SicherungRegeln.UNGUELTIG, b: int = SicherungRegeln.UNGUELTIG,
		ohne_speicher: bool = false) -> void:
	_gruendung = SpielstandGruendung.new(_spielstand, _adapter, StFixture.uhr(), FRIST_MS, a, b,
			ohne_speicher)
	_gruendung.welt_angelegt.connect(func(_id: int, e: StringName) -> void:
		_ergebnisse.append(e)
		_ereignisse.append(&"signal"))


func _abschnitte() -> Dictionary:
	return {"identitaet": PlatzFormat.Abschnitt.new(1, {"name": "Reederei"})}


func _kopf() -> PlatzKopf:
	var k: PlatzKopf = PlatzKopf.new()
	k.schema_version = 2
	k.regeldaten_version = 1
	k.spielzeit_s = 0
	return k


func _plan(id: int, modus: FakeAdapter.Modus) -> void:
	_adapter.plan_setzen(id, FakeAdapter.Fehlerplan.neu(modus))


## Legt eine alte Welt an: Generation 1, Platz A (5) und B (3), ein Journal-Eintrag der Generation 1.
func _alte_welt() -> void:
	_adapter.beanspruchen(900, false)
	var k: PlatzFormat.Kopf = StFixture.kopf()
	k.generation = 1
	k.sicherungsnummer = 5
	_adapter.schreiben(901, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(),
			PlatzFormat.bauen(k, StFixture.abschnitte(false), StFixture.uhr()).bytes, 1)
	k.sicherungsnummer = 3
	_adapter.schreiben(902, AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer(),
			PlatzFormat.bauen(k, StFixture.abschnitte(false), StFixture.uhr()).bytes, 1)
	_adapter.schreiben(903, AdapterFormat.STORE_JOURNAL, AdapterFormat.journal_schluessel(7, 1),
			PackedByteArray([1, 2, 3]), 1)


func _platz(name: String) -> LadePipeline.GelesenerPlatz:
	return LadePipeline.platz_pruefen(StringName(name),
			_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer()))


# AC-1: Generation, Plätze, Sicherungsnummern, alte Einträge

func test_gruendung_steigt_generation_und_schreibt_beide_plaetze_mit_nummern_plus_1_und_2() -> void:
	# Arrange
	_alte_welt()
	_gruenden(5, 3)

	# Act
	var id: int = _gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_int(id).is_equal(1)
	assert_array(_ergebnisse).is_equal([&"ok"])
	var a: LadePipeline.GelesenerPlatz = _platz("A")
	var b: LadePipeline.GelesenerPlatz = _platz("B")
	assert_object(a).is_not_null()
	assert_object(b).is_not_null()
	assert_int(a.generation).is_equal(2)
	assert_int(b.generation).is_equal(2)
	assert_int(a.journal_basis).is_equal(2)
	assert_int(b.journal_basis).is_equal(2)
	var nummern: Array[int] = [a.sicherungsnummer, b.sicherungsnummer]
	nummern.sort()
	assert_array(nummern).is_equal([6, 7])
	# Beide Plätze tragen denselben Startzustand.
	assert_array(_platz_inhalt("A")).is_equal(_platz_inhalt("B"))


func test_ohne_alte_welt_beginnen_die_nummern_bei_1_und_2() -> void:
	# Arrange
	_gruenden()

	# Act
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_array(_ergebnisse).is_equal([&"ok"])
	assert_int(_platz("A").sicherungsnummer).is_equal(1)
	assert_int(_platz("B").sicherungsnummer).is_equal(2)


func test_startzustand_enthaelt_kern_und_eigene_abschnitte() -> void:
	# Arrange
	_gruenden()
	var erwartet: Dictionary = _abschnitte()
	erwartet.merge(_spielstand.neue_welt_abschnitte(), true)

	# Act
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert: der Platz ist byte-gleich zum Bau mit dem erwarteten Kopf
	var k: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	k.schema_version = 2
	k.regeldaten_version = 1
	k.generation = 1
	k.journal_basis = 1
	k.sicherungsnummer = 1
	var soll: PackedByteArray = PlatzFormat.bauen(k, erwartet, StFixture.uhr()).bytes
	assert_array(_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())).is_equal(soll)


func test_alte_journal_eintraege_bleiben_und_tragen_kleinere_generation() -> void:
	# Arrange: das Löschen wäre unterdrückt; die Gründung löscht nie
	_alte_welt()
	_gruenden(5, 3)

	# Act
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	var alt: PackedByteArray = AdapterFormat.journal_schluessel(7, 1)
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_JOURNAL, alt)).is_true()
	assert_int(AdapterFormat.bytes_zu_int(alt, 8)).is_less(_platz("A").generation)
	for e: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		assert_str(e.art).is_not_equal(FakeAdapter.ART_LOESCHEN_BIS)


# AC-2: Sperren

func test_zweiter_aufruf_bei_laufender_gruendung_liefert_minus_1() -> void:
	# Arrange: das Beanspruchen schweigt, die Gründung bleibt offen
	_plan(ID_BEANSPRUCHEN, FakeAdapter.Modus.SCHWEIGEN)
	_gruenden()
	_gruendung.welt_anlegen(_abschnitte(), _kopf())
	var vorgaenge: int = _adapter.protokoll().size()

	# Act
	var zweiter: int = _gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_int(zweiter).is_equal(-1)
	assert_bool(_gruendung.offen()).is_true()
	assert_int(_adapter.protokoll().size()).is_equal(vorgaenge)
	assert_array(_ergebnisse).is_empty()

	# Act: die Gründung läuft zu Ende, genau eine Welt
	_adapter.schweigen_beenden(ID_BEANSPRUCHEN, true)
	assert_array(_ergebnisse).is_equal([&"ok"])


func test_nach_gescheitert_liefert_jeder_aufruf_minus_1() -> void:
	# Arrange
	_plan(ID_PLATZ_1, FakeAdapter.Modus.ONERROR)
	_gruenden()
	_gruendung.welt_anlegen(_abschnitte(), _kopf())
	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	var vorgaenge: int = _adapter.protokoll().size()

	# Act / Assert
	assert_int(_gruendung.welt_anlegen(_abschnitte(), _kopf())).is_equal(-1)
	assert_int(_gruendung.welt_anlegen(_abschnitte(), _kopf())).is_equal(-1)
	assert_int(_adapter.protokoll().size()).is_equal(vorgaenge)
	assert_array(_ergebnisse).is_equal([&"gescheitert"])


func test_gruendung_teilt_den_zaehler_des_spielstands_und_vergibt_keine_id_doppelt() -> void:
	# Arrange: andere Schreiber des Spielstands haben schon IDs 1 bis 3 vergeben
	for i: int in 3:
		_spielstand.auftraege().naechste()
	_gruenden()

	# Act
	var id: int = _gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert: Gründung 4, Beanspruchen 5, Platz 6 und 7; der gemeinsame Zähler steht danach bei 8
	assert_int(id).is_equal(4)
	assert_array(_ergebnisse).is_equal([&"ok"])
	assert_int(_spielstand.auftraege().vorschau()).is_equal(8)


## Adapter, dessen Platzschreiben meldet, ein anderer Tab habe die Datenbank geöffnet (§4).
class WoandersAdapter:
	extends FakeAdapter

	func schreiben(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
			daten: PackedByteArray, generation: int) -> void:
		if store == AdapterFormat.STORE_PLAETZE:
			fertig.emit(auftrag_id, &"woanders_geoeffnet", PackedByteArray())
			return
		super.schreiben(auftrag_id, store, schluessel, daten, generation)


func test_woanders_geoeffnet_wird_weitergereicht_sperrt_und_laedt_keine_quelle() -> void:
	# Arrange
	_adapter = WoandersAdapter.new()
	_gruenden()

	# Act
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_array(_ergebnisse).is_equal([&"woanders_geoeffnet"])
	assert_bool(_gruendung.offen()).is_false()
	assert_int(_gruendung.welt_anlegen(_abschnitte(), _kopf())).is_equal(-1)
	for q: StubQuelle in _quellen:
		assert_array(q.geladen).is_empty()


func test_nach_ok_ist_eine_weitere_gruendung_moeglich() -> void:
	# Arrange
	_gruenden()
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Act
	var id: int = _gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_int(id).is_greater(0)
	assert_array(_ergebnisse).is_equal([&"ok", &"ok"])
	assert_int(_platz("A").generation).is_equal(2)


# AC-3: Quellen vor dem Signal, in Anmeldereihenfolge

func test_quellen_erhalten_neue_welt_wert_vor_dem_signal_in_anmeldereihenfolge() -> void:
	# Arrange
	_gruenden()

	# Act
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_array(_ereignisse).is_equal([&"messung", &"einstieg", &"logbuch", &"signal"])
	for q: StubQuelle in _quellen:
		assert_array(q.geladen).is_equal([{"neu": String(q.key)}])


func test_quellen_erhalten_nichts_bei_gescheiterter_gruendung() -> void:
	# Arrange
	_plan(ID_PLATZ_2, FakeAdapter.Modus.ONABORT)
	_gruenden()

	# Act
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	for q: StubQuelle in _quellen:
		assert_array(q.geladen).is_empty()


# AC-4: nicht_verfuegbar und gescheitert

func test_ohne_datenbank_meldet_nicht_verfuegbar_und_schreibt_nichts() -> void:
	# Arrange
	_adapter = FakeAdapter.ohne_datenbank()
	_gruenden(SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG, true)

	# Act
	var id: int = _gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_int(id).is_greater(0)
	assert_array(_ergebnisse).is_equal([&"nicht_verfuegbar"])
	assert_int(_adapter.protokoll().size()).is_equal(0)
	assert_array(_ereignisse).is_equal([&"messung", &"einstieg", &"logbuch", &"signal"])
	assert_bool(_gruendung.offen()).is_false()


func test_fehler_beim_beanspruchen_meldet_gescheitert() -> void:
	# Arrange
	_plan(ID_BEANSPRUCHEN, FakeAdapter.Modus.ONERROR)
	_gruenden()

	# Act
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	assert_object(_platz("A")).is_null()


func test_fehler_des_ersten_platzes_meldet_gescheitert() -> void:
	# Arrange
	_plan(ID_PLATZ_1, FakeAdapter.Modus.ONERROR)
	_gruenden()

	# Act
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	assert_object(_platz("B")).is_null()


func test_fehler_des_zweiten_platzes_meldet_gescheitert() -> void:
	# Arrange
	_plan(ID_PLATZ_2, FakeAdapter.Modus.ONERROR)
	_gruenden()

	# Act
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_array(_ergebnisse).is_equal([&"gescheitert"])


func test_speichermangel_meldet_gescheitert() -> void:
	# Arrange
	_plan(ID_PLATZ_1, FakeAdapter.Modus.SPEICHER_VOLL)
	_gruenden()

	# Act
	_gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_array(_ergebnisse).is_equal([&"gescheitert"])


func test_fristablauf_des_platzschreibens_meldet_gescheitert() -> void:
	# Arrange
	_plan(ID_PLATZ_1, FakeAdapter.Modus.SCHWEIGEN)
	_gruenden()
	_gruendung.welt_anlegen(_abschnitte(), _kopf())
	assert_array(_ergebnisse).is_empty()

	# Act
	_gruendung.sichtbare_zeit_setzen(FRIST_MS)

	# Assert
	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	assert_int(_gruendung.welt_anlegen(_abschnitte(), _kopf())).is_equal(-1)


func _platz_inhalt(name: String) -> Array:
	var bytes: PackedByteArray = _adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer())
	return Array(bytes.slice(PlatzFormat.KOPF_BYTES))


# simulationskern/story-051 AC-5: „Gesperrt“ (woanders geöffnet) verhindert die Gründung.
func test_gesperrter_spielstand_gruendet_nicht() -> void:
	# Arrange
	var ergebnis: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	ergebnis.status = LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT
	ergebnis.adapter_ergebnis = &"woanders_geoeffnet"
	_spielstand.laden_auswerten(ergebnis)
	assert_bool(_spielstand.schreiben_gesperrt()).is_true()
	_gruenden()
	var vorher: int = _adapter.protokoll().size()

	# Act
	var id: int = _gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_int(id).is_equal(-1)
	assert_int(_adapter.protokoll().size()).is_equal(vorher)
	assert_bool(_gruendung.offen()).is_false()
	assert_array(_ergebnisse).is_empty()


func test_nicht_gesperrter_spielstand_legt_die_welt_an() -> void:
	# Arrange
	assert_bool(_spielstand.schreiben_gesperrt()).is_false()
	_gruenden()

	# Act
	var id: int = _gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_int(id).is_greater(0)
	assert_int(_adapter.protokoll().size()).is_greater(0)


# Review 051: „Laden gescheitert“ sperrt die Gründung nicht (GDD spielstand.md: → Bereit nach bestätigter neuer Welt).
func test_laden_gescheitert_gruendet_die_neue_welt() -> void:
	# Arrange
	var ergebnis: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	ergebnis.status = LadePipeline.Status.BESCHAEDIGT
	_spielstand.laden_auswerten(ergebnis)
	assert_bool(_spielstand.schreiben_gesperrt()).is_true()
	_gruenden()

	# Act
	var id: int = _gruendung.welt_anlegen(_abschnitte(), _kopf())

	# Assert
	assert_int(id).is_greater(0)
	assert_int(_adapter.protokoll().size()).is_greater(0)
