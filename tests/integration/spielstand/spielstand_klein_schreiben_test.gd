## `SpeicherPort.klein_schreiben` der Produktions-Brücke (ADR-0002 Key Interfaces `klein_schreiben(schluessel, wert)`,
## Tabelle der Stores: `klein` trägt `zuletzt_aktiv` und `zielzeit` als Text-Schlüssel; §4 Wächter; §9 Schritt 3 liest sie
## in `LadeErgebnis`). Befund messung/007 AC-26 vom 2026-12-22: Die Brücke lehnte jeden Aufruf mit −1 ab, `zuletzt_aktiv`
## stand nie im Speicher, und jedes Neuladen galt als Öffnen. Echter Weg: [SpeicherBruecke] → [ZwischenstandSchreiber] →
## [FakeAdapter], Rundweg über die [LadePipeline].
extends GdUnitTestSuite


class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _bruecke: SpeicherBruecke
var _ergebnisse: Dictionary = {}


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_ergebnisse = {}
	_adapter.beanspruchen(1, false)
	_spielstand.platz_schreiber_bauen(_adapter, StFixture.uhr(), 5000, 1, SicherungRegeln.UNGUELTIG,
			SicherungRegeln.UNGUELTIG)
	_bruecke = SpeicherBruecke.new(_spielstand, null, Callable(), 1)
	_bruecke.geschrieben.connect(func(id: int, ergebnis: StringName) -> void: _ergebnisse[id] = ergebnis)


func _klein(schluessel: String) -> PackedByteArray:
	return _adapter.wert_lesen(AdapterFormat.STORE_KLEIN, schluessel.to_utf8_buffer())


func test_zuletzt_aktiv_wird_als_int64_in_klein_geschrieben_und_bestaetigt() -> void:
	# Act
	var id: int = _bruecke.klein_schreiben(&"zuletzt_aktiv", 1_700_086_400)
	_adapter.vorruecken(10000)

	# Assert
	assert_int(id).is_greater(0)
	assert_str(String(_ergebnisse.get(id, &""))).is_equal("ok")
	assert_array(_klein("zuletzt_aktiv")).is_equal(AdapterFormat.int_zu_bytes(1_700_086_400))


func test_zielzeit_wird_geschrieben_und_ein_zweiter_wert_ersetzt_den_ersten() -> void:
	# Act
	_bruecke.klein_schreiben(&"zielzeit", 7200)
	_adapter.vorruecken(10000)
	_bruecke.klein_schreiben(&"zielzeit", 9000)
	_adapter.vorruecken(10000)

	# Assert
	assert_array(_klein("zielzeit")).is_equal(AdapterFormat.int_zu_bytes(9000))


func test_die_ladepipeline_liest_die_geschriebenen_werte_zurueck() -> void:
	# Arrange
	_bruecke.klein_schreiben(&"zuletzt_aktiv", 777)
	_bruecke.klein_schreiben(&"zielzeit", 888)
	_adapter.vorruecken(10000)

	# Act
	var pipeline: LadePipeline = LadePipeline.new(_adapter, StubPruefer.new(), 9000)
	pipeline.starten()
	_adapter.vorruecken(10000)

	# Assert: die Pipeline liest `klein` auch ohne Platz (§9 Schritt 3)
	assert_int(pipeline.ergebnis().zuletzt_aktiv).is_equal(777)
	assert_int(pipeline.ergebnis().zielzeit).is_equal(888)


func test_fremder_schluessel_wird_abgelehnt_und_schreibt_nichts() -> void:
	# Act: `generation` gehört dem Wächter, `kontroll_versuch` dem Zwischenstand-Schreiber
	var a: int = _bruecke.klein_schreiben(&"generation", 99)
	var b: int = _bruecke.klein_schreiben(&"kontroll_versuch", 5)
	_adapter.vorruecken(10000)

	# Assert
	assert_int(a).is_equal(-1)
	assert_int(b).is_equal(-1)
	assert_array(_klein("kontroll_versuch")).is_empty()


func test_ohne_spielstand_schreiber_bleibt_es_bei_minus_eins() -> void:
	var leer: SpeicherBruecke = SpeicherBruecke.new(Spielstand.new(), null, Callable())
	leer.senke_setzen(func(_weg: StringName) -> void: pass)

	assert_int(leer.klein_schreiben(&"zuletzt_aktiv", 1)).is_equal(-1)
