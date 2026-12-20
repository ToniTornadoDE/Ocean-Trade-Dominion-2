## Prüft `ki_zug` im echten Kern (KI Story 004, AC-1, AC-2): Phase in den Regeldaten, erster Zug, 24 Züge je Tag.
## Integrationstest, weil er Regeldaten-Dateien liest und den echten Kern baut.
extends GdUnitTestSuite

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")


func _ki(l: Szenarien.Lauf) -> KiReederei:
	return l.a.system(&"ki") as KiReederei


# AC-1/AC-2: Phase 60 (nach `stichtag` 50, vor Kommandos 255) steht in den Regeldaten des MVP und der KI-Welt.
func test_ac2_ereignisphasen_in_den_regeldaten() -> void:
	for pfad: String in [KiWeltKlasse.PFAD_KI0, "res://assets/data/regeldaten/regeldaten.json"]:
		var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(pfad), "", "", "")
		assert_bool(befund.ist_gueltig()).is_true()
		var phasen: Dictionary = befund.regeln.ereignisphasen()
		assert_int(phasen[&"ki_zug"] as int).is_equal(60)
		assert_int(phasen[&"stichtag"] as int).is_equal(50)


# AC-1: Anlage bei +0: der erste Zug liegt bei +3600 mit der Quelle q(K2).
func test_ac1_erster_zug_im_kern_bei_plus_3600() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var liste: Array[Ereignis] = _ki(l).geplante_ereignisse()
	assert_int(liste.size()).is_equal(1)
	assert_int(liste[0].zeit - l.s0).is_equal(3600)
	assert_int(liste[0].quelle).is_equal(25_165_823)


# AC-2: Bis +86 400 laufen 24 Züge: nach jeder Stunde steht der nächste genau 3600 s später (keiner fehlt).
func test_ac2_vierundzwanzig_zuege_in_einem_tag() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	for stunde: int in range(1, 25):
		Szenarien.laufen(l, s, stunde * 3600)
		var liste: Array[Ereignis] = _ki(l).geplante_ereignisse()
		assert_int(liste.size()).is_equal(1)
		assert_int(liste[0].zeit - l.s0).is_equal((stunde + 1) * 3600)
	assert_int(_ki(l).fehlerzaehler()).is_equal(0)
	assert_array(l.a.startfehler).is_empty()
