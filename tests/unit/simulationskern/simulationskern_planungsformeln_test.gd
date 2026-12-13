## Prüft die Planungsformeln der Klasse B (Story 022, AC-27 und AC-28).
## Eingaben und Erwartungen stehen in `planung_eingaben.json`.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/simulationskern/planung_eingaben.json"

var _f: Dictionary = {}
var _b: Dictionary = {}


func before_test() -> void:
	var text: String = FileAccess.get_file_as_string(FIXTURE)
	_f = JSON.parse_string(text)
	_b = _f["klasse_b"]


func _budget(render_us: int) -> int:
	return Planung.scheiben_budget(int(_b["frame_us"]), render_us, int(_b["reserve_us"]), int(_b["budget_min_us"]), int(_b["budget_max_us"]))


func _fenster(liste: Array) -> Array[int]:
	var aus: Array[int] = []
	for w: Variant in liste:
		aus.append(int(w))
	return aus


func test_scheiben_budget_normal_und_klemmung() -> void:
	# AC-27
	var f: Dictionary = _f["scheiben_budget"]

	assert_int(_budget(int(f["normal"]["render_us"]))).is_equal(int(f["normal"]["erwartet"]))
	assert_int(_budget(int(f["render_sehr_hoch"]["render_us"]))).is_equal(int(_b["budget_min_us"]))
	assert_int(_budget(int(f["render_null_deckelt"]["render_us"]))).is_equal(int(_b["budget_max_us"]))


func test_scheiben_anzahl_null_eins_und_aufgerundet() -> void:
	# AC-27
	var f: Dictionary = _f["scheiben_anzahl"]
	var budget: int = _budget(int(_b["render_us"]))

	for name: String in f:
		var fall: Dictionary = f[name]
		var ergebnis: int = Planung.scheiben_anzahl(int(fall["abwesenheit_s"]), int(fall["rechenzeit_us"]), budget)
		assert_int(ergebnis).override_failure_message(name).is_equal(int(fall["erwartet"]))


func test_q_ns_mittel_und_deckel() -> void:
	# AC-27
	var f: Dictionary = _f["q_ns"]
	var deckel: int = int(_b["q_ns_deckel"])

	assert_int(Planung.q_ns(int(f["mittel"]["ereignisse_pro_tag"]), int(f["mittel"]["c_e_us"]), deckel)).is_equal(int(f["mittel"]["erwartet"]))
	assert_int(Planung.q_ns(int(f["deckel"]["ereignisse_pro_tag"]), int(f["deckel"]["c_e_us"]), deckel)).is_equal(deckel)


func test_nachhol_rechenzeit_zwei_tage() -> void:
	# AC-27
	var f: Dictionary = _f["nachhol_rechenzeit"]

	assert_int(Planung.nachhol_rechenzeit(int(f["abwesenheit_s"]), int(f["q_ns"]))).is_equal(int(f["erwartet"]))


func test_ereignis_puffer_ueberspringen_zwei_tage_und_deckel() -> void:
	# AC-27
	var f: Dictionary = _f["ereignis_puffer"]
	var pro_tag: int = int(_b["ereignisse_pro_tag"])
	var puffer_max: int = int(_b["puffer_max"])

	for name: String in f:
		var fall: Dictionary = f[name]
		var erwartet: int = puffer_max if fall.has("erwartet_ist_puffer_max") else int(fall["erwartet"])
		var ergebnis: int = Planung.ereignis_puffer(int(fall["zeitraffer_us"]), int(fall["abwesenheit_s"]), pro_tag, puffer_max)
		assert_int(ergebnis).override_failure_message(name).is_equal(erwartet)


func test_nachhol_wandzeit_zwei_tage() -> void:
	# AC-28
	var f: Dictionary = _f["nachhol_wandzeit"]

	var ergebnis: int = Planung.nachhol_wandzeit(int(f["scheiben_anzahl"]), int(_b["frame_us"]), int(_b["render_us"]), int(f["scheiben_budget_us"]), int(_b["reserve_us"]))

	assert_int(ergebnis).is_equal(int(f["erwartet"]))


func test_nachhol_tempo_zwei_tage() -> void:
	# AC-28
	var f: Dictionary = _f["nachhol_tempo"]

	var ergebnis: int = Planung.nachhol_tempo(int(_b["frame_us"]), int(_b["render_us"]), int(f["scheiben_budget_us"]), int(_b["reserve_us"]), int(f["q_ns"]))

	assert_int(ergebnis).is_equal(int(f["erwartet"]))


func test_nachhol_tempo_schuetzt_vor_q_null() -> void:
	var tempo: int = Planung.nachhol_tempo(int(_b["frame_us"]), int(_b["render_us"]), 8667, int(_b["reserve_us"]), 0)

	assert_int(tempo).is_greater(0)


func test_kontroll_rechenzeit_faelle() -> void:
	# AC-28
	var f: Dictionary = _f["kontroll_rechenzeit"]

	for name: String in f:
		var fall: Dictionary = f[name]
		var ergebnis: int = Planung.kontroll_rechenzeit(int(fall["k"]), _fenster(fall["fenster_s"]), int(fall["abwesenheit_s"]), int(_b["zwischenstand_us"]), int(fall["q_ns"]))
		assert_int(ergebnis).override_failure_message(name).is_equal(int(fall["erwartet"]))


func test_prognose_rechenzeit_schneidet_ab() -> void:
	# AC-28
	var f: Dictionary = _f["prognose_rechenzeit"]

	var ergebnis: int = Planung.prognose_rechenzeit(int(_b["fork_us"]), int(f["horizont_s"]), int(f["q_ns"]))

	assert_int(ergebnis).is_equal(int(f["erwartet"]))
