## Prüft den Abdruck der Weltdaten (Weltdaten Story 003, ADR-0004 Abschnitt 3, Weltdaten Regel 14, AC-11, AC-21).
extends GdUnitTestSuite


func _mit_distanz(wert: Variant) -> Dictionary:
	var welt: Dictionary = WeltMini.daten()
	var zeile: Dictionary = (welt["distanzen"] as Array)[0]
	zeile["distanz"] = wert
	return welt


func _ist_hex64_klein(text: String) -> bool:
	if text.length() != 64:
		return false
	for i: int in text.length():
		var c: int = text.unicode_at(i)
		if not ((c >= 48 and c <= 57) or (c >= 97 and c <= 102)):
			return false
	return true


# AC 1
func test_abdruck_ist_64_hex_zeichen_klein() -> void:
	assert_bool(_ist_hex64_klein(Abdruck.rechnen(WeltMini.daten()))).is_true()


# AC 1: bekannter SHA-256 über die kanonische Kodierung der leeren Tabelle (Typmarke 4, Anzahl 0).
func test_abdruck_der_leeren_tabelle_ist_sha256_der_kodierung() -> void:
	var bytes: PackedByteArray = PackedByteArray([4, 0, 0, 0, 0, 0, 0, 0, 0])
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	assert_str(Abdruck.rechnen({})).is_equal(ctx.finish().hex_encode())


# AC 1
func test_65_und_65_punkt_0_haben_denselben_abdruck() -> void:
	assert_str(Abdruck.rechnen(_mit_distanz("65"))).is_equal(Abdruck.rechnen(_mit_distanz("65.0")))
	assert_str(Abdruck.rechnen(_mit_distanz("65"))).is_equal(Abdruck.rechnen(_mit_distanz("65.000")))


# AC 1
func test_65_punkt_5_bleibt_text_und_hat_anderen_abdruck() -> void:
	var a: String = Abdruck.rechnen(_mit_distanz("65"))
	var b: String = Abdruck.rechnen(_mit_distanz("65.5"))
	assert_bool(_ist_hex64_klein(b)).is_true()
	assert_str(b).is_not_equal(a)
	# Text "65.5" ist nicht der Text "65": der Abdruck unterscheidet auch Text von Zahl.
	assert_str(Abdruck.rechnen(_mit_distanz("65.5"))).is_not_equal(Abdruck.rechnen(_mit_distanz("65.6")))


# AC 1: nur Zahlen-Strings werden zu Ganzzahlen; Text wie "abc" bleibt Text und zählt.
func test_anderer_text_aendert_den_abdruck() -> void:
	assert_str(Abdruck.rechnen(_mit_distanz("abc"))).is_not_equal(Abdruck.rechnen(_mit_distanz("abd")))


# AC 2
func test_reihenfolge_der_eintraege_aendert_den_abdruck_nicht() -> void:
	assert_str(Abdruck.rechnen(WeltMini.daten())).is_equal(Abdruck.rechnen(WeltMini.daten_verwuerfelt()))


# AC 2
func test_aenderung_eines_werts_aendert_den_abdruck() -> void:
	var a: String = Abdruck.rechnen(WeltMini.daten())
	var welt: Dictionary = WeltMini.daten()
	var hafen: Dictionary = (welt["haefen"] as Array)[2]
	hafen["start_kais"] = "2"
	assert_str(Abdruck.rechnen(welt)).is_not_equal(a)


# AC 2: ein Eintrag mehr oder weniger ändert den Abdruck.
func test_fehlender_eintrag_aendert_den_abdruck() -> void:
	var welt: Dictionary = WeltMini.daten()
	(welt["distanzen"] as Array).remove_at(0)
	assert_str(Abdruck.rechnen(welt)).is_not_equal(Abdruck.rechnen(WeltMini.daten()))


# ADR-0004 Abschnitt 3: nur Listen von Einträgen werden sortiert; eine Liste aus Zahlen-Strings
# (etwa `takt_stufen_s`) behält ihre Reihenfolge und ändert den Abdruck, wenn sie sich ändert.
func test_reihenfolge_einer_liste_aus_werten_aendert_den_abdruck() -> void:
	var a: Dictionary = {"takt_stufen_s": ["86400", "43200", "28800", "21600"]}
	var b: Dictionary = {"takt_stufen_s": ["21600", "28800", "43200", "86400"]}
	assert_str(Abdruck.rechnen(a)).is_not_equal(Abdruck.rechnen(b))
	assert_str(Abdruck.rechnen(a)).is_equal(
		Abdruck.rechnen({"takt_stufen_s": ["86400", "43200.0", "28800", "21600"]}))


# AC 3
func test_version_und_abdruck_zaehlen_nicht() -> void:
	var a: String = Abdruck.rechnen(WeltMini.daten())
	var welt: Dictionary = WeltMini.daten()
	welt["regeldaten_version"] = "7"
	welt["abdruck"] = "0123abcd"
	assert_str(Abdruck.rechnen(welt)).is_equal(a)
	welt.erase("abdruck")
	welt.erase("regeldaten_version")
	assert_str(Abdruck.rechnen(welt)).is_equal(a)


# AC 3: Mantel nach ADR-0004 (Entscheidung Story 003): Version im Bündel, Abdruck im Abschnitt.
func test_abschnitt_aus_buendel_ergibt_denselben_abdruck() -> void:
	var inhalt: Dictionary = WeltMini.daten()
	inhalt.erase("regeldaten_version")
	inhalt.erase("abdruck")
	var abschnitt: Dictionary = inhalt.duplicate(true)
	abschnitt["abdruck"] = Abdruck.rechnen(inhalt)
	assert_str(Abdruck.rechnen(abschnitt)).is_equal(Abdruck.rechnen(WeltMini.daten()))


func test_abdruck_ist_deterministisch_und_veraendert_die_eingabe_nicht() -> void:
	var welt: Dictionary = WeltMini.daten_verwuerfelt()
	var kopie: Dictionary = welt.duplicate(true)
	var a: String = Abdruck.rechnen(welt)
	assert_str(Abdruck.rechnen(welt)).is_equal(a)
	assert_dict(welt).is_equal(kopie)


func test_ungueltige_arten_werfen_nicht() -> void:
	var welt: Dictionary = _mit_distanz(65.5)
	assert_bool(_ist_hex64_klein(Abdruck.rechnen(welt))).is_true()
	assert_bool(_ist_hex64_klein(Abdruck.rechnen(_mit_distanz(null)))).is_true()
	assert_bool(_ist_hex64_klein(Abdruck.rechnen(_mit_distanz(true)))).is_true()
	assert_str(Abdruck.rechnen(_mit_distanz(true))).is_not_equal(Abdruck.rechnen(_mit_distanz("true")))


func test_zu_tief_verschachtelt_werfen_nicht() -> void:
	var tief: Dictionary = {}
	var zeiger: Dictionary = tief
	for i: int in 100:
		var kind: Dictionary = {}
		zeiger["k"] = kind
		zeiger = kind
	assert_bool(_ist_hex64_klein(Abdruck.rechnen(tief))).is_true()


# AC 4
func test_mit_abdruck_versieht_ungueltigen_inhalt_mit_gueltigem_abdruck() -> void:
	var roh: Dictionary = _mit_distanz("65.5")
	var fertig: Dictionary = AbdruckHelfer.mit_abdruck(roh)
	assert_bool(_ist_hex64_klein(String(fertig["abdruck"]))).is_true()
	assert_str(String(fertig["abdruck"])).is_equal(Abdruck.rechnen(roh))
	assert_str(String(((fertig["distanzen"] as Array)[0] as Dictionary)["distanz"])).is_equal("65.5")
	# Der Abdruck passt zum Inhalt und nicht zu M.
	assert_str(String(fertig["abdruck"])).is_not_equal(Abdruck.rechnen(WeltMini.daten()))
	# Der Abdruck zählt selbst nicht: erneutes Versehen ändert ihn nicht.
	assert_str(String(AbdruckHelfer.mit_abdruck(fertig)["abdruck"])).is_equal(String(fertig["abdruck"]))


# AC 4
func test_mit_abdruck_veraendert_die_eingabe_nicht() -> void:
	var roh: Dictionary = WeltMini.daten()
	var kopie: Dictionary = roh.duplicate(true)
	AbdruckHelfer.mit_abdruck(roh)
	assert_dict(roh).is_equal(kopie)


# AC 4
func test_mit_abdruck_text_liefert_json_mit_abdruck() -> void:
	var text: String = AbdruckHelfer.mit_abdruck_text(WeltMini.roh())
	var parsed: Variant = JSON.parse_string(text)
	assert_int(typeof(parsed)).is_equal(TYPE_DICTIONARY)
	var d: Dictionary = parsed
	assert_str(String(d["abdruck"])).is_equal(Abdruck.rechnen(WeltMini.daten()))
