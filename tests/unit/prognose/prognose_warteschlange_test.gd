## Prognose Story 001: Die Warteschlange des [PrognosePort] ohne Kern.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")


func _kandidaten() -> Array[Kommando]:
	var k: Array[Kommando] = []
	var kommando: Kommando = Kommando.new()
	kommando.art = &"takt_setzen"
	kommando.besitzer = 1
	k.append(kommando)
	return k


func test_nummern_steigen_ab_eins() -> void:
	var p: Prognose = _prognose()
	assert_int(p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")).is_equal(1)
	assert_int(p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"wahl")).is_equal(2)
	assert_bool(p.anforderungen_offen()).is_true()
	assert_int(p.forks_angelegt()).is_equal(0)


func test_verarbeiten_ohne_kern_aendert_nichts() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	p.anforderungen_verarbeiten(null)
	assert_bool(p.anforderungen_offen()).is_true()
	assert_array(p.laeufe()).is_empty()


func test_rechner_hat_keine_arbeit() -> void:
	var p: Prognose = _prognose()
	assert_bool(p.rechner().hat_arbeit()).is_false()
	assert_bool(p.rechner().erstanzeige()).is_false()


func _prognose() -> Prognose:
	var p: Prognose = Prognose.new(Callable())
	EINSTELLUNGEN.verdrahten(p)
	return p
