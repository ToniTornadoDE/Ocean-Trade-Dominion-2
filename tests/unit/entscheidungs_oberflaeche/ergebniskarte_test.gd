## Prüft [Ergebniskarte] und [ErgebniskarteWerte] (Entscheidungs-Oberfläche Story 029; Nachweis AC-63, AC-63b, AC-64;
## GDD nachweis.md Regeln 8 bis 12, Visual/Audio „Die Ergebniskarte“): Texte, Pillenart gefüllt/Umriss, Reihenfolge der
## Rest-Karte, Grund ohne Stufe. Daten aus der Factory, kein I/O. Den Screenshot belegt `tests/web/ergebniskarten_szene`.
extends GdUnitTestSuite

const Eintraege: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/nachweis_eintraege.gd")


func _karte(daten: Ergebniskarte.Daten) -> Ergebniskarte:
	var karte: Ergebniskarte = auto_free(Ergebniskarte.new(Eintraege.werte(), daten))
	add_child(karte)
	return karte


func _text(karte: Node, knoten: String) -> String:
	return (karte.find_child(knoten, true, false) as Label).text


func _pillenstil(karte: Node, knoten: String = "Pille") -> StyleBoxFlat:
	return (karte.find_child(knoten, true, false) as PanelContainer).get_theme_stylebox(&"panel") as StyleBoxFlat


func _pillenschrift(karte: Node, knoten: String = "Pille") -> Color:
	return (karte.find_child(knoten, true, false).get_node("Wort") as Label).get_theme_color(&"font_color")


func test_werte_lesen_gdd_farben_und_masse() -> void:
	# Arrange / Act
	var w: ErgebniskarteWerte = Eintraege.werte()
	# Assert
	assert_object(w).is_not_null()
	assert_str(w.grund.to_html(false).to_upper()).is_equal("184C58")
	assert_str(w.schrift.to_html(false).to_upper()).is_equal("ECE4D4")
	assert_str(w.schrift_leise.to_html(false).to_upper()).is_equal("C8C0B0")
	assert_str(w.schrift_auf_pille.to_html(false).to_upper()).is_equal("0C3440")
	assert_int(w.pille_hoehe).is_equal(24)
	assert_int(w.pille_klein_hoehe).is_equal(20)
	assert_int(w.radius).is_equal(12)


func test_werte_lehnen_ungueltige_texte_ab() -> void:
	# Arrange
	var gut: Dictionary = JSON.parse_string(Eintraege.werte_json())
	var ohne_feld: Dictionary = gut.duplicate()
	ohne_feld.erase("pille_hoehe")
	var falsche_farbe: Dictionary = gut.duplicate()
	falsche_farbe["schrift"] = "kein-farbwert"
	var null_hoehe: Dictionary = gut.duplicate()
	null_hoehe["pille_hoehe"] = 0
	var halbe_groesse: Dictionary = gut.duplicate()
	halbe_groesse["groesse_satz"] = 16.5
	# Act / Assert
	assert_object(ErgebniskarteWerte.aus_text("")).is_null()
	assert_object(ErgebniskarteWerte.aus_text("[]")).is_null()
	assert_object(ErgebniskarteWerte.aus_text(JSON.stringify(ohne_feld))).is_null()
	assert_object(ErgebniskarteWerte.aus_text(JSON.stringify(falsche_farbe))).is_null()
	assert_object(ErgebniskarteWerte.aus_text(JSON.stringify(null_hoehe))).is_null()
	assert_object(ErgebniskarteWerte.aus_text(JSON.stringify(halbe_groesse))).is_null()


# AC-63: Stufenwort, Vergleich, Satz mit „120 TEU“, Zusatz und Betrag stehen als Text.
func test_ac63_e1_zeigt_stufenwort_vergleich_satz_zusatz_und_betrag() -> void:
	# Arrange / Act
	var karte: Ergebniskarte = _karte(Eintraege.e1_ac6())
	# Assert
	assert_str(_text(karte.find_child("Pille", true, false), "Wort")).is_equal("Plus · groß")
	assert_str(_text(karte, "Vergleich")).is_equal("stärker als prognostiziert")
	assert_str(_text(karte, "Satz")).contains("120 TEU")
	assert_str(_text(karte, "Zusatz0")).is_equal(
			"Das Fenster war kürzer als ein Umlauf (8 h von 12 h); spätere Wirkung fehlt.")
	assert_str(_text(karte, "Betrag")).is_equal("+6\u202f300,00 Geld in 8 h")


# AC-63: Positive Pille gefüllt in Knochenweiß, Schrift Petrol(-Grund).
func test_ac63_e1_pille_ist_gefuellt_knochenweiss_mit_petrol_schrift() -> void:
	# Arrange
	var w: ErgebniskarteWerte = Eintraege.werte()
	# Act
	var karte: Ergebniskarte = _karte(Eintraege.e1_ac6())
	# Assert
	var stil: StyleBoxFlat = _pillenstil(karte)
	assert_bool(stil.draw_center).is_true()
	assert_bool(stil.bg_color.is_equal_approx(w.schrift)).is_true()
	assert_int(stil.border_width_left).is_equal(0)
	assert_bool(_pillenschrift(karte).is_equal_approx(w.schrift_auf_pille)).is_true()
	assert_float((karte.find_child("Pille", true, false) as Control).custom_minimum_size.y).is_equal(float(w.pille_hoehe))


# AC-63: „darunter klein“: der Betrag folgt Satz und Zusatz und ist kleiner als der Satz.
func test_ac63_betrag_steht_unter_dem_zusatz_und_ist_kleiner_als_der_satz() -> void:
	# Arrange / Act
	var karte: Ergebniskarte = _karte(Eintraege.e1_ac6())
	var spalte: Node = karte.get_node("Spalte")
	var satz: Label = karte.find_child("Satz", true, false)
	var betrag: Label = karte.find_child("Betrag", true, false)
	# Assert
	var reihenfolge: Array[String] = []
	for kind: Node in spalte.get_children():
		reihenfolge.append(String(kind.name))
	assert_array(reihenfolge).is_equal(["Kopf", "Satz", "Zusatz0", "Betrag"])
	assert_int(betrag.get_theme_font_size(&"font_size")).is_less(satz.get_theme_font_size(&"font_size"))


# AC-63b: Stufe −2 als Umriss in Knochenweiß, nicht gefüllt.
func test_ac63b_negative_pille_ist_umriss_in_knochenweiss() -> void:
	# Arrange
	var w: ErgebniskarteWerte = Eintraege.werte()
	# Act
	var karte: Ergebniskarte = _karte(Eintraege.minus_mittel())
	# Assert
	var stil: StyleBoxFlat = _pillenstil(karte)
	assert_bool(stil.draw_center).is_false()
	assert_int(stil.border_width_left).is_equal(w.pille_umriss)
	assert_bool(stil.border_color.is_equal_approx(w.schrift)).is_true()
	assert_bool(_pillenschrift(karte).is_equal_approx(w.schrift)).is_true()
	assert_str(_text(karte.find_child("Pille", true, false), "Wort")).is_equal("Minus · mittel")


# AC-63b: Stufe 0 als Umriss in Knochen-Zwei, nicht gefüllt.
func test_ac63b_stufe_null_pille_ist_umriss_in_knochen_zwei() -> void:
	# Arrange
	var w: ErgebniskarteWerte = Eintraege.werte()
	# Act
	var karte: Ergebniskarte = _karte(Eintraege.kaum_wirkung())
	# Assert
	var stil: StyleBoxFlat = _pillenstil(karte)
	assert_bool(stil.draw_center).is_false()
	assert_int(stil.border_width_left).is_equal(w.pille_umriss)
	assert_bool(stil.border_color.is_equal_approx(w.schrift_leise)).is_true()
	assert_str(_text(karte.find_child("Pille", true, false), "Wort")).is_equal("kaum Wirkung")


func test_pillenform_haengt_nur_am_vorzeichen() -> void:
	# Arrange / Act / Assert
	for stufe: int in [1, 2, 3]:
		assert_int(Ergebniskarte.pillenform(stufe)).is_equal(Ergebniskarte.Pillenform.GEFUELLT)
	for stufe: int in [-1, -2, -3]:
		assert_int(Ergebniskarte.pillenform(stufe)).is_equal(Ergebniskarte.Pillenform.UMRISS)
	assert_int(Ergebniskarte.pillenform(0)).is_equal(Ergebniskarte.Pillenform.UMRISS_LEISE)


# AC-64: In der Prüfliste aus dem Fenster von AC-39 steht „Zusammenspiel/Markt“ unter den Eingriffen.
func test_ac64_rest_karte_steht_in_der_liste_unter_den_eingriffen() -> void:
	# Arrange
	var liste: VBoxContainer = auto_free(VBoxContainer.new())
	add_child(liste)
	# Act
	for daten: Ergebniskarte.Daten in Eintraege.fenster_ac39():
		liste.add_child(Ergebniskarte.new(Eintraege.werte(), daten))
	# Assert
	var arten: Array[int] = []
	for karte: Node in liste.get_children():
		arten.append((karte as Ergebniskarte).art())
	assert_array(arten).is_equal([Ergebniskarte.Art.EINGRIFF, Ergebniskarte.Art.EINGRIFF, Ergebniskarte.Art.REST])


# AC-64: Pille und Betrag der Rest-Karte zeigen den Rest; darunter die Zeile „zusammen“ mit kleiner Pille und Betrag.
func test_ac64_rest_pille_zeigt_rest_und_zusammen_steht_darunter() -> void:
	# Arrange
	var w: ErgebniskarteWerte = Eintraege.werte()
	# Act
	var karte: Ergebniskarte = _karte(Eintraege.fenster_ac39()[2])
	# Assert
	assert_str(_text(karte.find_child("Pille", true, false), "Wort")).is_equal("Plus · mittel")
	assert_str(_text(karte, "Betrag")).is_equal("+1\u202f900,00 Geld in 8 h")
	assert_object(karte.find_child("Vergleich", true, false)).is_null()
	var spalte: Node = karte.get_node("Spalte")
	var letzte: Node = spalte.get_child(spalte.get_child_count() - 1)
	assert_str(String(letzte.name)).is_equal("Zusammen")
	assert_int(karte.find_child("Betrag", true, false).get_index()).is_less(letzte.get_index())
	assert_str(_text(letzte, "ZusammenWort")).is_equal("zusammen:")
	assert_str(_text(letzte.get_node("ZusammenPille"), "Wort")).is_equal("kaum Wirkung")
	assert_str(_text(letzte, "ZusammenBetrag")).is_equal("0,00 Geld")
	var klein: Control = letzte.get_node("ZusammenPille")
	assert_float(klein.custom_minimum_size.y).is_equal(float(w.pille_klein_hoehe))
	assert_bool(_pillenstil(letzte, "ZusammenPille").draw_center).is_false()
	assert_bool(karte.ist_antippbar()).is_false()


# AC-64: E4 „nicht ermittelt (Grenze erreicht)“ zeigt das Wort und den Grund, ohne Stufe und ohne Betrag.
func test_ac64_e4_zeigt_grund_ohne_stufe_und_ohne_betrag() -> void:
	# Arrange / Act
	var karte: Ergebniskarte = _karte(Eintraege.e4_grenze())
	# Assert
	assert_object(karte.find_child("Pille", true, false)).is_null()
	assert_object(karte.find_child("Betrag", true, false)).is_null()
	assert_object(karte.find_child("Vergleich", true, false)).is_null()
	assert_object(karte.find_child("Zusammen", true, false)).is_null()
	assert_str(_text(karte, "NichtErmittelt")).is_equal("nicht ermittelt")
	assert_str(_text(karte, "Satz")).contains("In diesem Fenster hatten schon 3 Maßnahmen einen Nachweis.")
	assert_bool(karte.ist_antippbar()).is_false()


# Zeitraffer Story 014, Mockup zeitraffer.html: Kartenzeile „Linie … · Takt …“ steht als erste Zeile über dem Kopf.
func test_bezug_steht_als_erste_zeile_ueber_dem_kopf() -> void:
	# Arrange
	var d: Ergebniskarte.Daten = Eintraege.e1_ac6()
	d.bezug_text = "Linie Nord · Takt 8 h"
	# Act
	var karte: Ergebniskarte = _karte(d)
	# Assert
	var spalte: Node = karte.find_child("Spalte", true, false)
	assert_str(spalte.get_child(0).name).is_equal("Bezug")
	assert_str(_text(karte, "Bezug")).is_equal("Linie Nord · Takt 8 h")
	assert_str(spalte.get_child(1).name).is_equal("Kopf")


func test_ohne_bezug_keine_zeile() -> void:
	var karte: Ergebniskarte = _karte(Eintraege.e1_ac6())
	assert_object(karte.find_child("Bezug", true, false)).is_null()
