## EO Story 020: Darstellung, Bewegung reduzieren und Textgröße im Geräte-Speicher (AC-46, AC-48; GDD Regeln 24, 25;
## TR-oberflaeche-013). Echte [GeraeteEinstellungen] und echtes [DarstellungSheet] gegen [FestePlattform] als
## Geräte-Speicher; „Neustart“, „Neue Welt“, „Import“ und „Neuladen“ sind eine neue Instanz auf demselben Speicher,
## ein gescheitertes Schreiben verweigert der Fake. Kein Datei-I/O.
extends GdUnitTestSuite

const Fx := preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")

## Kopie von `assets/data/darstellung/darstellung.json` als Fixture.
const WERTE: String = """{"textgroesse_stufen": [100, 115, 130, 150, 175, 200], "feld_h": 80, "feldname_h": 18,
"segment_h": 44, "chip_h": 52, "chip_luecke": 4, "lesezeile_h": 18, "schrift_feld": 15, "schrift_nebentext": 13,
"schrift": "#ECE4D4", "kante": "#648084", "gewaehlt_grund": "#ECE4D4", "gewaehlt_schrift": "#0C3440",
"texte": {"bewegung": "Bewegung reduzieren", "textgroesse": "Textgröße", "system": "System", "an": "An", "aus": "Aus",
"nur_geraet": "Gilt nur auf diesem Gerät.", "nur_bis_neuladen": "Gilt nur bis zum Neuladen."}}"""
const NUR_GERAET: String = "Gilt nur auf diesem Gerät."
const NUR_BIS_NEULADEN: String = "Gilt nur bis zum Neuladen."


func _werte() -> DarstellungSheet.Werte:
	return DarstellungSheet.Werte.aus_text(WERTE)


func _lage(lesbar: bool, faktor_pm: int = 1000, reduziert: bool = false) -> PlattformLage:
	return PlattformLage.new({&"schrift_system_lesbar": lesbar, &"schrift_faktor_pm": faktor_pm,
			&"reduzierte_bewegung_system": reduziert})


func _einstellungen(p: FestePlattform) -> GeraeteEinstellungen:
	return GeraeteEinstellungen.new(p, _werte().textgroesse_stufen)


func _sheet(e: GeraeteEinstellungen) -> DarstellungSheet:
	var s: DarstellungSheet = auto_free(DarstellungSheet.new())
	s.einrichten(e, _werte())
	s.aufbauen()
	return s


# --- Gemerkte Version (Einstieg Regel 14) -----------------------------------------------------------------------------

func test_gemerkte_version_ueberlebt_neuladen_und_jede_andere_wahl() -> void:
	var p := FestePlattform.new(_lage(false))
	var e := _einstellungen(p)
	assert_str(e.neu_gesehen()).is_empty()
	assert_bool(e.neu_gesehen_merken("0.1.0")).is_true()
	e.textgroesse_waehlen(150)
	e.bewegung_waehlen(GeraeteEinstellungen.AN)
	var neu := _einstellungen(p)
	assert_str(neu.neu_gesehen()).is_equal("0.1.0")
	assert_int(neu.textgroesse_prozent()).is_equal(150)


func test_gemerkte_version_sinkt_nie_auch_nicht_durch_einen_zweiten_tab() -> void:
	var p := FestePlattform.new(_lage(false))
	var a := _einstellungen(p)
	a.neu_gesehen_merken("0.9.0")
	var b := _einstellungen(p)
	b.neu_gesehen_merken("0.10.0")
	a.textgroesse_waehlen(200)
	assert_str(_einstellungen(p).neu_gesehen()).is_equal("0.10.0")
	assert_bool(a.neu_gesehen_merken("0.9.0")).is_true()
	assert_str(_einstellungen(p).neu_gesehen()).is_equal("0.10.0")


func test_scheitert_das_merken_bleibt_der_alte_wert_und_die_lesezeile() -> void:
	var p := FestePlattform.new(_lage(false))
	var e := _einstellungen(p)
	p.geraet_schreiben_erlauben(false)
	assert_bool(e.neu_gesehen_merken("0.1.0")).is_false()
	assert_str(e.neu_gesehen()).is_empty()
	assert_bool(e.nur_bis_neuladen()).is_false()


func test_ungueltige_gemerkte_version_gilt_als_nichts() -> void:
	for wert: String in ['"0.1"', "1", "null", '"neu"']:
		var p := FestePlattform.new(_lage(false))
		p.geraet_schreiben(GeraeteEinstellungen.SCHLUESSEL, '{"v":1,"neu_gesehen":%s}' % wert)
		assert_str(_einstellungen(p).neu_gesehen()).is_empty()


# --- AC-46 -------------------------------------------------------------------------------------------------------

func test_darstellung_frischer_speicher_steht_auf_system_mit_lesezeile_geraet() -> void:
	var s := _sheet(_einstellungen(FestePlattform.new(_lage(true))))
	assert_str(String(s.segment_gewaehlt())).is_equal("system")
	assert_str(s.lesezeile_text()).is_equal(NUR_GERAET)


# Nach dem Tipp steht der Zeiger noch auf dem Segment (`hover_pressed`): Die Schrift bleibt dunkel auf hellem Grund.
func test_darstellung_gewaehltes_segment_bleibt_unter_dem_zeiger_lesbar() -> void:
	var s := _sheet(_einstellungen(FestePlattform.new(_lage(true))))
	var knoepfe: Array[Node] = s.find_children("*", "Button", true, false)
	assert_array(knoepfe).is_not_empty()
	for k: Node in knoepfe:
		for farbe: StringName in [&"font_pressed_color", &"font_hover_pressed_color"]:
			assert_that((k as Button).get_theme_color(farbe)).is_equal(_werte().gewaehlt_schrift)


func test_darstellung_tipp_auf_die_gewaehlte_option_laesst_sie_markiert() -> void:
	# Arrange
	var blatt := _sheet(_einstellungen(StrengePlattform.new(_lage(false))))
	blatt.segment_tippen(GeraeteEinstellungen.AN)
	blatt.stufe_tippen(130)

	# Act: Ein echter Tipp schaltet den Knopf erst um und meldet dann.
	for name_: String in ["Segment_an", "Stufe_130"]:
		var knopf := blatt.find_child(name_, true, false) as Button
		knopf.set_pressed_no_signal(not knopf.button_pressed)
		knopf.pressed.emit()

	# Assert
	assert_str(String(blatt.segment_gewaehlt())).is_equal("an")
	assert_int(blatt.stufe_gewaehlt()).is_equal(130)


func test_darstellung_segmente_mindestens_44_und_unter_daumen_oben_auf_allen_bildern() -> void:
	var masse := Fx.masse()
	for bild: Dictionary in [Fx.REF, Fx.SE, Fx.KLEIN]:
		var e := _einstellungen(FestePlattform.new(_lage(false)))
		var huelle := DarstellungSheet.sheet(e, _werte())
		var daumen: float = huelle.daumen_oben(masse, bild)
		var rechtecke := DarstellungSheet.segment_rechtecke(huelle, _werte(), masse, bild, Fx.kf_oben(bild))
		rechtecke.append_array(DarstellungSheet.stufen_rechtecke(huelle, _werte(), masse, bild, Fx.kf_oben(bild)))
		assert_int(rechtecke.size()).is_equal(9)
		for r: Rect2 in rechtecke:
			assert_float(r.size.x).is_greater_equal(44.0)
			assert_float(r.size.y).is_greater_equal(44.0)
			assert_float(r.position.y).is_greater_equal(daumen)


func test_darstellung_wahl_schreibt_nur_den_geraete_speicher_ohne_plattform_aufrufe() -> void:
	var p := FestePlattform.new(_lage(true))
	var s := _sheet(_einstellungen(p))
	s.segment_tippen(GeraeteEinstellungen.AN)
	var gespeichert: Variant = JSON.parse_string(p.geraet_lesen(GeraeteEinstellungen.SCHLUESSEL))
	assert_str(String((gespeichert as Dictionary).get(GeraeteEinstellungen.FELD_BEWEGUNG, ""))).is_equal("an")
	# Texteingabe und Ansage der Plattform bleiben unberührt. Dass kein Kommando an den Kern geht, ist strukturell:
	# DarstellungSheet und GeraeteEinstellungen halten keinen KommandoPort.
	assert_int(p.aufrufe().size()).is_equal(0)


func test_darstellung_sheet_freigegeben_einstellungen_melden_weiter_ohne_fehler() -> void:
	var e := _einstellungen(FestePlattform.new(_lage(true)))
	var s: DarstellungSheet = DarstellungSheet.new()
	s.einrichten(e, _werte())
	s.aufbauen()
	s.free()
	assert_int(e.bewegung_geaendert.get_connections().size()).is_equal(0)
	assert_bool(e.bewegung_waehlen(GeraeteEinstellungen.AN)).is_true()


func test_darstellung_einrichten_zweimal_verbindet_einmal() -> void:
	var e := _einstellungen(FestePlattform.new(_lage(true)))
	var s := _sheet(e)
	s.einrichten(e, _werte())
	assert_int(e.bewegung_geaendert.get_connections().size()).is_equal(1)
	assert_int(e.schrift_geaendert.get_connections().size()).is_equal(1)


func test_bewegung_an_wirkt_sofort_ohne_bestaetigen() -> void:
	var e := _einstellungen(FestePlattform.new(_lage(true)))
	var s := _sheet(e)
	var gemeldet: Array[bool] = []
	e.bewegung_geaendert.connect(func(r: bool) -> void: gemeldet.append(r))
	s.segment_tippen(GeraeteEinstellungen.AN)
	assert_array(gemeldet).is_equal([true])
	assert_bool(e.bewegung_reduziert()).is_true()
	assert_str(String(s.segment_gewaehlt())).is_equal("an")


func test_bewegung_an_gilt_nach_neustart_neuer_welt_und_import() -> void:
	var p := FestePlattform.new(_lage(true))
	_einstellungen(p).bewegung_waehlen(GeraeteEinstellungen.AN)
	# Neustart, Neue Welt und Import bauen die Einstellungen neu auf demselben Geräte-Speicher.
	for _i: int in 3:
		var neu := _einstellungen(p)
		assert_str(String(neu.bewegung_wahl())).is_equal("an")
		assert_bool(neu.bewegung_reduziert()).is_true()


func test_bewegung_einstellungen_sind_keine_spielstand_abschnittsquelle() -> void:
	var e := _einstellungen(FestePlattform.new(_lage(true)))
	# Nur Abschnittsquellen gehen in Welt-Datei und Export; die Einstellungen sind keine.
	assert_bool(is_instance_of(e, EigenabschnittQuelle)).is_false()


func test_bewegung_schreiben_scheitert_wirkt_sofort_lesezeile_neuladen_danach_system() -> void:
	var p := FestePlattform.new(_lage(true))
	p.geraet_schreiben_erlauben(false)
	var e := _einstellungen(p)
	var s := _sheet(e)
	s.segment_tippen(GeraeteEinstellungen.AN)
	assert_bool(e.bewegung_reduziert()).is_true()
	assert_str(s.lesezeile_text()).is_equal(NUR_BIS_NEULADEN)
	var nach_neuladen := _sheet(_einstellungen(p))
	assert_str(String(nach_neuladen.segment_gewaehlt())).is_equal("system")
	assert_str(nach_neuladen.lesezeile_text()).is_equal(NUR_GERAET)


func test_bewegung_system_folgt_der_plattform() -> void:
	var p := FestePlattform.new(_lage(true, 1000, false))
	var e := _einstellungen(p)
	var gemeldet: Array[bool] = []
	e.bewegung_geaendert.connect(func(r: bool) -> void: gemeldet.append(r))
	p.lage_setzen(_lage(true, 1000, true))
	assert_array(gemeldet).is_equal([true])
	e.bewegung_waehlen(GeraeteEinstellungen.AUS)
	assert_bool(e.bewegung_reduziert()).is_false()


func test_bewegung_ungueltiger_eintrag_gilt_system() -> void:
	var p := FestePlattform.new(_lage(true))
	p.geraet_schreiben(GeraeteEinstellungen.SCHLUESSEL, "{\"v\":1,\"bewegung_reduzieren\":\"vielleicht\"}")
	assert_str(String(_einstellungen(p).bewegung_wahl())).is_equal("system")


# --- AC-48 -------------------------------------------------------------------------------------------------------

func test_textgroesse_nicht_lesbar_zeigt_feld_mit_sechs_stufen_und_100_gewaehlt() -> void:
	var s := _sheet(_einstellungen(FestePlattform.new(_lage(false))))
	assert_array(Array(s.stufen_angezeigt())).is_equal([100, 115, 130, 150, 175, 200])
	assert_int(s.stufe_gewaehlt()).is_equal(100)
	assert_int(s.schrift_feld_dp()).is_equal(15)


func test_textgroesse_200_schriftrolle_feld_30_sofort_ohne_bestaetigen() -> void:
	var e := _einstellungen(FestePlattform.new(_lage(false)))
	var s := _sheet(e)
	var gemeldet: Array[int] = []
	e.schrift_geaendert.connect(func(f: int) -> void: gemeldet.append(f))
	s.stufe_tippen(200)
	assert_array(gemeldet).is_equal([2000])
	assert_int(s.schrift_feld_dp()).is_equal(30)
	var name_label: Label = s.get_child(0)
	assert_int(name_label.get_theme_font_size(&"font_size")).is_equal(30)


func test_textgroesse_200_bleibt_nach_neuer_welt_und_import() -> void:
	var p := FestePlattform.new(_lage(false))
	_einstellungen(p).textgroesse_waehlen(200)
	for _i: int in 2:
		assert_int(_sheet(_einstellungen(p)).stufe_gewaehlt()).is_equal(200)


func test_textgroesse_lesbar_160_feld_fehlt_und_gilt_150() -> void:
	var e := _einstellungen(FestePlattform.new(_lage(true, 1600)))
	var s := _sheet(e)
	assert_int(s.stufen_angezeigt().size()).is_equal(0)
	assert_int(DarstellungSheet.sheet(e, _werte()).n_felder).is_equal(1)
	assert_int(e.textgroesse_prozent()).is_equal(150)


func test_textgroesse_lesbar_250_gilt_200() -> void:
	# PlattformLage begrenzt den Faktor auf 2000; die Abrundung hält auch dann bei der letzten Stufe.
	var e := _einstellungen(FestePlattform.new(_lage(true, 2500)))
	assert_int(e.textgroesse_prozent()).is_equal(200)


func test_textgroesse_schreiben_scheitert_130_sofort_lesezeile_neuladen_danach_startwert() -> void:
	var p := FestePlattform.new(_lage(false))
	p.geraet_schreiben_erlauben(false)
	var e := _einstellungen(p)
	var s := _sheet(e)
	s.stufe_tippen(130)
	assert_int(e.textgroesse_prozent()).is_equal(130)
	assert_str(s.lesezeile_text()).is_equal(NUR_BIS_NEULADEN)
	assert_int(_einstellungen(p).textgroesse_prozent()).is_equal(100)


func test_textgroesse_ungueltiger_eintrag_gilt_startwert() -> void:
	var p := FestePlattform.new(_lage(false))
	p.geraet_schreiben(GeraeteEinstellungen.SCHLUESSEL, "{\"v\":1,\"textgroesse\":120}")
	assert_int(_einstellungen(p).textgroesse_prozent()).is_equal(100)


func test_werte_aus_text_ungueltige_stufen_liefert_null() -> void:
	assert_object(_werte()).is_not_null()
	assert_object(DarstellungSheet.Werte.aus_text(WERTE.replace("[100, 115", "[90, 115"))).is_null()
	assert_object(DarstellungSheet.Werte.aus_text(WERTE.replace("200]", "250]"))).is_null()
	assert_object(DarstellungSheet.Werte.aus_text("")).is_null()


# --- Geräte-Speicher nur unter `otd.geraet.v1` (ADR-0009 §8, Control-Manifest Ausnahme) --------------------------

## Plattform, die wie [WebPlattform] nur den einen Schlüssel des Geräte-Speichers annimmt und alle Zugriffe zählt.
class StrengePlattform extends FestePlattform:
	var fremde_schluessel: Array[String] = []

	func geraet_lesen(schluessel: String) -> String:
		if schluessel != WebPlattform.GERAET_SCHLUESSEL:
			fremde_schluessel.append(schluessel)
			return ""
		return super(schluessel)

	func geraet_schreiben(schluessel: String, wert: String) -> bool:
		if schluessel != WebPlattform.GERAET_SCHLUESSEL:
			fremde_schluessel.append(schluessel)
			return false
		return super(schluessel, wert)


func test_geraete_speicher_nutzt_nur_den_schluessel_otd_geraet_v1() -> void:
	# Arrange
	var p := StrengePlattform.new(_lage(false))
	var e := _einstellungen(p)

	# Act
	e.bewegung_waehlen(GeraeteEinstellungen.AN)
	e.textgroesse_waehlen(150)
	var neu := _einstellungen(p)

	# Assert: kein anderer Schlüssel, beide Wahlen überleben das Neuladen, nichts gescheitert.
	assert_array(p.fremde_schluessel).is_empty()
	assert_bool(e.nur_bis_neuladen()).is_false()
	assert_str(String(neu.bewegung_wahl())).is_equal("an")
	assert_int(neu.textgroesse_prozent()).is_equal(150)


func test_geraete_speicher_inhalt_ist_ein_objekt_mit_version() -> void:
	# Arrange
	var p := StrengePlattform.new(_lage(false))
	var e := _einstellungen(p)

	# Act
	e.textgroesse_waehlen(130)

	# Assert: `{"v":1,"bewegung_reduzieren":"system","textgroesse":130}`, unter 200 Byte.
	var roh: String = p.geraet_lesen(WebPlattform.GERAET_SCHLUESSEL)
	var d: Dictionary = JSON.parse_string(roh) as Dictionary
	assert_int(int(d.get("v", 0))).is_equal(1)
	assert_str(String(d.get("bewegung_reduzieren", ""))).is_equal("system")
	assert_int(int(d.get("textgroesse", 0))).is_equal(130)
	assert_int(roh.to_utf8_buffer().size()).is_less(200)


func test_geraete_speicher_ohne_feld_textgroesse_schreibt_keine_textgroesse() -> void:
	# Arrange: Systemgröße lesbar, das Feld „Textgröße“ gibt es nicht (ADR-0009 §8, §11).
	var p := StrengePlattform.new(_lage(true))
	var e := _einstellungen(p)

	# Act
	e.bewegung_waehlen(GeraeteEinstellungen.AUS)

	# Assert
	var d: Dictionary = JSON.parse_string(p.geraet_lesen(WebPlattform.GERAET_SCHLUESSEL)) as Dictionary
	assert_bool(d.has("textgroesse")).is_false()
	assert_str(String(d.get("bewegung_reduzieren", ""))).is_equal("aus")


func test_geraete_speicher_ungueltiges_json_gilt_vorgaben() -> void:
	var p := StrengePlattform.new(_lage(false))
	p.geraet_schreiben(WebPlattform.GERAET_SCHLUESSEL, "kein json")
	var e := _einstellungen(p)
	assert_str(String(e.bewegung_wahl())).is_equal("system")
	assert_int(e.textgroesse_prozent()).is_equal(100)
