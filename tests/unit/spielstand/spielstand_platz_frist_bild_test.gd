## Prüft die Kürzung langer Bilder auf der Platzfrist (ADR-0003 §6, Nachtrag „Lange Bilder“ vom 2026-12-22; GDD
## spielstand.md, Formel `platz_frist_abgelaufen`) beim Sichern und bei der Gründung. Alle Zeiten sind feste Werte.
extends GdUnitTestSuite

const FRIST_MS: int = 5000
const BILD_MAX_MS: int = 100
const LANGES_BILD_MS: int = 700
const BILDER_BIS_FRIST: int = FRIST_MS / BILD_MAX_MS
## Start des Zählers: Die Zeit vor dem Schreiben zählt nicht.
const START_MS: int = 9000
## Auftrags-ID des ersten Platzes einer Gründung (1 Gründung, 2 Beanspruchen).
const ID_PLATZ_1: int = 3

var _adapter: FakeAdapter
var _spielstand: Spielstand
var _ergebnisse: Array[StringName] = []


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_ergebnisse = []


# Baut den Schreiber und beginnt ein Platzschreiben, auf das der Speicher nicht antwortet.
func _schweigend_schreiben() -> PlatzSchreiber:
	_spielstand.sichtbare_zeit_setzen(START_MS)
	var s: PlatzSchreiber = _spielstand.platz_schreiber_bauen(_adapter, StFixture.uhr(), FRIST_MS, 1,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	_adapter.plan_setzen(s.naechste_auftrag_id(), FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	assert_int(s.schreiben({"x": PlatzFormat.Abschnitt.new(1, {"a": 1})}, PlatzKopf.new())).is_greater(0)
	return s


# Meldet `anzahl` lange Bilder ab [constant START_MS].
func _bilder(melden: Callable, anzahl: int, ab: int = 0) -> void:
	for i: int in anzahl:
		melden.call(START_MS + (ab + i + 1) * LANGES_BILD_MS)


func test_lange_bilder_setzen_nicht_gesichert_erst_nach_der_gekuerzten_frist() -> void:
	# Arrange
	_spielstand.frist_bild_max_setzen(BILD_MAX_MS)
	var s: PlatzSchreiber = _schweigend_schreiben()

	# Act / Assert
	_bilder(_spielstand.sichtbare_zeit_setzen, BILDER_BIS_FRIST - 1)
	assert_bool(s.nicht_gesichert()).is_false()
	_bilder(_spielstand.sichtbare_zeit_setzen, 1, BILDER_BIS_FRIST - 1)
	assert_bool(s.nicht_gesichert()).is_true()


func test_hoechstwert_gilt_auch_fuer_einen_schon_gebauten_schreiber() -> void:
	var s: PlatzSchreiber = _schweigend_schreiben()
	_spielstand.frist_bild_max_setzen(BILD_MAX_MS)
	_bilder(_spielstand.sichtbare_zeit_setzen, BILDER_BIS_FRIST - 1)
	assert_bool(s.nicht_gesichert()).is_false()


func test_ohne_hoechstwert_zaehlt_jedes_bild_voll() -> void:
	var s: PlatzSchreiber = _schweigend_schreiben()
	_bilder(_spielstand.sichtbare_zeit_setzen, FRIST_MS / LANGES_BILD_MS + 1)
	assert_bool(s.nicht_gesichert()).is_true()


func test_gruendung_scheitert_bei_langen_bildern_erst_nach_der_gekuerzten_frist() -> void:
	# Arrange: über die Hülle des Hosts, die den Wert an die echte Gründung weitergibt
	var g: HostGruendung = HostGruendung.new(_spielstand, FRIST_MS)
	g.binden(_adapter, StFixture.uhr())
	g.frist_bild_max_setzen(BILD_MAX_MS)
	g.welt_angelegt.connect(func(_id: int, e: StringName) -> void: _ergebnisse.append(e))
	g.sichtbare_zeit_setzen(START_MS)
	_adapter.plan_setzen(ID_PLATZ_1, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.schema_version = 1
	assert_int(g.welt_anlegen({"kern": StFixture.kern_abschnitt()}, kopf)).is_greater(0)

	# Act / Assert
	_bilder(g.sichtbare_zeit_setzen, BILDER_BIS_FRIST - 1)
	assert_array(_ergebnisse).is_empty()
	_bilder(g.sichtbare_zeit_setzen, 1, BILDER_BIS_FRIST - 1)
	assert_array(_ergebnisse).is_equal([&"gescheitert"])
