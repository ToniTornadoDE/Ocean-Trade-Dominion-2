## Obergrenze von `kommando_pruefen` je Zug (Story ki/018, AC-44, TR-ki-004): höchstens 8 Aufrufe; die vierte Vorprüfung
## ist die letzte (Gegenlauf in `ki_s2_s3_grundsatz_kai_test`). Unit-Test ohne Kern und ohne Dateizugriff.
extends GdUnitTestSuite

const Bau := preload("res://tests/support/ki/ki_leiter_bau.gd")


func _kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = Bau.KI
	return k


func test_achte_pruefung_geht_durch_neunte_nicht() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var leiter: KiPruefleiter = Bau.leiter(port)
	var aufrufe: Array = []
	leiter.beobachter = func(name: StringName, _a: Array) -> void: aufrufe.append(name)
	for i: int in KiPruefleiter.PRUEFEN_MAX:
		assert_object(leiter.pruefen(_kommando())).is_not_null()
	assert_int(port.geprueft.size()).is_equal(8)
	# Gegenlauf zur Grenze: ab dem neunten Aufruf fragt die Leiter den Port nicht mehr und meldet nichts.
	assert_object(leiter.pruefen(_kommando())).is_null()
	assert_int(port.geprueft.size()).is_equal(8)
	assert_int(aufrufe.size()).is_equal(8)


func test_grenze_ist_8_und_vorpruefungen_4() -> void:
	assert_int(KiPruefleiter.PRUEFEN_MAX).is_equal(8)
	assert_int(KiPruefleiter.VORPRUEFEN_MAX).is_equal(4)


func test_neuer_zug_zaehlt_von_vorn() -> void:
	var port: Bau.PortDouble = Bau.PortDouble.new()
	var leiter: KiPruefleiter = Bau.leiter(port)
	for i: int in KiPruefleiter.PRUEFEN_MAX:
		leiter.pruefen(_kommando())
	assert_object(leiter.pruefen(_kommando())).is_null()
	# `laufen` setzt den Zähler zurück: im nächsten Zug (leeres Lagebild, Ruhe) fragt der Port wieder.
	leiter.laufen(Bau.lage(0), 3600)
	assert_object(leiter.pruefen(_kommando())).is_not_null()
