## Prüft die Prüfkette von `takt_setzen` (Liniennetz Story 008, AC-37 Zeilen `takt_setzen`, AC-54 Prüfteil,
## ADR-0005 §4, TR-liniennetz-004).
extends GdUnitTestSuite

const R1_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/regeldaten_r1.json"
const SPIELER: int = 1
const ANDERER: int = 2
const QUELLE: int = 100


func _pruefung() -> TaktSetzenPruefung:
	var wurzel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R1_PFAD))
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(wurzel["liniennetz"])
	assert_bool(p.ok()).is_true()
	return TaktSetzenPruefung.new(p.regeldaten)


func _zustand(stufe: int = 2, status: Linie.Status = Linie.Status.AKTIV) -> LiniennetzZustand:
	var z: LiniennetzZustand = LiniennetzZustand.new()
	var haefen: Array[int] = [1, 2]
	var linie: Linie = Linie.new(QUELLE, SPIELER, haefen, stufe)
	linie.status = status
	z.setzen(linie)
	return z


func test_ac37_gueltig() -> void:
	assert_str(_pruefung().pruefen(_zustand(2), SPIELER, QUELLE, 1)).is_equal("")


func test_ac37_linie_unbekannt() -> void:
	assert_str(_pruefung().pruefen(_zustand(), SPIELER, 999, 1)).is_equal("linie_unbekannt")


func test_ac54_zustand_ohne_linie() -> void:
	assert_str(_pruefung().pruefen(LiniennetzZustand.new(), SPIELER, QUELLE, 1)).is_equal("linie_unbekannt")


func test_ac37_nicht_besitzer() -> void:
	assert_str(_pruefung().pruefen(_zustand(), ANDERER, QUELLE, 1)).is_equal("nicht_besitzer")


func test_ac37_linie_aufgeloest() -> void:
	var z: LiniennetzZustand = _zustand(2, Linie.Status.AUFGELOEST)
	assert_str(_pruefung().pruefen(z, SPIELER, QUELLE, 1)).is_equal("linie_aufgeloest")


func test_ac37_takt_ungueltig() -> void:
	assert_str(_pruefung().pruefen(_zustand(), SPIELER, QUELLE, 4)).is_equal("takt_ungueltig")
	assert_str(_pruefung().pruefen(_zustand(), SPIELER, QUELLE, -1)).is_equal("takt_ungueltig")


func test_ac37_takt_unveraendert() -> void:
	assert_str(_pruefung().pruefen(_zustand(2), SPIELER, QUELLE, 2)).is_equal("takt_unveraendert")


func test_zwei_verstoesse_unbekannt_vor_nicht_besitzer() -> void:
	assert_str(_pruefung().pruefen(_zustand(), ANDERER, 999, 1)).is_equal("linie_unbekannt")


func test_zwei_verstoesse_nicht_besitzer_vor_aufgeloest() -> void:
	var z: LiniennetzZustand = _zustand(2, Linie.Status.AUFGELOEST)
	assert_str(_pruefung().pruefen(z, ANDERER, QUELLE, 1)).is_equal("nicht_besitzer")


func test_zwei_verstoesse_aufgeloest_vor_ungueltig() -> void:
	var z: LiniennetzZustand = _zustand(2, Linie.Status.AUFGELOEST)
	assert_str(_pruefung().pruefen(z, SPIELER, QUELLE, 4)).is_equal("linie_aufgeloest")


func test_zwei_verstoesse_ungueltig_vor_unveraendert() -> void:
	assert_str(_pruefung().pruefen(_zustand(4), SPIELER, QUELLE, 4)).is_equal("takt_ungueltig")


func test_gruende_reihenfolge() -> void:
	var erwartet: Array[StringName] = [
		&"linie_unbekannt", &"nicht_besitzer", &"linie_aufgeloest", &"takt_ungueltig", &"takt_unveraendert"]
	assert_array(TaktSetzenPruefung.GRUENDE).is_equal(erwartet)


func test_stufe_nicht_erreichbar_wird_nicht_abgelehnt() -> void:
	# Jede Stufe 0..3 ist gültig; die Schiffe der Linie spielen für die Prüfung keine Rolle.
	for s: int in [0, 1, 3]:
		assert_str(_pruefung().pruefen(_zustand(2), SPIELER, QUELLE, s)).is_equal("")


func test_pruefung_aendert_zustand_nicht() -> void:
	var z: LiniennetzZustand = _zustand(2)
	var vorher_stufe: int = z.linie(QUELLE).takt_stufe
	var vorher_seit: int = z.linie(QUELLE).takt_seit
	_pruefung().pruefen(z, SPIELER, QUELLE, 1)
	_pruefung().pruefen(z, SPIELER, QUELLE, 4)
	assert_int(z.linie(QUELLE).takt_stufe).is_equal(vorher_stufe)
	assert_int(z.linie(QUELLE).takt_seit).is_equal(vorher_seit)
	assert_int(z.linien().size()).is_equal(1)
