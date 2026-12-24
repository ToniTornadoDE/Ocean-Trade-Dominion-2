## Prüft [Zielkarte], [Zielzeile] und [ZielkarteWerte] (einstieg/026, AC-1 bis AC-4; GDD Einstieg Regel 16, AC-36; UX-Spec
## `einstieg.md`, EI-UX-AC-36, -37, -38, -40) mit festen Werten statt Lesesichten.
extends GdUnitTestSuite

const Z: GDScript = preload("res://src/anzeige/einstieg/ziele.gd")
const TITEL_FERN: String = "Dein Ziel: die erste Fernlinie"
const REF: Vector2 = Vector2(390, 844)
const KLEIN: Vector2 = Vector2(320, 568)
## Bildgröße und Unterkante von Karte und Zeile (UX-Spec, Layout Zones).
const BILDER: Dictionary = {REF: 730.0, Vector2(375, 667): 587.0, KLEIN: 488.0}
## Textschlüssel, Titel, Text, links, rechts, Zielzeile, Stand, Balken: Wortlaut der Tabelle „Texte der Ziele“ mit den
## Beispielwerten der Startwelt; „Investieren“ gilt mit Deckung.
const TABELLE: Array[Array] = [
	[Z.TEXT_TAKT_WARTET, "Fahr doppelt so oft", "Dein Schiff wartet in Hamburg noch über 17 Stunden auf die nächste Abfahrt. Alle 12 statt 24 Stunden kostet nichts.", "Später", "Takt ändern", "Ziel: Dichterer Takt", "kostenlos", false],
	[Z.TEXT_TAKT_ABFAHRT, "Fahr doppelt so oft", "Die nächste Abfahrt ab Hamburg ist frühestens Do 22:37. Alle 12 statt 24 Stunden kostet nichts.", "Später", "Takt ändern", "Ziel: Dichterer Takt", "kostenlos", false],
	[Z.TEXT_TAKT_OHNE_ZEIT, "Fahr doppelt so oft", "Deine Linie fährt alle 24 Stunden. Alle 12 Stunden kostet nichts.", "Später", "Takt ändern", "Ziel: Dichterer Takt", "kostenlos", false],
	[Z.TEXT_TAKT_KEINE_LINIE, "Bring dein Netz in Fahrt", "Du hast gerade keine eigene Linie. Eine neue kostet 20 000.", "Zur Karte", "Investieren", "Ziel: Dichterer Takt", "Linie fehlt", false],
	[Z.TEXT_TAKT_OHNE_SCHIFF, "Bring dein Netz in Fahrt", "Deine Linie hat kein Schiff, deshalb fährt nichts. Teile ihr eines zu.", "Zur Karte", "Schiff zuteilen", "Ziel: Dichterer Takt", "Schiff zuteilen", false],
	[Z.TEXT_TAKT_ERFUELLT_DOPPELT, "Alle 12 Stunden eine Abfahrt", "Die Ringe am Hafen zeigen den dichteren Takt. Dein Schiff fährt jetzt doppelt so oft.", "", "Weiter ›", "", "", false],
	[Z.TEXT_TAKT_ERFUELLT, "Alle 12 Stunden eine Abfahrt", "Die Ringe am Hafen zeigen den Takt. So wartet deine Fracht kürzer auf die nächste Abfahrt.", "", "Weiter ›", "", "", false],
	[Z.TEXT_TAKT_ERFUELLT_BEDARF, "Dein Takt: alle 12 Stunden", "Dafür braucht die Linie 2 Schiffe, zugeteilt: 1. Bis dahin fährt sie seltener.", "", "Weiter ›", "", "", false],
	[Z.TEXT_BRENNPUNKT_RUHIG, "Dein erster Brennpunkt", "Gerade hakt es nirgends. Stockt etwas, steht es unten unter Brennpunkte. Wartende Fracht siehst du am Hafen: Jeder Punkt steht für 120 TEU.", "", "Zur Karte", "Ziel: Erster Brennpunkt", "gerade ruhig", false],
	[Z.TEXT_BRENNPUNKT_ANSEHEN, "Dein erster Brennpunkt", "In der Liste steht ein Brennpunkt. Sieh nach, was dort stockt.", "Später", "Ansehen", "Ziel: Erster Brennpunkt", "Ansehen", false],
	[Z.TEXT_FERN_SPAREN, TITEL_FERN, "Hamburg – New York mit eigenem Schiff kostet 152 000. Dein Netz verdient auch, während du weg bist.", "Zur Karte", "", "Ziel: Erste Fernlinie", "69 %", true],
	[Z.TEXT_FERN_REGION, TITEL_FERN, "Hamburg – New York mit eigenem Schiff kostet 152 000. Den Anfang macht die Region für 60 000.", "Zur Karte", "Investieren", "Ziel: Erste Fernlinie", "69 %", true],
	[Z.TEXT_FERN_LINIE_UND_SCHIFF, TITEL_FERN, "Nordamerika steht dir offen. Es fehlen noch die Linie für 20 000 und das Schiff für 72 000.", "Zur Karte", "Investieren", "Ziel: Erste Fernlinie", "69 %", true],
	[Z.TEXT_FERN_LINIE, TITEL_FERN, "Nordamerika steht dir offen. Es fehlt noch die Linie für 20 000.", "Zur Karte", "Investieren", "Ziel: Erste Fernlinie", "69 %", true],
	[Z.TEXT_FERN_SCHIFF, TITEL_FERN, "Deine Fernlinie steht. Ihr fehlt noch ein Schiff, ein Küstenfrachter kostet 72 000.", "Zur Karte", "Investieren", "Ziel: Erste Fernlinie", "69 %", true],
	[Z.TEXT_FERN_ZUTEILEN, TITEL_FERN, "Deine Fernlinie steht, und ein Schiff ist frei. Teile es ihr zu, dann fährt es los.", "Später", "Schiff zuteilen", "Ziel: Erste Fernlinie", "Schiff zuteilen", true],
	[Z.TEXT_ALLE_ERFUELLT, "Deine erste Fernlinie fährt", "Ab hier führst du dein Netz selbst. Unter Brennpunkte steht, wo es hakt.", "", "Weiter ›", "", "", false],
	[Z.TEXT_OHNE_SPEICHER, "Hier nur zum Zuschauen", "In diesem Fenster wird nichts gesichert. Kaufen und Ändern geht deshalb hier nicht. Öffne das Spiel als App oder in einem normalen Fenster.", "", "Zur Karte", "Nur zum Zuschauen", "", false],
]

var _karte: Zielkarte
var _tippziel: Button
var _tipps: Array[String]


func _roh() -> String:
	return FileAccess.get_file_as_string(EinstiegTexte.DATEI)


func _werte() -> ZielkarteWerte:
	return ZielkarteWerte.aus_text(_roh())


func _namen(hafen: String = "Hamburg", fernhafen: String = "New York") -> ZielkarteWerte.Namen:
	var n: ZielkarteWerte.Namen = ZielkarteWerte.Namen.new()
	n.hafen = func(h: int) -> String: return hafen if h == 1 else fernhafen
	n.region = func(_r: int) -> String: return "Nordamerika"
	n.zeit = func(_t: int) -> String: return "Do 22:37"
	n.betrag = func(roh: int) -> String: return StufenChips.betrag_text(roh, 100, " ")
	return n


## Eine Wahl mit allen Beispielwerten der Startwelt; den Fortschritt trägt nur Z3.
func _wahl(text: StringName, balken: bool = false) -> EinstiegZiele.Wahl:
	var w: EinstiegZiele.Wahl = EinstiegZiele.Wahl.new()
	w.text = text
	w.kauf_gedeckt = true
	if text != Z.TEXT_OHNE_SPEICHER:
		w.segmente = [true, true, false, false]
	w.hafen = 1
	w.fernhafen = 3
	w.region = 2
	w.stunden = 17
	w.abfahrt_s = 1000
	w.takt_alt_h = 24
	w.takt_neu_h = 12
	w.bedarf = 2
	w.schiffe = 1
	w.teu_je_punkt = 120
	w.preis_region = 6_000_000
	w.preis_linie = 2_000_000
	w.preis_schiff = 7_200_000
	w.summe = 15_200_000
	if balken:
		w.gespart = 10_630_000
		w.offen = 630_000
		w.fortschritt_pm = 699
	return w


func _aufbauen(bild: Vector2 = REF) -> void:
	_tipps = []
	var rahmen: SubViewport = auto_free(SubViewport.new())
	rahmen.size = Vector2i(bild)
	add_child(rahmen)
	# Steht für Karte, Leiste und Band unter der Anzeige.
	_tippziel = Button.new()
	_tippziel.size = bild
	_tippziel.pressed.connect(func() -> void: _tipps.append("darunter"))
	rahmen.add_child(_tippziel)
	_karte = Zielkarte.new()
	_karte.ziel_einrichten(TextkarteWerte.aus_text(FileAccess.get_file_as_string(TextkarteWerte.DATEI)), _werte())
	_karte.aktion_getippt.connect(func(a: StringName) -> void: _tipps.append(String(a)))
	rahmen.add_child(_karte)
	_karte.size = bild
	_karte.unterkante_setzen(BILDER[bild])


func _zeigen(text: StringName, balken: bool = false, eingeklappt: bool = false) -> void:
	_karte.ziel_zeigen(_werte().inhalt(_wahl(text, balken), _namen()), eingeklappt)
	_karte.fortschreiben(1000.0)
	await get_tree().process_frame


func _tippen(ort: Vector2) -> void:
	for gedrueckt: bool in [true, false]:
		var e: InputEventMouseButton = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = ort
		e.global_position = ort
		e.pressed = gedrueckt
		_karte.get_viewport().push_input(e, true)
	await get_tree().process_frame


func _teil(name: String) -> Node:
	return _karte.find_child(name, true, false)


# AC-1: Texte
func test_ac1_jede_zeile_der_tabelle_erscheint_woertlich() -> void:
	assert_int(TABELLE.size()).is_equal(ZielkarteWerte.TEXTE.size())
	_aufbauen()
	for z: Array in TABELLE:
		await _zeigen(z[0], z[7])

		assert_str((_teil("Titel") as Label).text).is_equal(z[1])
		assert_str((_teil("Text") as Label).text).is_equal(z[2])
		assert_str(_karte.knopf_links().text).is_equal(z[3])
		assert_bool(_karte.knopf_links().visible).is_equal(z[3] != "")
		assert_str(_karte.knopf_rechts().text).is_equal(z[4])
		assert_bool(_karte.knopf_rechts().visible).is_equal(z[4] != "")
		var i: ZielkarteWerte.Inhalt = _werte().inhalt(_wahl(z[0], z[7]), _namen())
		assert_str(i.zeile).is_equal(z[5])
		assert_str(i.stand).is_equal(z[6])
		assert_bool((_teil("Balken") as Control).visible).is_equal(z[7])
		assert_bool((_teil("Lesezeile") as Control).visible).is_equal(z[7])
		assert_bool((_teil("Segmente") as Control).visible).is_equal(z[0] != Z.TEXT_OHNE_SPEICHER)


func test_ac1_investieren_fehlt_solange_die_kasse_den_kauf_nicht_deckt() -> void:
	for z: Array in TABELLE:
		var w: EinstiegZiele.Wahl = _wahl(z[0], z[7])
		w.kauf_gedeckt = false
		var i: ZielkarteWerte.Inhalt = _werte().inhalt(w, _namen())
		assert_str(i.rechts_text).is_equal("" if z[4] == "Investieren" else z[4])


func test_ac1_lesezeile_nennt_offene_erloese_getrennt() -> void:
	var w: EinstiegZiele.Wahl = _wahl(Z.TEXT_FERN_REGION, true)
	assert_str(_werte().inhalt(w, _namen()).lesezeile).is_equal("106 300 von 152 000 · offen 6 300")
	for offen: int in [0, Z.KEIN_WERT]:
		w.offen = offen
		assert_str(_werte().inhalt(w, _namen()).lesezeile).is_equal("106 300 von 152 000")


func test_ac1_hoechstens_drei_saetze_und_auf_dem_kleinsten_bild_fuenf_zeilen() -> void:
	_aufbauen(KLEIN)
	for hafen: String in ["Hamburg", "Buenos Aires"]:
		for z: Array in TABELLE:
			_karte.ziel_zeigen(_werte().inhalt(_wahl(z[0], z[7]), _namen(hafen, "Buenos Aires")))
			_karte.fortschreiben(1000.0)
			await get_tree().process_frame
			var text: Label = _teil("Text")
			assert_int(text.text.trim_suffix(".").split(". ").size()).is_less_equal(3)
			assert_int(text.get_line_count()).override_failure_message(text.text).is_less_equal(5)
			assert_int((_teil("Titel") as Label).get_line_count()).is_equal(1)
			assert_int((_teil("Lesezeile") as Label).get_line_count()).is_less_equal(1)
			assert_int((_teil("Rolle") as ScrollContainer).vertical_scroll_mode) \
					.is_equal(ScrollContainer.SCROLL_MODE_SHOW_NEVER)


# Muster L8: Liefert keine Lesesicht den Wert, entfällt der Satz.
func test_ac1_ein_satz_ohne_wert_entfaellt() -> void:
	var w: EinstiegZiele.Wahl = _wahl(Z.TEXT_FERN_SPAREN)
	w.summe = Z.KEIN_WERT
	var i: ZielkarteWerte.Inhalt = _werte().inhalt(w, _namen())
	assert_str(i.text).is_equal("Dein Netz verdient auch, während du weg bist.")
	assert_str(i.stand).is_equal("")
	assert_str(i.lesezeile).is_equal("")
	w = _wahl(Z.TEXT_TAKT_KEINE_LINIE)
	w.preis_linie = Z.KEIN_WERT
	assert_str(_werte().inhalt(w, _namen()).text).is_equal("Du hast gerade keine eigene Linie.")


# AC-2: Lage
func test_ac2_karte_und_zeile_enden_ueber_der_leiste() -> void:
	for bild: Vector2 in BILDER:
		_aufbauen(bild)
		for eingeklappt: bool in [false, true]:
			await _zeigen(Z.TEXT_FERN_REGION, true, eingeklappt)
			if eingeklappt:
				_karte.einklappen()
				_karte.fortschreiben(1000.0)
			var r: Rect2 = _karte.flaeche().get_global_rect()
			assert_float(r.end.y).is_equal_approx(BILDER[bild], 0.01)
			assert_float(r.position.x).is_equal(16.0)
			assert_float(r.size.x).is_equal(bild.x - 32.0)
			if eingeklappt:
				assert_float(r.size.y).is_equal(44.0)


func test_ac2_hoehe_nach_zeilen_mit_und_ohne_balken() -> void:
	_aufbauen()
	for balken: bool in [false, true]:
		await _zeigen(Z.TEXT_FERN_REGION, balken)
		var n: int = (_teil("Text") as Label).get_line_count()
		assert_float(_karte.flaeche().size.y).is_equal_approx(134.0 + n * 19.5 + (34.0 if balken else 0.0), 0.01)
		assert_float(_karte.knopf_rechts().get_global_rect().position.y).is_equal_approx(666.0, 0.01)
		assert_float(_karte.knopf_rechts().size.y).is_equal(48.0)


func test_ac2_nur_die_eigene_flaeche_nimmt_tipps_an() -> void:
	_aufbauen()
	for eingeklappt: bool in [false, true]:
		_karte.verbergen()
		await _zeigen(Z.TEXT_TAKT_ABFAHRT, false, eingeklappt)
		var r: Rect2 = _karte.flaeche().get_global_rect()
		_tipps.clear()
		for ort: Vector2 in [Vector2(195, r.position.y - 4.0), Vector2(195, r.end.y + 4.0), Vector2(8, r.end.y - 20.0),
				Vector2(195, 20)]:
			await _tippen(ort)
		assert_array(_tipps).is_equal(["darunter", "darunter", "darunter", "darunter"])
		_tipps.clear()
		await _tippen(r.position + Vector2(100, 24))
		assert_array(_tipps).is_empty()


func test_nahsicht_blendet_nur_die_zeile_aus() -> void:
	_aufbauen()
	await _zeigen(Z.TEXT_TAKT_ABFAHRT)
	_karte.nahsicht_setzen(true)
	assert_bool(_karte.flaeche().visible).is_true()
	_karte.einklappen()
	assert_bool(_karte.flaeche().visible).is_false()
	_karte.nahsicht_setzen(false)
	assert_bool(_karte.flaeche().visible).is_true()


# AC-3: ein- und ausklappen
func test_ac3_spaeter_und_zur_karte_klappen_ein_und_ein_tipp_auf_die_zeile_klappt_aus() -> void:
	_aufbauen()
	_karte.bewegung_reduziert = true
	for z: Array in TABELLE:
		await _zeigen(z[0], z[7])
		for knopf: Button in [_karte.knopf_links(), _karte.knopf_rechts()]:
			if not knopf.text in ["Später", "Zur Karte"]:
				continue
			await _tippen(knopf.get_global_rect().get_center())
			assert_bool(_karte.ist_eingeklappt()).override_failure_message("%s: %s" % [z[0], knopf.text]).is_true()
			assert_float(_karte.flaeche().size.y).is_equal(44.0)
			await _tippen(_karte.flaeche().get_global_rect().get_center())
			assert_bool(_karte.ist_eingeklappt()).is_false()
	assert_array(_tipps).is_empty()


func test_ac3_andere_knoepfe_melden_ihre_aktion_und_klappen_nicht_ein() -> void:
	_aufbauen()
	var aktionen: Dictionary = {Z.TEXT_TAKT_ABFAHRT: "takt_aendern", Z.TEXT_FERN_REGION: "investieren",
			Z.TEXT_FERN_ZUTEILEN: "schiff_zuteilen", Z.TEXT_BRENNPUNKT_ANSEHEN: "ansehen", Z.TEXT_ALLE_ERFUELLT: "weiter"}
	for text: StringName in aktionen:
		_tipps.clear()
		await _zeigen(text)
		await _tippen(_karte.knopf_rechts().get_global_rect().get_center())
		assert_array(_tipps).is_equal([aktionen[text]])
		assert_bool(_karte.ist_eingeklappt()).is_false()


func test_ac3_wechsel_dauert_150_ms_und_mit_reduzierter_bewegung_nicht() -> void:
	_aufbauen()
	await _zeigen(Z.TEXT_TAKT_ABFAHRT)
	var hoch: float = _karte.flaeche().size.y
	_karte.set_process(false)
	_karte.einklappen()
	assert_float(_karte.flaeche().size.y).is_equal(hoch)
	_karte.fortschreiben(75.0)
	assert_float(_karte.flaeche().size.y).is_between(45.0, hoch - 1.0)
	assert_float(_karte.flaeche().get_global_rect().end.y).is_equal_approx(730.0, 0.01)
	_karte.fortschreiben(75.0)
	assert_float(_karte.flaeche().size.y).is_equal(44.0)
	assert_bool(_karte.is_processing()).is_false()

	_karte.bewegung_reduziert = true
	_karte.ausklappen()
	assert_float(_karte.flaeche().size.y).is_equal(hoch)
	assert_bool(_karte.is_processing()).is_false()


func test_ac3_neuer_inhalt_laesst_die_form_und_erfuellt_text_steht_immer_als_karte() -> void:
	_aufbauen()
	await _zeigen(Z.TEXT_TAKT_ABFAHRT, false, true)
	assert_bool(_karte.ist_eingeklappt()).is_true()
	await _zeigen(Z.TEXT_TAKT_WARTET, false, true)
	assert_bool(_karte.ist_eingeklappt()).is_true()
	await _zeigen(Z.TEXT_TAKT_ERFUELLT, false, true)
	assert_bool(_karte.ist_eingeklappt()).is_false()
	_karte.einklappen()
	assert_bool(_karte.ist_eingeklappt()).is_false()


# AC-4: Fläche gegen Umriss, nicht Farbe gegen Farbe
func test_ac4_segmente_sind_voll_oder_nur_umriss_in_einer_farbe() -> void:
	_aufbauen()
	await _zeigen(Z.TEXT_FERN_REGION, true)
	assert_array((_teil("Segmente") as Zielkarte.Balken).anteile()).is_equal([1.0, 1.0, 0.0, 0.0])
	assert_array((_teil("Balken") as Zielkarte.Balken).anteile()).is_equal([0.699])
	assert_float((_teil("Segmente") as Control).size.y).is_equal(6.0)


# Muster L9: immer eine Zeile, nie Auslassungspunkte; der Stand entfällt zuerst.
func test_zielzeile_bleibt_bei_jeder_textgroesse_einzeilig_im_bild() -> void:
	for bild: Vector2 in BILDER:
		for pm: int in [1000, 1300, 2000]:
			_aufbauen(bild)
			_karte.schrift_setzen(pm)
			for z: Array in TABELLE:
				if z[5] == "":
					continue
				_karte.verbergen()
				await _zeigen(z[0], z[7], true)
				var name: Label = _teil("Kurzname")
				var stand: Label = _teil("Stand")
				assert_str(name.text).is_equal(z[5])
				assert_bool(stand.text.ends_with("›")).is_true()
				var voll: String = "›" if z[6] == "" else z[6] + " ›"
				if bild == REF and pm == 1000:
					assert_str(stand.text).is_equal(voll)
				else:
					assert_array(["›", voll]).contains([stand.text])
				var breite: float = 0.0
				for l: Label in [name, stand]:
					breite += l.get_theme_font(&"font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
							l.get_theme_font_size(&"font_size")).x
				assert_float(breite).is_less_equal(bild.x - 64.0)
				assert_float(_karte.flaeche().size.y).is_equal(44.0)


# EI-UX-AC-16: Große Schrift lässt die Knöpfe stehen, der Text scrollt.
func test_grosse_schrift_waechst_nach_oben_und_die_knoepfe_bleiben() -> void:
	for pm: int in [1300, 2000]:
		_aufbauen(KLEIN)
		_karte.oberkante_min_setzen(60.0)
		_karte.schrift_setzen(pm)
		for z: Array in TABELLE:
			await _zeigen(z[0], z[7])
			var r: Rect2 = _karte.flaeche().get_global_rect()
			assert_float(r.end.y).is_equal_approx(488.0, 0.01)
			assert_float(r.position.y).override_failure_message("%s bei %d" % [z[0], pm]).is_greater_equal(59.0)
			assert_float(_karte.knopf_rechts().get_global_rect().position.y).is_equal_approx(424.0, 0.01)
			assert_float(_karte.knopf_rechts().get_global_rect().end.x).override_failure_message(
					"%s bei %d: %s" % [z[0], pm, _karte.knopf_rechts().get_global_rect()]).is_less_equal(288.01)
			if z[3] != "" and z[4] != "":
				assert_float(_karte.knopf_links().get_global_rect().end.x).is_less_equal(
						_karte.knopf_rechts().get_global_rect().position.x + 0.01)


func test_werte_ungueltige_abschnitte_ergeben_null() -> void:
	assert_object(_werte()).is_not_null()
	assert_object(ZielkarteWerte.aus_text("{}")).is_null()
	var brueche: Dictionary = {
		"Text fehlt": func(d: Dictionary) -> void: d["texte"].erase("ei_ziel_fern_linie"),
		"Platzhalter fehlt": func(d: Dictionary) -> void: d["texte"]["ei_ziel_fern_linie"]["text"] = "ohne",
		"unbekannte Aktion": func(d: Dictionary) -> void: d["texte"]["ei_ziel_fern_linie"]["rechts"] = "kaufen",
		"Knopf fehlt": func(d: Dictionary) -> void: d["knoepfe"].erase("ansehen"),
		"Farbe": func(d: Dictionary) -> void: d["zeile_druck"] = "petrol",
		"Maß": func(d: Dictionary) -> void: d["segment_h"] = 0,
		"Lesezeile": func(d: Dictionary) -> void: d["lesezeile_offen"] = "{gespart} von {summe}",
	}
	for name: String in brueche:
		var d: Dictionary = JSON.parse_string(_roh())
		(brueche[name] as Callable).call(d["ziele"])
		assert_object(ZielkarteWerte.aus_text(JSON.stringify(d))).override_failure_message(name).is_null()
