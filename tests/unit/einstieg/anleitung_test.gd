## Prüft die Installationsanleitung im Tab (einstieg/008; GDD Einstieg Regel 3, AC-3; UX-Spec `einstieg.md`, Wireframe 2):
## Texte aus der Texttabelle, drei Schritte, genau ein Knopf "Im Browser probieren", kein Install-Knopf.
## Ohne Dateizugriff: Texte und Werte stehen als Fixture im Test; den Vergleich mit den echten Dateien macht der Integrationstest.
## Pixelgleiche Screenshots belegt der Chromium-Lauf; hier steht der Zustand, der sie trägt.
extends GdUnitTestSuite

const ANLEITUNG_SZENE: String = "res://src/anzeige/einstieg/anleitung.tscn"
const TEXTE: String = """{
 "hinweisband_ohne_speicher": "Band",
 "anleitung_titel": "Titel",
 "anleitung_sicherheit": "Sicher.",
 "anleitung_schritte_ios": ["i1", "i2", "i3"],
 "anleitung_schritte_allgemein": ["a1", "a2", "a3"],
 "anleitung_haltbarkeit": "Haltbar.",
 "anleitung_knopf": "Probieren"
}"""
const WERTE: String = """{
 "grund": "#0C3440", "sheet_grund": "#184C58", "schrift": "#ECE4D4", "schrift_leise": "#B3AEA2",
 "rand": 16, "radius": 12, "knopf_hoehe": 48, "kreis": 24, "abstand": 12, "schritt_abstand": 8, "knopf_radius": 8,
 "groesse_titel": 17, "groesse_feld": 15, "groesse_neben": 13
}"""


func _anleitung(ios: bool) -> Anleitung:
	var a: Anleitung = load(ANLEITUNG_SZENE).instantiate()
	a.einrichten(EinstiegTexte.aus_text(TEXTE), AnleitungWerte.aus_text(WERTE), ios)
	add_child(a)
	return auto_free(a)


func _mit(roh: String, feld: String, wert: Variant) -> String:
	var d: Dictionary = JSON.parse_string(roh)
	if wert == null:
		d.erase(feld)
	else:
		d[feld] = wert
	return JSON.stringify(d)


func test_texte_pruefen_anleitungsfelder() -> void:
	var t: EinstiegTexte = EinstiegTexte.aus_text(TEXTE)
	assert_object(t).is_not_null()
	assert_str(t.anleitung_titel).is_equal("Titel")
	assert_array(t.anleitung_schritte_ios).is_equal(["i1", "i2", "i3"])
	assert_array(t.anleitung_schritte_allgemein).is_equal(["a1", "a2", "a3"])
	assert_object(EinstiegTexte.aus_text(_mit(TEXTE, "anleitung_titel", null))).is_null()
	assert_object(EinstiegTexte.aus_text(_mit(TEXTE, "anleitung_schritte_ios", ["a", "b"]))).is_null()
	assert_object(EinstiegTexte.aus_text(_mit(TEXTE, "anleitung_schritte_allgemein", ["a", "", "c"]))).is_null()
	assert_object(EinstiegTexte.aus_text(_mit(TEXTE, "anleitung_schritte_allgemein", ["a", "  ", "c"]))).is_null()
	assert_object(EinstiegTexte.aus_text(_mit(TEXTE, "anleitung_knopf", " \t"))).is_null()


func test_werte_pruefen_farben_und_ganze_groessen() -> void:
	var w: AnleitungWerte = AnleitungWerte.aus_text(WERTE)
	assert_object(w).is_not_null()
	assert_int(w.knopf_hoehe).is_equal(48)
	assert_bool(w.sheet_grund.is_equal_approx(Color("#184C58"))).is_true()
	assert_object(AnleitungWerte.aus_text(_mit(WERTE, "rand", null))).is_null()
	assert_object(AnleitungWerte.aus_text(_mit(WERTE, "kreis", 24.5))).is_null()
	assert_object(AnleitungWerte.aus_text(_mit(WERTE, "knopf_hoehe", 0))).is_null()
	assert_object(AnleitungWerte.aus_text(_mit(WERTE, "grund", "kein"))).is_null()
	assert_object(AnleitungWerte.aus_text("")).is_null()


func test_ios_zeigt_titel_satz_drei_ios_schritte_haltbarkeit_und_einen_knopf() -> void:
	var a: Anleitung = _anleitung(true)
	assert_str(a.titel()).is_equal("Titel")
	assert_str(a.sicherheit()).is_equal("Sicher.")
	assert_array(a.schritte()).is_equal(["i1", "i2", "i3"])
	assert_str(a.haltbarkeit()).is_equal("Haltbar.")
	assert_int(a.knoepfe().size()).is_equal(1)
	assert_str(a.knoepfe()[0].text).is_equal("Probieren")
	assert_str(a.variante()).is_equal("ios")


func test_ohne_ios_steht_der_allgemeine_text() -> void:
	var a: Anleitung = _anleitung(false)
	assert_array(a.schritte()).is_equal(["a1", "a2", "a3"])
	assert_int(a.knoepfe().size()).is_equal(1)
	assert_str(a.variante()).is_equal("allgemein")


func test_sheet_und_knopf_tragen_zugaenglichkeitsnamen() -> void:
	var a: Anleitung = _anleitung(true)
	assert_str((a.find_child("Sheet", true, false) as Control).accessibility_name).is_equal("Titel")
	assert_str(a.knoepfe()[0].accessibility_name).is_equal("Probieren")


func test_es_gibt_keinen_install_knopf_und_nur_den_einen_bedienknopf() -> void:
	for ios: bool in [true, false]:
		var a: Anleitung = _anleitung(ios)
		var knoepfe: Array[Button] = a.knoepfe()
		assert_int(knoepfe.size()).is_equal(1)
		assert_bool(knoepfe[0].text.to_lower().contains("install")).is_false()


func test_tipp_auf_den_knopf_meldet_probieren_einmal() -> void:
	var a: Anleitung = _anleitung(true)
	var n: Array[int] = [0]
	a.probieren_getippt.connect(func() -> void: n[0] += 1)
	a.knoepfe()[0].pressed.emit()
	assert_int(n[0]).is_equal(1)
