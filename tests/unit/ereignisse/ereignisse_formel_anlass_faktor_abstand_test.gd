## Prüft die Formeln `anlass_wahl`, `faktor_dauer` und `abstand_plan` (Ereignisse Story 005; GDD AC-3 bis AC-6).
extends GdUnitTestSuite

const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const MAX_W: int = 4294967295
const ART_PLANEN: int = 7


func _regeln(gewicht_handelsabkommen: String = "") -> EreignisRegeln:
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EV_R0_PFAD)) as Dictionary
	if gewicht_handelsabkommen != "":
		for a: Variant in ev["anlaesse"] as Array:
			if (a as Dictionary)["schluessel"] == "handelsabkommen":
				(a as Dictionary)["gewicht"] = gewicht_handelsabkommen
	var welt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	welt.erase("regeldaten_version")
	var b: Dictionary = {"regeldaten_version": "1", "welt": welt, "ereignisse": AbdruckHelfer.mit_abdruck(ev)}
	var befund: LadeBefund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.ereignis_regeln


func _schluessel(r: EreignisRegeln, w_a: int, fehler: Fehlerzaehler) -> String:
	var i: int = EreignisFormeln.anlass_wahl(w_a, r, fehler)
	return str(r.anlass(i)[&"schluessel"])


func _anlass(r: EreignisRegeln, schluessel: String) -> Dictionary:
	for i: int in r.anlass_zahl():
		if str(r.anlass(i)[&"schluessel"]) == schluessel:
			return r.anlass(i)
	return {}


# AC-3: Tabelle der Anlasswahl mit G = 100.
func test_ac3_anlasswahl_tabelle() -> void:
	var r: EreignisRegeln = _regeln()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(r.gewicht_summe()).is_equal(100)
	assert_str(_schluessel(r, 2555591991, f)).is_equal("hafenstreik")
	assert_str(_schluessel(r, 0, f)).is_equal("ernte")
	assert_str(_schluessel(r, 429496729, f)).is_equal("ernte")
	assert_str(_schluessel(r, 429496730, f)).is_equal("hafenmesse")
	assert_str(_schluessel(r, 2576980377, f)).is_equal("hafenstreik")
	assert_str(_schluessel(r, 2576980378, f)).is_equal("handelsabkommen")
	assert_str(_schluessel(r, MAX_W, f)).is_equal("zollstreit")
	assert_int(Zufall.zufall_bereich(2555591991, 100, f)).is_equal(59)
	assert_int(Zufall.zufall_bereich(MAX_W, 100, f)).is_equal(99)
	assert_int(f.wert).is_equal(0)


# AC-4: Gewicht 0 wird übersprungen (G = 90).
func test_ac4_gewicht_null_wird_nie_gezogen() -> void:
	var r: EreignisRegeln = _regeln("0")
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(r.gewicht_summe()).is_equal(90)
	assert_str(_schluessel(r, 2863311531, f)).is_equal("sturmsaison")
	assert_str(_schluessel(r, 2863311530, f)).is_equal("hafenstreik")
	var stub: ZwStub = ZwStub.new()
	for i: int in 1000:
		var w: int = stub.zufall_wert(12582912, ART_PLANEN, i)
		assert_str(_schluessel(r, w, f)).is_not_equal("handelsabkommen")
	assert_int(f.wert).is_equal(0)


# AC-4: Ohne Gewicht (G = 0) ist keine Wahl möglich; Fehler gezählt.
func test_ac4_ohne_gewicht_liefert_kein_anlass() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(EreignisFormeln.anlass_wahl(5, EreignisRegeln.new(), f)).is_equal(EreignisFormeln.KEIN_ANLASS)
	assert_int(f.wert).is_equal(1)


# AC-5: Faktor und Dauer von hafenstreik.
func test_ac5_faktor_und_dauer_hafenstreik() -> void:
	var a: Dictionary = _anlass(_regeln(), "hafenstreik")
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(EreignisFormeln.faktor_pm(1234567890, a, f)).is_equal(550)
	assert_int(EreignisFormeln.faktor_pm(0, a, f)).is_equal(500)
	assert_int(EreignisFormeln.faktor_pm(MAX_W, a, f)).is_equal(700)
	assert_int(EreignisFormeln.dauer_s(3000000000, a, f)).is_equal(172800)
	assert_int(EreignisFormeln.dauer_s(0, a, f)).is_equal(86400)
	assert_int(EreignisFormeln.dauer_s(MAX_W, a, f)).is_equal(216000)
	assert_int(f.wert).is_equal(0)


# AC-5: Minimum gleich Maximum ist fest.
func test_ac5_fester_faktor_und_feste_dauer() -> void:
	var a: Dictionary = {"f_min": 600, "f_max": 600, "f_schritt": 50, "d_min": 86400, "d_max": 86400, "d_schritt": 21600}
	var f: Fehlerzaehler = Fehlerzaehler.new()
	for w: int in [0, 1234567890, 2147483648, MAX_W]:
		assert_int(EreignisFormeln.faktor_pm(w, a, f)).is_equal(600)
		assert_int(EreignisFormeln.dauer_s(w, a, f)).is_equal(86400)
	assert_int(f.wert).is_equal(0)


# AC-6: Abstand zur nächsten Planung.
func test_ac6_abstand_tabelle() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(EreignisFormeln.abstand_s(3000000000, 86400, 500, f)).is_equal(103550)
	assert_int(EreignisFormeln.abstand_s(0, 86400, 500, f)).is_equal(43200)
	assert_int(EreignisFormeln.abstand_s(MAX_W, 86400, 500, f)).is_equal(129600)
	assert_int(f.wert).is_equal(0)


# AC-6: Ohne Streuung ist der Abstand der Takt.
func test_ac6_streuung_null_ergibt_takt() -> void:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	for w: int in [0, 3000000000, MAX_W]:
		assert_int(EreignisFormeln.abstand_s(w, 86400, 0, f)).is_equal(86400)
	assert_int(f.wert).is_equal(0)
