## Prognose Story 016: Typprüfung der Ablage beim Laden aus fremdem JSON (offener Punkt aus Story 015) und Form der Quelle.
## Nur Werte im Speicher, keine Datei.
extends GdUnitTestSuite

const ABLAGE_MAX: int = 16


func _gut(id: int = 5) -> Dictionary:
	return {"eingriffs_id": id, "art": 3, "delta": [1, 2], "erl_basis": [10, 20], "stufe_idx": 1, "lohnt_ab_idx": 0,
			"eigener_nachweis": 1, "vollstaendig": 0, "ungueltig": 0}


func _laden(eintrag: Variant) -> int:
	var q: PrognoseAblageQuelle = PrognoseAblageQuelle.new(ABLAGE_MAX)
	q.laden({"eintraege": [eintrag]})
	return q.ablage().groesse()


func test_gueltiger_eintrag_wird_geladen() -> void:
	assert_int(_laden(_gut())).is_equal(1)


func test_ganzzahliger_fliesskommawert_wird_angenommen() -> void:
	var d: Dictionary = _gut()
	d["delta"] = [1.0, 2.0]
	assert_int(_laden(d)).is_equal(1)


func test_nicht_ganzzahliger_wert_faellt_weg() -> void:
	var d: Dictionary = _gut()
	d["delta"] = [1.5, 2.0]
	assert_int(_laden(d)).is_equal(0)


func test_falsche_typen_fallen_weg() -> void:
	var faelle: Array[Dictionary] = []
	for feld: String in ["delta", "erl_basis"]:
		var d: Dictionary = _gut()
		d[feld] = "text"
		faelle.append(d)
	for feld: String in ["eingriffs_id", "art", "stufe_idx", "lohnt_ab_idx"]:
		var d: Dictionary = _gut()
		d[feld] = "1"
		faelle.append(d)
		var b: Dictionary = _gut()
		b[feld] = true
		faelle.append(b)
	for feld: String in ["eigener_nachweis", "vollstaendig", "ungueltig"]:
		var d: Dictionary = _gut()
		d[feld] = 2
		faelle.append(d)
		var t: Dictionary = _gut()
		t[feld] = true
		faelle.append(t)
	var fehlt: Dictionary = _gut()
	fehlt.erase("art")
	faelle.append(fehlt)
	for d: Dictionary in faelle:
		assert_int(_laden(d)).is_equal(0)


func test_kein_dictionary_und_bereichsverstoss_fallen_weg() -> void:
	assert_int(_laden("x")).is_equal(0)
	assert_int(_laden(null)).is_equal(0)
	var d: Dictionary = _gut()
	d["stufe_idx"] = 9
	assert_int(_laden(d)).is_equal(0)


func test_schlechter_eintrag_laesst_die_anderen_stehen() -> void:
	var q: PrognoseAblageQuelle = PrognoseAblageQuelle.new(ABLAGE_MAX)
	var schlecht: Dictionary = _gut(6)
	schlecht["delta"] = null
	q.laden({"eintraege": [_gut(5), schlecht, _gut(7), _gut(5)]})
	assert_int(q.ablage().groesse()).is_equal(2)


func test_wert_ohne_liste_ergibt_leere_ablage() -> void:
	var q: PrognoseAblageQuelle = PrognoseAblageQuelle.new(ABLAGE_MAX)
	q.laden({"eintraege": [_gut()]})
	q.laden(null)
	assert_int(q.ablage().groesse()).is_equal(0)
	q.laden({"eintraege": [_gut()]})
	q.laden({"eintraege": "x"})
	assert_int(q.ablage().groesse()).is_equal(0)


func test_form_der_quelle() -> void:
	var q: PrognoseAblageQuelle = PrognoseAblageQuelle.new(ABLAGE_MAX)
	assert_str(String(q.schluessel())).is_equal("prognose")
	assert_int(q.version()).is_equal(1)
	assert_dict(q.leer() as Dictionary).is_equal({"eintraege": []})
	assert_dict(q.neue_welt_wert() as Dictionary).is_equal({"eintraege": []})
	assert_dict(q.migrieren(1, {"eintraege": []}) as Dictionary).is_equal({"eintraege": []})


func test_ersetzer_erhaelt_die_neue_ablage_nach_laden() -> void:
	var erhalten: Array[PrognoseAblage] = []
	var q: PrognoseAblageQuelle = PrognoseAblageQuelle.new(ABLAGE_MAX, func(neu: PrognoseAblage) -> void: erhalten.append(neu))
	q.laden({"eintraege": [_gut()]})
	assert_int(erhalten.size()).is_equal(1)
	assert_object(erhalten[0]).is_same(q.ablage())
	assert_int(erhalten[0].groesse()).is_equal(1)


func test_nan_und_inf_fallen_weg() -> void:
	for wert: float in [NAN, INF, -INF]:
		var d: Dictionary = _gut()
		d["erl_basis"] = [wert, 20.0]
		assert_int(_laden(d)).is_equal(0)


func test_ungleiche_laengen_fallen_weg() -> void:
	var d: Dictionary = _gut()
	d["erl_basis"] = [10]
	assert_int(_laden(d)).is_equal(0)


func test_lohnt_ab_ausserhalb_faellt_weg() -> void:
	for idx: int in [-2, 2, 3]:
		var d: Dictionary = _gut()
		d["lohnt_ab_idx"] = idx
		assert_int(_laden(d)).is_equal(0)


func test_grenze_2_hoch_53_wird_abgelehnt() -> void:
	var grenze: int = PrognoseAblage.JSON_GRENZE
	for wert: int in [grenze, -grenze, grenze + 5, -grenze - 5]:
		var d: Dictionary = _gut()
		d["delta"] = [wert, 2]
		assert_int(_laden(d)).is_equal(0)
	var innen: Dictionary = _gut()
	innen["delta"] = [grenze - 1, -(grenze - 1)]
	assert_int(_laden(innen)).is_equal(1)


func test_int64_min_wird_abgelehnt() -> void:
	var d: Dictionary = _gut()
	d["delta"] = [-9223372036854775808, 2]
	assert_int(_laden(d)).is_equal(0)
	var a: PrognoseAblage = PrognoseAblage.new(ABLAGE_MAX)
	a.anlegen(1, 3, false)
	assert_bool(a.messpunkt_anfuegen(1, -9223372036854775808, 0, 0, -1)).is_false()
	assert_bool(a.messpunkt_anfuegen(1, 0, -9223372036854775808, 0, -1)).is_false()
	assert_int(a.eintrag(1).erreicht).is_equal(0)
