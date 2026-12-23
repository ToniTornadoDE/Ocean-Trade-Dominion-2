## Spielstand-Story 050, AC-4 und AC-5 (Teil ohne `host.gd`): Import-Weg [HostImport] (ADR-0002 §19 Abschnitte 2 und 3).
## Prüfen mit den Systemen und Quellen des laufenden Spiels, Ersetzen über den Adapter des laufenden Spiels, Neulade-
## Callable genau einmal nach `ok` und nach dem Scheitern nach dem ersten Platz, nie nach dem Scheitern im Beanspruchen,
## im ersten Platz oder bei `woanders_geoeffnet`. Danach lädt eine neue Ladepipeline auf demselben Speicher L1 mit
## `import_geladen`. Reine Logik gegen [FakeAdapter]; die Neulade-Callable zählt nur.
extends GdUnitTestSuite

const ALT_NUMMER: int = 7
## Auftrags-IDs des Ablaufs: 1 Ersetzen, 2 Beanspruchen, 3 erster Platz, 4 zweiter Platz, 5 Journal.
const AUFTRAG_BEANSPRUCHEN: int = 2
const AUFTRAG_PLATZ_ERSTER: int = 3
const AUFTRAG_PLATZ_ZWEITER: int = 4
const FREMDER_AUFTRAG: int = 900


class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _import: HostImport
var _neu_geladen: int
var _ergebnisse: Array[StringName]


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_neu_geladen = 0
	_ergebnisse = []
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.sicherungsnummer = ALT_NUMMER
	kopf.generation = 0
	_adapter.schreiben(500, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(),
			PlatzFormat.bauen(kopf, {"x": PlatzFormat.Abschnitt.new(1, {"a": 1})}, StFixture.uhr()).bytes, 0)
	_import = HostImport.new(_spielstand, _adapter, func() -> Array: return ErsetzenAufbau.systeme(),
			func() -> Dictionary: return ErsetzenAufbau.quellen(), func() -> void: _neu_geladen += 1)
	_import.ersetzt.connect(func(ergebnis: StringName) -> void: _ergebnisse.append(ergebnis))


func _ersetzen(anzahl: int) -> int:
	var pruefung: ImportPruefung = _import.pruefen(ErsetzenAufbau.block(anzahl))
	return _import.ersetzen(pruefung)


func _neu_laden() -> LadeErgebnis:
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, StubPruefer.new())
	pipeline.starten()
	return Spielstand.new().lade_ergebnis_bauen(pipeline.ergebnis())


# AC-5

func test_pruefen_mit_den_systemen_des_spiels_erlaubt_das_ersetzen() -> void:
	# Act
	var pruefung: ImportPruefung = _import.pruefen(ErsetzenAufbau.block(2))

	# Assert
	assert_bool(pruefung.ersetzen_erlaubt()).is_true()
	assert_int(_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer()).size()).is_greater(0)


func test_nach_dem_ersetzen_laedt_der_neue_lauf_l1_mit_import_geladen() -> void:
	# Act
	assert_int(_ersetzen(2)).is_greater_equal(0)
	var le: LadeErgebnis = _neu_laden()

	# Assert
	assert_array(_ergebnisse).is_equal([&"ok"])
	assert_str(String(le.code)).is_equal("L1")
	assert_bool(le.import_geladen).is_true()
	assert_bool(le.eintraege_fehlen).is_false()


# AC-4

func test_gelungenes_ersetzen_ruft_die_neulade_callable_genau_einmal() -> void:
	_ersetzen(2)

	assert_int(_neu_geladen).is_equal(1)


func test_scheitern_nach_dem_ersten_platz_ruft_die_neulade_callable_einmal() -> void:
	_adapter.plan_setzen(AUFTRAG_PLATZ_ZWEITER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT))

	_ersetzen(2)

	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	assert_int(_neu_geladen).is_equal(1)


func test_scheitern_im_beanspruchen_laedt_nicht_neu() -> void:
	_adapter.plan_setzen(AUFTRAG_BEANSPRUCHEN, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))

	_ersetzen(2)

	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	assert_int(_neu_geladen).is_equal(0)


func test_scheitern_im_ersten_platz_laedt_nicht_neu() -> void:
	_adapter.plan_setzen(AUFTRAG_PLATZ_ERSTER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))

	_ersetzen(2)

	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	assert_int(_neu_geladen).is_equal(0)


func test_woanders_geoeffnet_laedt_nicht_neu() -> void:
	# Arrange: ein anderes Fenster beansprucht, bevor der erste Platz schreibt
	var ausgeloest: Array[bool] = [false]
	_adapter.fertig.connect(func(id: int, _e: StringName, _d: PackedByteArray) -> void:
		if id == AUFTRAG_BEANSPRUCHEN and not ausgeloest[0]:
			ausgeloest[0] = true
			_adapter.beanspruchen(FREMDER_AUFTRAG, true))

	# Act
	_ersetzen(2)

	# Assert
	assert_array(_ergebnisse).is_equal([&"woanders_geoeffnet"])
	assert_int(_neu_geladen).is_equal(0)


func test_zweites_ersetzen_waehrend_eines_laufenden_beginnt_nicht() -> void:
	# Arrange: der erste Platz antwortet nie
	_adapter.plan_setzen(AUFTRAG_PLATZ_ERSTER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	_ersetzen(2)

	# Act
	var zweites: int = _ersetzen(2)

	# Assert
	assert_int(zweites).is_equal(-1)
	assert_int(_neu_geladen).is_equal(0)


# Zeichnen während des Ersetzens (Story 050, Befund vom 2026-12-23): Bilder verdrängen im Web die Antworten der Datenbank.

class FakeBildausgabe extends HostImport.Bildausgabe:
	var gesetzt: Array[bool] = []

	func setzen(an: bool) -> void:
		gesetzt.append(an)


func _import_mit_bildausgabe() -> FakeBildausgabe:
	var bild: FakeBildausgabe = FakeBildausgabe.new()
	_import.bildausgabe_setzen(bild)
	return bild


func test_ersetzen_haelt_das_zeichnen_erst_nach_dem_naechsten_bild_an() -> void:
	# Arrange: der erste Platz antwortet nie, das Ersetzen bleibt offen
	_adapter.plan_setzen(AUFTRAG_PLATZ_ERSTER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	var bild: FakeBildausgabe = _import_mit_bildausgabe()

	# Act
	_ersetzen(2)
	var vor_dem_bild: Array[bool] = bild.gesetzt.duplicate()
	bild.gezeichnet.emit()
	bild.gezeichnet.emit()

	# Assert: „Wird ersetzt …“ steht noch im Bild, danach ist genau einmal Ruhe
	assert_array(vor_dem_bild).is_empty()
	assert_array(bild.gesetzt).is_equal([false])


func test_scheitern_schaltet_das_zeichnen_wieder_ein() -> void:
	# Arrange: das Bild kommt, während der erste Platz noch schreibt; danach scheitert er
	_adapter.plan_setzen(AUFTRAG_PLATZ_ERSTER, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	var bild: FakeBildausgabe = _import_mit_bildausgabe()
	_ersetzen(2)
	bild.gezeichnet.emit()

	# Act
	_adapter.fertig.emit(AUFTRAG_PLATZ_ERSTER, &"gescheitert", PackedByteArray())

	# Assert
	assert_array(_ergebnisse).is_equal([&"gescheitert"])
	assert_array(bild.gesetzt).is_equal([false, true])


func test_beendetes_ersetzen_haelt_das_zeichnen_nicht_mehr_an() -> void:
	# Arrange
	var bild: FakeBildausgabe = _import_mit_bildausgabe()

	# Act: Der Fake antwortet sofort, das Bild kommt erst danach
	_ersetzen(2)
	bild.gezeichnet.emit()

	# Assert
	assert_array(_ergebnisse).is_equal([&"ok"])
	assert_array(bild.gesetzt).not_contains([false])


func test_abgelehntes_ersetzen_laesst_das_zeichnen_an() -> void:
	# Arrange
	var bild: FakeBildausgabe = _import_mit_bildausgabe()

	# Act
	var id: int = _import.ersetzen(null)
	bild.gezeichnet.emit()

	# Assert
	assert_int(id).is_equal(-1)
	assert_array(bild.gesetzt).is_empty()
