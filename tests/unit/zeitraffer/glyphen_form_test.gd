## Tests zu ZR AC-36 (Zeitraffer-Story 017; UX-Spec `zeitraffer.md` Component Inventory „Logbuch-Zeile“): Die Glyphen
## der Eintragsarten unterscheiden sich in der Form, nicht nur in der Farbe, damit sie in Graustufen lesbar bleiben.
## Die Sichtprüfung des Graustufen-Belegs nimmt der Lead ab (Evidence-Datei der Story).
extends GdUnitTestSuite

const Saetze = preload("res://tests/fixtures/zeitraffer/zr_017_saetze.gd")
const SZENE_LB: String = "res://src/anzeige/zeitraffer/logbuch_blatt.tscn"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const BILD: Vector2i = Vector2i(390, 844)
## Eintragsarten mit Glyphe (Hinweis, Abrechnung, Ereignis, KI).
const ARTEN: Array[StringName] = [&"hinweis", &"abrechnung", &"ereignis", &"ki"]
## Kantenlänge der Probe in dp.
const D: float = 14.0


func test_jede_art_hat_eine_eigene_formart() -> void:
	var typen: Dictionary = {}
	for art: StringName in ARTEN:
		var f: Dictionary = LogbuchBlatt.GlyphenFeld.form(art, D)
		assert_str(String(f["typ"])).override_failure_message("ohne Form: " + art).is_not_empty()
		assert_int((f["punkte"] as PackedVector2Array).size()).is_greater(0)
		typen[f["typ"]] = art
	assert_int(typen.size()).is_equal(ARTEN.size())


func test_formen_unterscheiden_sich_paarweise_in_den_punkten() -> void:
	for i: int in ARTEN.size():
		for j: int in range(i + 1, ARTEN.size()):
			var a: PackedVector2Array = LogbuchBlatt.GlyphenFeld.form(ARTEN[i], D)["punkte"]
			var b: PackedVector2Array = LogbuchBlatt.GlyphenFeld.form(ARTEN[j], D)["punkte"]
			assert_bool(a == b).override_failure_message("%s gleich %s" % [ARTEN[i], ARTEN[j]]).is_false()


func test_glyphen_im_logbuch_tragen_jede_art_und_nur_die_form_unterscheidet() -> void:
	var lb: LogbuchBlatt = (load(SZENE_LB) as PackedScene).instantiate() as LogbuchBlatt
	add_child(auto_free(lb))
	lb.einrichten(ZeitrafferBildWerte.laden(), ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)),
			BILD)
	lb.inhalt_setzen(Saetze.logbuch_verlauf(), Saetze.logbuch_fenster(), 0, Saetze.JETZT_S)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)
	var farben: Dictionary = {}
	for g: Node in lb.find_children("Glyphe", "", true, false):
		var feld: LogbuchBlatt.GlyphenFeld = g as LogbuchBlatt.GlyphenFeld
		farben[feld.art] = feld.farbe
	assert_array(farben.keys()).contains_exactly_in_any_order(ARTEN)
	# Abrechnung, Ereignis und KI stehen in derselben Farbe: lesbar sind sie nur über die Form.
	assert_bool(farben[&"abrechnung"] == farben[&"ereignis"] and farben[&"ereignis"] == farben[&"ki"]).is_true()
