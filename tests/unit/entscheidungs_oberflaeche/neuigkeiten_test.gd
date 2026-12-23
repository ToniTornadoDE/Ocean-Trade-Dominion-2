## „Was ist neu“ (einstieg/022; GDD Einstieg Regel 14, AC-26): Prüfung der Datei, Vergleich als Zahl und Auswahl.
extends GdUnitTestSuite

const DATUM: String = "2026-12-23"


static func _version(nummer: String, felder: Dictionary = {}) -> Dictionary:
	return {"version": nummer, "datum": DATUM, "neu": [{"titel": "Titel", "text": "Text."}],
			"behoben": ["Fehler."]}.merged(felder, true)


static func _n(nummern: Array) -> Neuigkeiten:
	return Neuigkeiten.aus_text(JSON.stringify({"v": 1, "versionen": nummern.map(func(v: String) -> Dictionary:
		return _version(v))}))


static func _nummern(versionen: Array[Neuigkeiten.Version]) -> Array:
	return versionen.map(func(v: Neuigkeiten.Version) -> String: return v.nummer)


func test_datei_des_spiels_ist_gueltig() -> void:
	var n: Neuigkeiten = Neuigkeiten.aus_text(FileAccess.get_file_as_string(Neuigkeiten.DATEI))
	assert_object(n).is_not_null()
	assert_array(n.versionen).is_not_empty()


func test_liest_alle_felder() -> void:
	var v: Neuigkeiten.Version = _n(["0.1.0"]).versionen[0]
	assert_str(v.nummer).is_equal("0.1.0")
	assert_array([v.jahr, v.monat, v.tag]).is_equal([2026, 12, 23])
	assert_array(v.neu).is_equal([PackedStringArray(["Titel", "Text."])])
	assert_array(Array(v.behoben)).is_equal(["Fehler."])


func test_ungueltige_dateien_ergeben_null() -> void:
	var faelle: Array = ["", "{", "[]", {"v": 2, "versionen": [_version("0.1.0")]}, {"v": 1, "versionen": []},
			{"v": 1, "versionen": [_version("0.1")]}, {"v": 1, "versionen": [_version("0.01.0")]},
			{"v": 1, "versionen": [_version("0.1.0", {"datum": "23.12.2026"})]},
			{"v": 1, "versionen": [_version("0.1.0", {"datum": "2026-13-01"})]},
			{"v": 1, "versionen": [_version("0.1.0", {"neu": [], "behoben": []})]},
			{"v": 1, "versionen": [_version("0.1.0", {"neu": [{"titel": "Titel"}]})]},
			{"v": 1, "versionen": [_version("0.1.0", {"behoben": [" "]})]},
			{"v": 1, "versionen": [_version("0.1.0"), _version("0.2.0")]},
			{"v": 1, "versionen": [_version("0.1.0"), _version("0.1.0")]}]
	for fall: Variant in faelle:
		var roh: String = fall if fall is String else JSON.stringify(fall)
		assert_object(Neuigkeiten.aus_text(roh)).override_failure_message(roh).is_null()


func test_vergleicht_als_zahl() -> void:
	assert_int(Neuigkeiten.vergleichen("0.10.0", "0.9.0")).is_equal(1)
	assert_int(Neuigkeiten.vergleichen("0.9.9", "1.0.0")).is_equal(-1)
	assert_int(Neuigkeiten.vergleichen("0.1.0", "0.1.0")).is_equal(0)
	# Nichts oder etwas Ungültiges liegt unter jeder Version.
	assert_int(Neuigkeiten.vergleichen("0.0.0", "")).is_equal(1)


func test_ac26_auswahl_nach_dem_gemerkten_wert() -> void:
	var n: Neuigkeiten = _n(["0.10.0", "0.9.0", "0.2.0"])
	assert_array(_nummern(n.seit(""))).is_equal(["0.10.0"])
	assert_array(_nummern(n.seit("kaputt"))).is_equal(["0.10.0"])
	assert_array(_nummern(n.seit("0.2.0"))).is_equal(["0.10.0", "0.9.0"])
	assert_array(_nummern(n.seit("0.1.0"))).is_equal(["0.10.0", "0.9.0", "0.2.0"])
	assert_array(n.seit("0.10.0")).is_empty()
	assert_array(n.seit("0.11.0")).is_empty()
