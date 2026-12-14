## Review Sprint 16, F7 (Story 025): [Snapshot] bauen, hat_abschnitt, schluessel und abschnitt als Einheit.
extends GdUnitTestSuite

func _schreiber(schluessel: StringName, werte: Array) -> AbschnittSchreiber:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = schluessel
	s.version = 1
	for wert: Variant in werte:
		s.ganzzahl(wert as int)
	return s


func _liste(schluessel: StringName, werte: Array) -> Array[AbschnittSchreiber]:
	return [_schreiber(schluessel, werte)] as Array[AbschnittSchreiber]


func test_bauen_haelt_id_und_zeit() -> void:
	var snapshot: Snapshot = Snapshot.bauen(7, 90, [] as Array[AbschnittSchreiber])
	assert_int(snapshot.snapshot_id).is_equal(7)
	assert_int(snapshot.spielzeit_s).is_equal(90)
	assert_array(snapshot.schluessel()).is_empty()


func test_bauen_kopiert_tief_und_spaetere_aenderung_erreicht_den_snapshot_nicht() -> void:
	var schreiber: AbschnittSchreiber = _schreiber(&"a", [1, 2])
	var snapshot: Snapshot = Snapshot.bauen(1, 0, [schreiber] as Array[AbschnittSchreiber])
	schreiber.ganzzahl(3)
	assert_array(snapshot.abschnitt(&"a")).is_equal(schreiber.werte().slice(0, 2))
	assert_int(snapshot.abschnitt(&"a").size()).is_equal(2)


func test_hat_abschnitt_kennt_nur_gebaute_schluessel() -> void:
	var snapshot: Snapshot = Snapshot.bauen(1, 0, _liste(&"a", [1]))
	assert_bool(snapshot.hat_abschnitt(&"a")).is_true()
	assert_bool(snapshot.hat_abschnitt(&"b")).is_false()


func test_schluessel_folgen_der_reihenfolge_des_bauens() -> void:
	var liste: Array[AbschnittSchreiber] = [_schreiber(&"z", [1]), _schreiber(&"a", [2]), _schreiber(&"m", [3])]
	var snapshot: Snapshot = Snapshot.bauen(1, 0, liste)
	assert_array(snapshot.schluessel()).is_equal([&"z", &"a", &"m"])


func test_abschnitt_liefert_bei_jedem_lesen_eine_neue_kopie_und_leer_ohne_schluessel() -> void:
	var snapshot: Snapshot = Snapshot.bauen(1, 0, _liste(&"a", [1, 2]))
	var erste: Array = snapshot.abschnitt(&"a")
	erste.clear()
	assert_int(snapshot.abschnitt(&"a").size()).is_equal(2)
	assert_array(snapshot.abschnitt(&"fehlt")).is_empty()
