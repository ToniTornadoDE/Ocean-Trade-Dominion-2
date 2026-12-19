## Prüft den Abschnitt `identitaet` der Regeldaten (Reederei-Identität Story 001, AC-5; ADR-0004 Abschnitt 1, 2
## und 5): echte Daten, Prüfung gegen die Hafenkennungen und der Ladepfad im Lader.
extends GdUnitTestSuite

const PFAD: String = "res://assets/data/regeldaten/regeldaten.json"


func _buendel() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PFAD)) as Dictionary


# Lädt das Bündel; der Abdruck des geänderten Abschnitts wird neu gerechnet, damit Stufe 1 besteht.
func _laden(b: Dictionary) -> LadeBefund:
	var a: Dictionary = b["identitaet"] as Dictionary
	a.erase("abdruck")
	a["abdruck"] = Abdruck.rechnen(a)
	return RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")


func _verstoss(wert: Variant, art: StringName) -> void:
	var b: Dictionary = _buendel()
	var a: Dictionary = b["identitaet"] as Dictionary
	if wert == null:
		a.erase("spieler_heimathafen")
	else:
		a["spieler_heimathafen"] = wert
	var befund: LadeBefund = _laden(b)
	assert_object(befund.verstoss_a).is_not_null()
	assert_int(befund.verstoss_a.stufe).is_equal(2)
	assert_str(String(befund.verstoss_a.abschnitt)).is_equal("identitaet")
	assert_str(String(befund.verstoss_a.feld)).is_equal("spieler_heimathafen")
	assert_str(String(befund.verstoss_a.art)).is_equal(String(art))
	assert_object(befund.regeln).is_null()
	assert_object(befund.identitaet_regeldaten).is_null()


func test_echte_daten_tragen_spieler_heimathafen_1() -> void:
	var b: Dictionary = _buendel()
	assert_bool(b.get("identitaet") is Dictionary).is_true()
	assert_str(str((b["identitaet"] as Dictionary).get("abdruck", ""))).has_length(64)
	assert_str(str((b["identitaet"] as Dictionary)["spieler_heimathafen"])).is_equal("1")
	var befund: LadeBefund = _laden(b)
	assert_object(befund.verstoss_a).is_null()
	assert_bool(befund.ist_gueltig()).is_true()
	assert_int(befund.identitaet_regeldaten.spieler_heimathafen).is_equal(1)


func test_unbekannte_hafenkennung_ist_ein_verstoss() -> void:
	_verstoss("13", &"verweis")
	_verstoss("0", &"verweis")


func test_fehlender_oder_unlesbarer_wert_ist_ein_verstoss() -> void:
	_verstoss(null, &"feld_fehlt")
	_verstoss("eins", &"nicht_ganzzahlig")


func test_pruefen_gegen_hafenliste() -> void:
	var haefen: Array[int] = [1, 5]
	assert_bool(IdentitaetRegeldaten.pruefen(5, haefen, [&"minze"] as Array[StringName]).ok()).is_true()
	var p: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.pruefen(2, haefen, [&"minze"] as Array[StringName])
	assert_bool(p.ok()).is_false()
	assert_array(p.fehler).is_equal([&"spieler_heimathafen"])
	assert_object(p.regeldaten).is_null()
