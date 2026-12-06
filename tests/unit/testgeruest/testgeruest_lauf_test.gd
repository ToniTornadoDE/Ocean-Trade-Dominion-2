## Beispieltest: beweist, dass gdUnit4 kopflos startet, Testsuiten unter
## res://tests findet und Ergebnisse auswertet (ADR-0008, Validation Criteria:
## "--import gefolgt vom Testbefehl liefert Exit-Code 0 mit mindestens einem Test").
## Prüft absichtlich keine Spiellogik; wird ersetzt oder ergänzt, sobald die
## ersten Fakes unter tests/support/ entstehen (ADR-0008, Migration Plan Schritt 2).
extends GdUnitTestSuite


func test_ganzzahl_addition_liefert_summe() -> void:
	# Arrange — Grenzwertnahe Ganzzahlen: der Kern rechnet nur mit int (ADR-0001).
	var links: int = 2 ** 62
	var rechts: int = 2 ** 62 - 1

	# Act
	var summe: int = links + rechts

	# Assert — 2^63 - 1 ist das größte int64 in GDScript.
	assert_int(summe).is_equal(9223372036854775807)


func test_refcounted_objekt_wird_ohne_orphan_freigegeben() -> void:
	# Arrange — RefCounted erzeugt keine Orphans (ADR-0008, Abschnitt 1).
	var objekt: RefCounted = RefCounted.new()

	# Act
	var ist_gueltig: bool = is_instance_valid(objekt)

	# Assert
	assert_bool(ist_gueltig).is_true()


func test_node_mit_auto_free_hinterlaesst_keinen_orphan() -> void:
	# Arrange — Knoten müssen mit auto_free freigegeben werden (ADR-0008,
	# Implementation Guidelines); sonst endet der Lauf mit Exit-Code 101.
	var knoten: Node = auto_free(Node.new())

	# Act
	knoten.name = "Probe"

	# Assert
	assert_str(String(knoten.name)).is_equal("Probe")
