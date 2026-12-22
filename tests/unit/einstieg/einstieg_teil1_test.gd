## Ablauf von Teil 1 (einstieg/012; GDD Einstieg Regeln 5 bis 8, AC-5, AC-7, AC-8, AC-17; EI-UX-AC-6 bis -8).
extends GdUnitTestSuite

const APP: Array[StringName] = [&"heimathafen", &"startlinie", &"startschiff", &"frachtpunkte", &"leiste"]
const TAB: Array[StringName] = [&"heimathafen", &"startlinie", &"startschiff", &"frachtpunkte", &"leiste", &"hinweisband"]

var _einstieg: Einstieg
var _anschluss: FakeAnschluss
var _teil: EinstiegTeil1
var _gezeigt: Array[EinstiegTeil1.Schritt]
var _enden: int


func _roh() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(TextkarteWerte.DATEI))


# Einstieg nach der Gründung: Zustand Teil 1, `teil1_fertig` false.
func _aufbauen(elemente: Array[StringName], wartend: int = 120) -> void:
	_einstieg = Einstieg.new(null)
	_einstieg.ist_app = true
	_einstieg.fortschritt = EinstiegFortschritt.new()
	_einstieg.auf_ladeergebnis(&"L2")
	_einstieg.welt_angelegt(&"ok")
	_einstieg.kern_ist_live()
	_einstieg.gruendung_blatt_abgeglitten()
	_anschluss = FakeAnschluss.new()
	_anschluss.elemente = elemente.duplicate()
	_anschluss.inhalt.wartend = wartend
	_teil = EinstiegTeil1.new(_einstieg, _anschluss, TextkarteWerte.aus_text(JSON.stringify(_roh())))
	_gezeigt = []
	_enden = 0
	_teil.schritt_gezeigt.connect(func(s: EinstiegTeil1.Schritt) -> void: _gezeigt.append(s))
	_teil.beendet.connect(func() -> void: _enden += 1)


func _durchlaufen() -> void:
	_teil.beginnen()
	for _i: int in 10:
		if not _teil.laeuft():
			return
		_teil.weiter()


func _spalte(feld: String) -> Array:
	return _gezeigt.map(func(s: EinstiegTeil1.Schritt) -> String: return s.get(feld))


func test_datei_ist_gueltig_und_fehlende_felder_ergeben_null() -> void:
	assert_object(TextkarteWerte.aus_text(JSON.stringify(_roh()))).is_not_null()
	for feld: String in _roh():
		var d: Dictionary = _roh()
		d.erase(feld)
		assert_object(TextkarteWerte.aus_text(JSON.stringify(d))).override_failure_message(feld).is_null()
	for art: StringName in TextkarteWerte.SCHRITTE:
		for platz: String in TextkarteWerte.SCHRITTE[art]:
			var d: Dictionary = _roh()
			d["schritte"][String(art)]["text"] = String(d["schritte"][String(art)]["text"]).replace(platz, "x")
			assert_object(TextkarteWerte.aus_text(JSON.stringify(d))).override_failure_message(platz).is_null()


func test_ac1_app_zeigt_fuenf_elemente_und_erst_das_letzte_traegt_das_schlusswort() -> void:
	_aufbauen(APP)
	_durchlaufen()

	assert_array(_spalte("art")).is_equal(APP)
	assert_array(_anschluss.rufe).is_equal(["welt", "heimathafen", "startlinie", "startschiff", "frachtpunkte", "leiste", "ende"])
	assert_array(_spalte("zaehler")).is_equal(["1 / 5", "2 / 5", "3 / 5", "4 / 5", "5 / 5"])
	assert_array(_spalte("rechts")).is_equal(["Weiter ›", "Weiter ›", "Weiter ›", "Weiter ›", "Los geht’s"])


func test_ac1_tab_zeigt_als_sechstes_das_band() -> void:
	_aufbauen(TAB)
	_durchlaufen()

	assert_array(_spalte("art")).is_equal(TAB)
	assert_str(_gezeigt[4].rechts).is_equal("Weiter ›")
	assert_str(_gezeigt[5].rechts).is_equal("Los geht’s")
	assert_str(_gezeigt[5].zaehler).is_equal("6 / 6")


func test_ac2_titel_und_texte_stehen_woertlich_nach_der_ux_spec() -> void:
	_aufbauen(TAB)
	_durchlaufen()

	assert_array(_spalte("titel")).is_equal(["Heimathafen", "Startlinie", "Küstenfrachter", "Wartende Fracht", "Leiste",
			"Probe im Browser"])
	assert_array(_spalte("text")).is_equal([
		"Hamburg, dein Heimathafen. Hier beginnt die Reederei Nordlicht.",
		"Deine erste Linie: Hamburg–Rotterdam. Die Ringe am Hafen zeigen den Takt.",
		"Dein Küstenfrachter. Er fährt die Linie hin und zurück, im Takt.",
		"Hier wartet Fracht. Jeder Punkt steht für 120 TEU.",
		"Braucht dich das Netz, zeigt es hier Brennpunkte. Im Kontor: Kasse 100 000 und Spielstand.",
		"Im Browser bleibt dein Stand womöglich nur einige Tage. Über dieses Band ziehst du in die App um.",
	])


func test_ac3_ohne_frachtpunkt_zeigt_schritt_4_den_heimathafen_mit_ersatztext() -> void:
	for wartend: int in [0, 100, 119]:
		_aufbauen(APP, wartend)
		_durchlaufen()
		assert_str(_gezeigt[3].text).is_equal("Wartet hier Fracht, stehen Punkte am Hafen. Jeder Punkt steht für 120 TEU.")
		assert_str(_gezeigt[3].titel).is_equal("Wartende Fracht")
		assert_array(_anschluss.rufe).is_equal(
				["welt", "heimathafen", "startlinie", "startschiff", "heimathafen", "leiste", "ende"])


func test_ac3_ab_120_teu_zeigt_schritt_4_die_frachtpunkte() -> void:
	_aufbauen(APP, 120)
	_durchlaufen()

	assert_str(_gezeigt[3].text).is_equal("Hier wartet Fracht. Jeder Punkt steht für 120 TEU.")
	assert_str(_anschluss.rufe[4]).is_equal("frachtpunkte")


func test_ac3_ohne_frachtpunkt_braucht_schritt_4_kein_rechteck_der_punkte() -> void:
	_aufbauen(APP, 0)
	_anschluss.elemente.erase(&"frachtpunkte")
	_durchlaufen()

	assert_array(_spalte("zaehler")).is_equal(["1 / 5", "2 / 5", "3 / 5", "4 / 5", "5 / 5"])


func test_ac2_ein_name_mit_klammern_bleibt_unveraendert() -> void:
	_aufbauen(APP)
	_anschluss.inhalt.reederei = "A {hafen} B"
	_teil.beginnen()

	assert_str(_teil.schritt().text).is_equal("Hamburg, dein Heimathafen. Hier beginnt die Reederei A {hafen} B.")


func test_ac3_fehlt_die_linie_beim_beginn_zaehlt_sie_nicht_mit() -> void:
	_aufbauen(APP)
	_anschluss.elemente.erase(&"startlinie")
	_durchlaufen()

	assert_array(_spalte("art")).is_equal([&"heimathafen", &"startschiff", &"frachtpunkte", &"leiste"])
	assert_array(_spalte("zaehler")).is_equal(["1 / 4", "2 / 4", "3 / 4", "4 / 4"])


func test_ac3_verschwindet_ein_element_im_teil_wird_es_uebersprungen() -> void:
	_aufbauen(APP)
	_teil.beginnen()
	_anschluss.elemente.erase(&"startlinie")
	_teil.weiter()
	assert_str(String(_teil.schritt().art)).is_equal("startschiff")

	_teil.weiter()
	_anschluss.elemente.erase(&"leiste")
	assert_bool(_teil.laeuft()).is_true()
	_teil.weiter()
	assert_bool(_teil.laeuft()).is_false()
	assert_bool(_einstieg.fortschritt.teil1_fertig()).is_true()


func test_ac4_ueberspringen_beendet_den_teil_in_jedem_schritt() -> void:
	for stelle: int in APP.size():
		_aufbauen(APP)
		_teil.beginnen()
		for _i: int in stelle:
			_teil.weiter()
		_teil.ueberspringen()
		_pruefe_ende(stelle + 1)


func test_ac4_das_schlusswort_beendet_den_teil() -> void:
	_aufbauen(APP)
	_durchlaufen()
	_pruefe_ende(APP.size())


func test_ohne_ende_bleibt_teil1_fertig_false_und_ein_zweiter_beginn_wirkt_nicht() -> void:
	_aufbauen(APP)
	_teil.beginnen()
	_teil.weiter()
	_teil.beginnen()

	assert_str(_teil.schritt().zaehler).is_equal("2 / 5")
	assert_bool(_einstieg.fortschritt.teil1_fertig()).is_false()
	assert_str(String(_einstieg.zustand())).is_equal("teil1")


# Nach dem Ende wirkt kein Knopf mehr.
func _pruefe_ende(schritte: int) -> void:
	_teil.weiter()
	_teil.ueberspringen()
	assert_int(_gezeigt.size()).is_equal(schritte)
	assert_int(_enden).is_equal(1)
	assert_int(_anschluss.rufe.count("ende")).is_equal(1)
	assert_str(_anschluss.rufe.back()).is_equal("ende")
	assert_bool(_teil.laeuft()).is_false()
	assert_bool(_einstieg.fortschritt.teil1_fertig()).is_true()
	assert_str(String(_einstieg.zustand())).is_equal("bereit")


class FakeAnschluss extends Teil1Anschluss:
	var elemente: Array[StringName] = []
	var rufe: Array[String] = []
	var inhalt: Teil1Anschluss.Werte = Teil1Anschluss.Werte.new()

	func _init() -> void:
		inhalt.hafen = "Hamburg"
		inhalt.reederei = "Nordlicht"
		inhalt.hafen_a = "Hamburg"
		inhalt.hafen_b = "Rotterdam"
		inhalt.teu_je_punkt = 120
		inhalt.kasse_roh = 10_000_000

	func welt_zeigen() -> void:
		rufe.append("welt")

	func vorhanden(art: StringName) -> bool:
		return elemente.has(art)

	func zeigen(art: StringName) -> void:
		rufe.append(String(art))

	func beenden() -> void:
		rufe.append("ende")

	func werte() -> Teil1Anschluss.Werte:
		return inhalt


func test_abbruch_beendet_den_schritt_ohne_wert_und_beginnt_wieder_bei_eins() -> void:
	_teil.beginnen()
	_teil.weiter()
	_teil.weiter()

	_teil.abbrechen()

	assert_bool(_teil.laeuft()).is_false()
	assert_bool(_einstieg.fortschritt.teil1_fertig()).is_false()
	_teil.beginnen()
	assert_str(_teil.schritt().zaehler).starts_with("1 / ")
