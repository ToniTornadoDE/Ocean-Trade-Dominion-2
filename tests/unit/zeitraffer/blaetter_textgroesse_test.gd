## Tests der Textgröße in Rückkehr-Halbblatt und Logbuch (Entscheidungs-Oberfläche Regel 25, AC-48; UX-Spec
## `design/ux/zeitraffer.md`, Accessibility „Schriftskalierung“): Zeilen wachsen in der Höhe, kein Text wird gekürzt oder
## ragt aus dem Blatt, das Halbblatt behält seine Höchsthöhe, und „Weiter“ bleibt an seinem Platz.
extends GdUnitTestSuite

const Saetze = preload("res://tests/fixtures/zeitraffer/zr_017_saetze.gd")
const SZENE_HB: String = "res://src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn"
const SZENE_LB: String = "res://src/anzeige/zeitraffer/logbuch_blatt.tscn"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
## Kleinstes und Referenz-Bild (`EO_KLEIN`, `EO_REF`).
const BILDER: Array[Vector2i] = [Vector2i(320, 568), Vector2i(390, 844)]
const STUFEN: Array[int] = [1000, 1150, 1300, 1500, 1750, 2000]
const HOECHST_PCT: int = 45
## Lange Unterzeile: 46 h und abgelieferte TEU.
const ABW_S: int = 46 * 3600
const TEU: int = 1170


func _namen(art: StringName, _wert: int) -> String:
	return {LogbuchBlatt.NAME_REEDEREI: "Südkreuz", LogbuchBlatt.NAME_HAFEN: "Schanghai", LogbuchBlatt.NAME_REGION: "Südamerika",
			LogbuchBlatt.NAME_EREIGNIS: "Hafenmesse in Buenos Aires"}[art]


func _zeilen_text(z: LogbuchQuelle.Zeile) -> String:
	return LogbuchBlatt.zeilen_text(ZeitrafferBildWerte.laden(), z, _namen)


func _karte_werte() -> ErgebniskarteWerte:
	return ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE))


func _halbblatt(bild: Vector2i, pm: int) -> RueckkehrHalbblatt:
	var hb: RueckkehrHalbblatt = (load(SZENE_HB) as PackedScene).instantiate() as RueckkehrHalbblatt
	add_child(auto_free(hb))
	hb.einrichten(ZeitrafferBildWerte.laden(), _karte_werte(), HOECHST_PCT, bild)
	hb.schrift_setzen(pm)
	hb.inhalt_setzen(Saetze.KOPF_T_S, ABW_S, Saetze.halbblatt_fenster(), Saetze.halbblatt_verlauf(12),
			_zeilen_text, TEU)
	return hb


func _logbuch(bild: Vector2i, pm: int) -> LogbuchBlatt:
	var lb: LogbuchBlatt = (load(SZENE_LB) as PackedScene).instantiate() as LogbuchBlatt
	add_child(auto_free(lb))
	lb.einrichten(ZeitrafferBildWerte.laden(), _karte_werte(), bild, HOECHST_PCT)
	lb.schrift_setzen(pm)
	lb.inhalt_setzen(Saetze.logbuch_verlauf(), Saetze.logbuch_fenster(), 0, Saetze.JETZT_S, _namen)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)
	return lb


func _warten() -> void:
	for i: int in 6:
		await get_tree().process_frame


func _groesse(blatt: Control, knoten: String) -> int:
	return (blatt.find_child(knoten, true, false) as Control).get_theme_font_size(&"font_size")


# Jeder sichtbare Text liegt waagrecht im Blatt, ist hoch genug für alle seine Zeilen und nicht auf Zeilen begrenzt.
func _texte_pruefen(blatt: Control, wo: String) -> void:
	for l: Label in blatt.find_children("*", "Label", true, false):
		if not l.is_visible_in_tree() or l.text.is_empty():
			continue
		var r: Rect2 = l.get_global_rect()
		var schrift: Font = l.get_theme_font(&"font")
		var groesse: int = l.get_theme_font_size(&"font_size")
		var text_b: float = r.size.x if l.autowrap_mode != TextServer.AUTOWRAP_OFF \
				else schrift.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
		assert_float(r.position.x + text_b).override_failure_message("%s: „%s“ ragt rechts hinaus" % [wo, l.text]) \
				.is_less_equal(blatt.get_global_rect().end.x + 0.5)
		assert_int(l.get_visible_line_count()).override_failure_message("%s: „%s“ gekürzt" % [wo, l.text]) \
				.is_equal(l.get_line_count())
		for wort: String in l.text.split(" "):
			assert_float(schrift.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x) \
					.override_failure_message("%s: „%s“ bricht mitten im Wort" % [wo, wort]).is_less_equal(maxf(r.size.x, text_b) + 0.5)


func test_schriften_verdoppeln_sich_und_kehren_zurueck() -> void:
	var hb: RueckkehrHalbblatt = _halbblatt(BILDER[1], 1000)
	var lb: LogbuchBlatt = _logbuch(BILDER[1], 1000)
	await _warten()
	var proben: Array = [[hb, "Kopf"], [hb, "Unterzeile"], [hb, "VerlaufKopf"], [hb, "Weiter"], [hb, "Text"], [hb, "Satz"],
			[lb, "Kopf"], [lb, "Unterzeile"], [lb, "Neu"], [lb, "Tag0"], [lb, "Text"], [lb, "Zeit"]]
	var vorher: Array = proben.map(func(p: Array) -> int: return _groesse(p[0], p[1]))
	hb.schrift_setzen(2000)
	lb.schrift_setzen(2000)
	for i: int in proben.size():
		assert_int(_groesse(proben[i][0], proben[i][1])).override_failure_message(proben[i][1]).is_equal(2 * vorher[i])
	hb.schrift_setzen(1000)
	lb.schrift_setzen(1000)
	assert_array(proben.map(func(p: Array) -> int: return _groesse(p[0], p[1]))).is_equal(vorher)


func test_halbblatt_zeigt_auf_jeder_stufe_alle_texte_ganz() -> void:
	for bild: Vector2i in BILDER:
		for pm: int in STUFEN:
			var hb: RueckkehrHalbblatt = _halbblatt(bild, pm)
			await _warten()
			_texte_pruefen(hb, "Halbblatt %s bei %d" % [bild, pm])


func test_logbuch_zeigt_auf_jeder_stufe_alle_texte_ganz() -> void:
	for bild: Vector2i in BILDER:
		for pm: int in STUFEN:
			var lb: LogbuchBlatt = _logbuch(bild, pm)
			await _warten()
			_texte_pruefen(lb, "Logbuch %s bei %d" % [bild, pm])


func test_halbblatt_behaelt_hoehe_weiter_und_mindestens_den_platz_der_liste() -> void:
	for bild: Vector2i in BILDER:
		var klein: RueckkehrHalbblatt = _halbblatt(bild, 1000)
		var gross: RueckkehrHalbblatt = _halbblatt(bild, 2000)
		await _warten()
		assert_int(gross.blatt_hoehe()).is_equal(klein.blatt_hoehe())
		assert_int(gross.oberkante()).is_equal(klein.oberkante())
		# „Weiter“ bleibt an seinem Platz; die Zeilenhöhe der großen Schrift darf ihn um höchstens 1 dp strecken.
		var gross_r: Rect2 = (gross.find_child("Weiter", true, false) as Control).get_global_rect()
		var klein_r: Rect2 = (klein.find_child("Weiter", true, false) as Control).get_global_rect()
		assert_bool(gross_r.encloses(klein_r) and klein_r.grow(1.0).encloses(gross_r)) \
				.override_failure_message("„Weiter“ bei %s: %s statt %s" % [bild, gross_r, klein_r]).is_true()
		assert_float((gross.find_child("Liste", true, false) as Control).size.y).is_greater_equal(80.0)


func test_logbuch_kopf_schalter_und_liste_ueberlappen_nicht() -> void:
	for bild: Vector2i in BILDER:
		for halb: bool in [false, true]:
			var lb: LogbuchBlatt = _logbuch(bild, 2000)
			lb.halb_setzen(halb)
			await _warten()
			var unten: float = 0.0
			for knoten: String in ["Kopf", "Unterzeile", "Filter", "Liste"]:
				var c: Control = lb.get_node(knoten)
				if not c.visible:
					continue
				assert_float(c.position.y).override_failure_message("%s %s halb %s" % [knoten, bild, halb]).is_greater_equal(unten)
				unten = c.position.y + maxf(c.size.y, c.get_combined_minimum_size().y)
			assert_float(unten).is_less_equal(lb.size.y)
			assert_float((lb.get_node("Liste") as Control).size.y).is_greater_equal(80.0)


func test_neue_stufe_behaelt_den_inhalt() -> void:
	var hb: RueckkehrHalbblatt = _halbblatt(BILDER[0], 1000)
	var lb: LogbuchBlatt = _logbuch(BILDER[0], 1000)
	await _warten()
	var texte: Callable = func(b: Control) -> Array:
		var t: Array = b.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
		t.sort()
		return t
	var vor_hb: Array = texte.call(hb)
	var vor_lb: Array = texte.call(lb)
	hb.schrift_setzen(2000)
	lb.schrift_setzen(2000)
	await _warten()
	assert_array(texte.call(hb)).is_equal(vor_hb)
	assert_array(texte.call(lb)).is_equal(vor_lb)
