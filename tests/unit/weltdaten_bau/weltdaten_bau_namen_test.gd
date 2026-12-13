## Prüft die Namensschlüssel-Prüfung des Bauwerkzeugs (Weltdaten Story 020,
## TR-weltdaten-010, GDD Regel 7, AC-10).
extends GdUnitTestSuite


func _eintrag(id: String, schluessel: Variant) -> Dictionary:
	return {"id": id, "name_key": schluessel}


func _menge() -> Array[String]:
	var m: Array[String] = ["hafen.hamburg", "hafen.genua"]
	return m


# AC-1: fehlender Schlüssel
func test_schluessel_fehlt_in_menge_nennt_eintrag_und_schluessel() -> void:
	var fehler: Array[String] = NamePruefung.name_key_pruefen(
		[_eintrag("h_bremen", "hafen.bremen")], _menge())
	assert_int(fehler.size()).is_equal(1)
	assert_str(fehler[0]).contains("h_bremen")
	assert_str(fehler[0]).contains("hafen.bremen")


func test_vorhandene_schluessel_bestehen() -> void:
	var fehler: Array[String] = NamePruefung.name_key_pruefen(
		[_eintrag("h1", "hafen.hamburg"), _eintrag("h2", "hafen.genua")], _menge())
	assert_array(fehler).is_empty()


func test_leere_menge_ist_streng() -> void:
	var leer: Array[String] = []
	var fehler: Array[String] = NamePruefung.name_key_pruefen(
		[_eintrag("h1", "hafen.hamburg")], leer)
	assert_int(fehler.size()).is_equal(1)


func test_ohne_menge_nur_muster() -> void:
	var fehler: Array[String] = NamePruefung.name_key_pruefen(
		[_eintrag("h1", "hafen.hamburg")], null)
	assert_array(fehler).is_empty()


# AC-2: Muster
func test_grossbuchstabe_bricht_ab() -> void:
	var fehler: Array[String] = NamePruefung.name_key_pruefen([_eintrag("h1", "Hamburg")], null)
	assert_int(fehler.size()).is_equal(1)
	assert_str(fehler[0]).contains("h1")
	assert_str(fehler[0]).contains("Hamburg")


func test_bindestrich_bricht_ab() -> void:
	var fehler: Array[String] = NamePruefung.name_key_pruefen(
		[_eintrag("h1", "hafen-hamburg")], null)
	assert_int(fehler.size()).is_equal(1)


func test_punktschluessel_besteht() -> void:
	assert_array(NamePruefung.name_key_pruefen([_eintrag("h1", "hafen.hamburg")], null)).is_empty()


func test_muster_grenzfaelle() -> void:
	assert_bool(NamePruefung.schluessel_gueltig("a")).is_true()
	assert_bool(NamePruefung.schluessel_gueltig("a_1.b2")).is_true()
	assert_bool(NamePruefung.schluessel_gueltig("")).is_false()
	assert_bool(NamePruefung.schluessel_gueltig("1abc")).is_false()
	assert_bool(NamePruefung.schluessel_gueltig("_abc")).is_false()
	assert_bool(NamePruefung.schluessel_gueltig(".abc")).is_false()
	assert_bool(NamePruefung.schluessel_gueltig("häfen")).is_false()
	assert_bool(NamePruefung.schluessel_gueltig("ab c")).is_false()
	assert_bool(NamePruefung.schluessel_gueltig("ab\n")).is_false()


func test_kein_text_als_schluessel_bricht_ab() -> void:
	var fehler: Array[String] = NamePruefung.name_key_pruefen(
		[_eintrag("h1", 5), {"id": "h2"}], null)
	assert_int(fehler.size()).is_equal(2)
	assert_str(fehler[1]).contains("h2")


func test_alle_fehler_gesammelt() -> void:
	var fehler: Array[String] = NamePruefung.name_key_pruefen(
		[_eintrag("a", "Hamburg"), _eintrag("b", "hafen.bremen")], _menge())
	assert_int(fehler.size()).is_equal(2)


# AC-3: Texttabelle gehört nicht zu Abdruck und Version
func test_text_aenderung_laesst_abdruck_und_pruefung_gleich() -> void:
	var regeln: Dictionary = {"haefen": [_eintrag("h1", "hafen.hamburg")]}
	var tabelle_a: Dictionary = {"hafen.hamburg": "Hamburg"}
	var tabelle_b: Dictionary = {"hafen.hamburg": "Hamburgo"}
	var abdruck_vorher: String = Abdruck.rechnen(regeln)
	var fehler_a: Array[String] = NamePruefung.name_key_pruefen(
		regeln["haefen"] as Array, NamePruefung.schluessel_aus_tabelle(tabelle_a))
	var fehler_b: Array[String] = NamePruefung.name_key_pruefen(
		regeln["haefen"] as Array, NamePruefung.schluessel_aus_tabelle(tabelle_b))
	assert_array(fehler_a).is_empty()
	assert_array(fehler_b).is_empty()
	assert_str(Abdruck.rechnen(regeln)).is_equal(abdruck_vorher)
	assert_array(NamePruefung.schluessel_aus_tabelle(tabelle_a)).is_equal(
		NamePruefung.schluessel_aus_tabelle(tabelle_b))
