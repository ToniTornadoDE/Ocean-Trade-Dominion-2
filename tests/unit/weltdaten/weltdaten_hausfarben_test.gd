## Prüft den `HausfarbenLeser` und `Darstellung.hausfarben()` (Weltdaten Story 013,
## ADR-0004 Abschnitt 4 Ausnahme Hausfarben und Abschnitt 5 Stufe 6).
extends GdUnitTestSuite


func _welt() -> WeltLeser:
	return WeltLeser.aus_abschnitt(WeltMini.daten())


func _darstellung(hausfarben: Variant) -> Darstellung:
	var text: String = "" if hausfarben == null else JSON.stringify({"hausfarben": hausfarben})
	return Darstellung.aus_text("{}", _welt(), text)


func _hat_eintrag(d: Darstellung, art: StringName, kennung: String) -> bool:
	for v: Verstoss in d.hausfarben_protokoll():
		if v.art == art and v.kennung == kennung and v.stufe == 6:
			return true
	return false


# AC-1: gültiger Schlüssel liefert den Eintrag, unbekannter den leeren String.
func test_hex_gueltiger_und_unbekannter_schluessel() -> void:
	var d: Darstellung = _darstellung({"minze": "#B884F0", "koralle": "#ff8040"})
	var leser: HausfarbenLeser = d.hausfarben()
	assert_str(leser.hex(&"minze")).is_equal("#B884F0")
	assert_str(leser.hex(&"koralle")).is_equal("#ff8040")
	assert_str(leser.hex(&"gibt_es_nicht")).is_equal("")
	assert_int(d.hausfarben_protokoll().size()).is_equal(0)


# AC-2: ungültige Einträge liefern "" und protokollieren; die übrigen bleiben lesbar.
func test_ungueltige_eintraege_werden_verworfen_und_protokolliert() -> void:
	var d: Darstellung = _darstellung({
		"gut": "#123ABC", "ohne_raute": "B884F0", "zu_kurz": "#B884F", "zu_lang": "#B884F00",
		"kein_hex": "#GGGGGG", "zahl": 123, "leer": "",
	})
	var leser: HausfarbenLeser = d.hausfarben()
	assert_str(leser.hex(&"gut")).is_equal("#123ABC")
	for k: StringName in [&"ohne_raute", &"zu_kurz", &"zu_lang", &"kein_hex", &"zahl", &"leer"]:
		assert_str(leser.hex(k)).is_equal("")
		assert_bool(_hat_eintrag(d, Darstellung.ART_FEHLERHAFT, str(k))).is_true()
	assert_int(d.hausfarben_protokoll().size()).is_equal(6)


# AC-3: fehlende Datei, Nicht-Objekt oder Müll: jeder Schlüssel "", ein Protokolleintrag, kein Absturz.
func test_fehlende_datei_liefert_leere_strings() -> void:
	var d: Darstellung = _darstellung(null)
	assert_str(d.hausfarben().hex(&"minze")).is_equal("")
	assert_bool(_hat_eintrag(d, Darstellung.ART_FEHLT, "hausfarben")).is_true()
	# Die Darstellungsdaten der Karte bleiben unberührt (Regeldaten laden weiter).
	assert_int(d.darstellungsfehler().size()).is_equal(_welt().distanz_paare().size())


func test_kaputter_text_und_falsche_form() -> void:
	for roh: String in ["{nicht json", "[]", "{\"hausfarben\": []}", "{}"]:
		var d: Darstellung = Darstellung.aus_text("{}", _welt(), roh)
		assert_str(d.hausfarben().hex(&"minze")).is_equal("")
		assert_int(d.hausfarben_protokoll().size()).is_equal(1)


# Ohne dritten Parameter bleibt das Protokoll der Karte wie in Story 012.
func test_darstellungsprotokoll_unberuehrt() -> void:
	var d: Darstellung = Darstellung.aus_text("{}", _welt())
	for v: Verstoss in d.protokoll():
		assert_str(str(v.feld)).is_not_equal("hausfarben")
