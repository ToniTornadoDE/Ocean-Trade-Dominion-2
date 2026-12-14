## Prüft die Wirkung von `linie_aufloesen` (Liniennetz Story 018, AC-35, AC-49, AC-63 Teil
## `linie_aufloesen`, Meldereihenfolge Schiffe vor Fracht).
extends GdUnitTestSuite

const SPIELER: int = 1
const ANDERER: int = 2
const LINIE: int = 8388608



## Fake der [SchiffeApi]: zeichnet `linie_aufgeloest` auf und die Reihenfolge im gemeinsamen Protokoll.
class SchiffeFake extends SchiffeApi:
	var aufgeloest: Array[int] = []
	var zustand: LiniennetzZustand = null
	var status_bei_meldung: int = -1
	var protokoll: Array[StringName] = []

	func kai_zugewiesen(_schiff: int) -> void:
		return

	func takt_geaendert(_linie: int) -> void:
		return

	func linie_aufgeloest(linie: int) -> void:
		aufgeloest.append(linie)
		protokoll.append(&"schiffe")
		if zustand != null:
			status_bei_meldung = zustand.linie(linie).status

	func schiff_anlegen_pruefen(_besitzer: int, _hafen: int, _klasse: int) -> PruefErgebnis:
		return PruefErgebnis.new()

	func schiff_anlegen(_quelle: int, _besitzer: int, _hafen: int, _klasse: int) -> void:
		return


## Fracht-Fake, der die Reihenfolge ins Protokoll des Schiffe-Fakes schreibt.
class ReihenFracht extends "res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd":
	var protokoll: Array[StringName] = []

	func linie_aufgeloest(linie: int) -> void:
		super.linie_aufgeloest(linie)
		protokoll.append(&"fracht")


class Aufbau extends RefCounted:
	var zustand: LiniennetzZustand = LiniennetzZustand.new()
	var wirkung: LinieAufloesenWirkung = LinieAufloesenWirkung.new(LinieAufloesenPruefung.new())
	var schiffe: SchiffeFake = SchiffeFake.new()
	var fracht: ReihenFracht = ReihenFracht.new()


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.schiffe.zustand = a.zustand
	var folge: Array[int] = [1, 2, 3]
	a.zustand.setzen(Linie.new(LINIE, SPIELER, folge, 3))
	return a


func _loesen(a: Aufbau, linie: int, besitzer: int) -> StringName:
	return a.wirkung.anwenden(a.zustand, a.schiffe, a.fracht, linie, besitzer)


func test_ac35_aktive_linie_wird_aufgeloest_und_bleibt() -> void:
	var a: Aufbau = _bauen()
	assert_str(_loesen(a, LINIE, SPIELER)).is_empty()
	assert_int(a.zustand.anzahl()).is_equal(1)
	assert_bool(a.zustand.hat(LINIE)).is_true()
	var l: Linie = a.zustand.linie(LINIE)
	assert_int(l.status).is_equal(Linie.Status.AUFGELOEST)
	assert_int(l.quelle).is_equal(LINIE)
	assert_array(l.haefen).is_equal([1, 2, 3])
	assert_array(a.schiffe.aufgeloest).is_equal([LINIE])
	assert_array(a.fracht.aufgeloest).is_equal([LINIE])


func test_ac35_lage_ist_nicht_gespeichert() -> void:
	# Die Lage ist abgeleitet (Abschnitt kodiert nichts Abgeleitetes); die Linie hat kein Lagefeld.
	var l: Linie = Linie.new()
	for eigenschaft: Dictionary in l.get_property_list():
		assert_bool(str(eigenschaft["name"]).contains("lage")).is_false()


func test_meldereihenfolge_schiffe_vor_fracht_je_einmal() -> void:
	var a: Aufbau = _bauen()
	var gemeinsam: Array[StringName] = []
	a.schiffe.protokoll = gemeinsam
	a.fracht.protokoll = gemeinsam
	_loesen(a, LINIE, SPIELER)
	assert_array(gemeinsam).is_equal([&"schiffe", &"fracht"])
	assert_int(a.schiffe.aufgeloest.size()).is_equal(1)
	assert_int(a.fracht.aufgeloest.size()).is_equal(1)


func test_zustand_ist_vor_der_meldung_geaendert() -> void:
	var a: Aufbau = _bauen()
	_loesen(a, LINIE, SPIELER)
	assert_int(a.schiffe.status_bei_meldung).is_equal(Linie.Status.AUFGELOEST)


func test_ac49_wirkung_plant_und_reserviert_nichts() -> void:
	var a: Aufbau = _bauen()
	var l: Linie = a.zustand.linie(LINIE)
	l.hin.letzte_abfahrt = 5000
	l.hin.abstaende.append(900)
	l.zaehler_abfahrt = 4
	_loesen(a, LINIE, SPIELER)
	assert_int(l.hin.letzte_abfahrt).is_equal(5000)
	assert_array(l.hin.abstaende).is_equal([900])
	assert_int(l.zaehler_abfahrt).is_equal(4)
	assert_int(l.takt_stufe).is_equal(3)
	assert_int(l.zurueck.letzte_abfahrt).is_equal(Linie.KEINE)
	assert_array(a.schiffe.aufgeloest).is_equal([LINIE])


func test_ac63_abgelehnt_unbekannt_keine_meldung() -> void:
	var a: Aufbau = _bauen()
	assert_str(_loesen(a, LINIE + 1, SPIELER)).is_equal(LinieAufloesenPruefung.GRUND_LINIE_UNBEKANNT)
	assert_array(a.schiffe.aufgeloest).is_empty()
	assert_array(a.fracht.aufgeloest).is_empty()
	assert_int(a.zustand.linie(LINIE).status).is_equal(Linie.Status.AKTIV)


func test_ac63_abgelehnt_fremder_besitzer_keine_meldung() -> void:
	var a: Aufbau = _bauen()
	assert_str(_loesen(a, LINIE, ANDERER)).is_equal(LinieAufloesenPruefung.GRUND_NICHT_BESITZER)
	assert_array(a.schiffe.aufgeloest).is_empty()
	assert_array(a.fracht.aufgeloest).is_empty()
	assert_int(a.zustand.linie(LINIE).status).is_equal(Linie.Status.AKTIV)


func test_ac63_abgelehnt_schon_aufgeloest_keine_zweite_meldung() -> void:
	var a: Aufbau = _bauen()
	_loesen(a, LINIE, SPIELER)
	assert_str(_loesen(a, LINIE, SPIELER)).is_equal(LinieAufloesenPruefung.GRUND_LINIE_AUFGELOEST)
	assert_array(a.schiffe.aufgeloest).is_equal([LINIE])
	assert_array(a.fracht.aufgeloest).is_equal([LINIE])


func test_nicht_verdrahtete_empfaenger_sind_erlaubt() -> void:
	var a: Aufbau = _bauen()
	assert_str(a.wirkung.anwenden(a.zustand, null, null, LINIE, SPIELER)).is_empty()
	assert_int(a.zustand.linie(LINIE).status).is_equal(Linie.Status.AUFGELOEST)
