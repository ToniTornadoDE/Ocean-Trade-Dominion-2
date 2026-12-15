## Prueft die Logik der Szene `tests/web/fracht30_szene.tscn` (Story fracht/029 AC-B1, Geraetebau):
## Aufbau mit echtem Kern und echten Systemen, Werte je Ereignisart, Urteil, Anzeige und Protokollzeile.
## Die Uhr der Sonde ist hier virtuell; die Wanduhr-Werte stehen in production/qa/evidence/.
extends GdUnitTestSuite

const SZENE_PFAD: String = "res://tests/web/fracht30_szene.tscn"
const SCHRITT_US: int = 100


func _lauf_virtuell() -> Fracht30Lauf:
	var lauf: Fracht30Lauf = Fracht30Lauf.new(FakeScheibe.new(8667, SCHRITT_US))
	assert_bool(lauf.komplett()).is_true()
	return lauf


func _art(erg: Dictionary, name: String) -> Dictionary:
	for a: Dictionary in erg["arten"]:
		if a["art"] == name:
			return a
	return {}


func test_szene_ist_ladbar() -> void:
	assert_bool(ResourceLoader.exists(SZENE_PFAD)).is_true()


func test_klasse_b_traegt_sondenwerte_aus_der_datei() -> void:
	var b: Dictionary = Fracht30Lauf.klasse_b_lesen()
	assert_str(str(b["c_max_us"])).is_equal("2000")
	assert_str(str(b["messschwelle_us"])).is_equal("10000")
	assert_bool(b.has("journal_frist_ms")).is_true()


func test_lauf_misst_fracht_entsteht_mit_echtem_kern_und_e_null() -> void:
	var lauf: Fracht30Lauf = _lauf_virtuell()
	var erg: Dictionary = lauf.ergebnis(&"headless")
	assert_array(lauf.startfehler).is_empty()
	assert_int(erg["tage"] as int).is_equal(30)
	assert_int(erg["e"] as int).is_equal(0)
	assert_bool(erg["sonde_vorhanden"] as bool).is_true()
	var entsteht: Dictionary = _art(erg, "fracht_entsteht")
	assert_bool(entsteht.is_empty()).is_false()
	assert_int(entsteht["anzahl"] as int).is_greater(1000)
	assert_int(_art(erg, "nachfrage_wandel")["anzahl"] as int).is_greater(0)


func test_summe_und_maximum_folgen_der_virtuellen_uhr() -> void:
	var erg: Dictionary = _lauf_virtuell().ergebnis(&"headless")
	for a: Dictionary in erg["arten"]:
		assert_int(a["summe_us"] as int).is_greater_equal(a["maximum_us"] as int)
		assert_int(a["maximum_us"] as int).is_greater_equal(SCHRITT_US)
		assert_int(a["summe_us"] as int).is_greater_equal(SCHRITT_US * (a["anzahl"] as int))
	assert_str(erg["urteil"] as String).is_equal(Fracht30Lauf.URTEIL_OK)


func test_einreihen_messung_laeuft_getrennt() -> void:
	var erg: Dictionary = _lauf_virtuell().ergebnis(&"headless")
	assert_int((erg["einreihen"] as Dictionary)["anzahl"] as int).is_greater(0)


func test_zu_grosse_kosten_ergeben_durchgefallen() -> void:
	var lauf: Fracht30Lauf = Fracht30Lauf.new(FakeScheibe.new(8667, 5000))
	assert_bool(lauf.komplett()).is_true()
	var erg: Dictionary = lauf.ergebnis(&"headless")
	assert_str(erg["urteil"] as String).is_equal(Fracht30Lauf.URTEIL_DURCHGEFALLEN)
	assert_array(erg["durchgefallen"] as Array).contains(["fracht_entsteht"])


func test_ohne_lauf_keine_werte_und_nie_unter_grenze() -> void:
	var lauf: Fracht30Lauf = Fracht30Lauf.new(FakeScheibe.new())
	var erg: Dictionary = lauf.ergebnis(&"headless")
	assert_str(erg["urteil"] as String).is_equal(Fracht30Lauf.URTEIL_KEINE_WERTE)
	assert_bool(lauf.tag_laufen()).is_false()
	assert_str(Fracht30Lauf.zusammenfassung(erg)).contains("KEINE WERTE")


func test_zusammenfassung_nennt_anzahl_summe_maximum_je_art() -> void:
	var erg: Dictionary = _lauf_virtuell().ergebnis(&"headless")
	var text: String = Fracht30Lauf.zusammenfassung(erg)
	for a: Dictionary in erg["arten"]:
		assert_str(text).contains(str(a["art"]))
		assert_str(text).contains("Summe %s us" % a["summe_us"])
		assert_str(text).contains("Maximum %s us" % a["maximum_us"])


func test_protokollzeile_traegt_gueltige_id_und_json_faehiges_ergebnis() -> void:
	var erg: Dictionary = _lauf_virtuell().ergebnis(&"safari")
	var zeile: Dictionary = Fracht30Lauf.protokollzeile(erg, 1765800000)
	assert_str(str(zeile["versuch"])).is_equal("fracht30-safari-1765800000")
	assert_bool(RegEx.create_from_string("^[A-Za-z0-9_-]{1,80}$").search(str(zeile["versuch"])) != null).is_true()
	assert_dict(JSON.parse_string(JSON.stringify(zeile)) as Dictionary).is_not_empty()


# Messlauf mit der Wanduhr: druckt die Referenzwerte, prueft keine Grenze (Schwankung, Debug-Bau).
func test_messlauf_wanduhr_gibt_referenzwerte_aus() -> void:
	var lauf: Fracht30Lauf = Fracht30Lauf.new()
	assert_bool(lauf.komplett()).is_true()
	var erg: Dictionary = lauf.ergebnis(&"headless")
	print("FRACHT30_REFERENZ ", JSON.stringify(erg))
	assert_int(_art(erg, "fracht_entsteht")["anzahl"] as int).is_greater(0)
	assert_int(erg["e"] as int).is_equal(0)
