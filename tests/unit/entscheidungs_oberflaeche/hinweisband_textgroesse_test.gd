## Tests der Textgröße im Hinweisband (EO Regel 25, AC-48; UX-Spec `design/ux/hauptbildschirm.md`, Schriftrollen: das Band
## bleibt einzeilig und kürzt). Die Trefferfläche bleibt gleich, damit Karte und Blätter darunter nicht rücken.
extends GdUnitTestSuite

const PFAD: String = "res://assets/data/darstellung/hinweisband.json"
const STUFEN: Array[int] = [1000, 1150, 1300, 1500, 1750, 2000]


class BandSicht extends SpielstandLesesicht:
	var kennung: StringName = SpielstandLesesicht.BAND_NICHT_GESICHERT

	func _init() -> void:
		super(null, null, null)

	func band() -> StringName:
		return kennung


func _band(kennung: StringName, breite: float, pm: int) -> Hinweisband:
	var sicht := BandSicht.new()
	sicht.kennung = kennung
	var band := Hinweisband.new()
	add_child(auto_free(band))
	band.einrichten(sicht, HinweisbandWerte.aus_text(FileAccess.get_file_as_string(PFAD)))
	band.bild_setzen({"b": breite, "h": 568.0, "safe_o": 20.0, "safe_u": 0.0})
	band.schrift_setzen(pm)
	band.aktualisieren(true)
	return band


func test_schrift_waechst_und_trefferflaeche_bleibt() -> void:
	var klein: Hinweisband = _band(SpielstandLesesicht.BAND_NICHT_GESICHERT, 390.0, 1000)
	var gross: Hinweisband = _band(SpielstandLesesicht.BAND_NICHT_GESICHERT, 390.0, 2000)
	assert_int(klein.schrift_groesse()).is_equal(13)
	assert_int(gross.schrift_groesse()).is_equal(26)
	assert_float(gross.size.y).is_equal(klein.size.y)
	assert_float(gross.unterkante()).is_equal(klein.unterkante())
	assert_float(gross.size.x).is_greater(klein.size.x)


func test_text_passt_auf_jeder_stufe_in_die_pille() -> void:
	for breite: float in [320.0, 390.0]:
		for pm: int in STUFEN:
			for kennung: String in ["nicht_gesichert", "speicher_voll", "speichern_nicht_moeglich"]:
				var band: Hinweisband = _band(StringName(kennung), breite, pm)
				var schrift: Font = band.get_theme_default_font()
				var wo: String = "%s auf %d bei %d" % [kennung, breite, pm]
				var text_b: float = schrift.get_string_size(band.gezeigte_zeile(), HORIZONTAL_ALIGNMENT_LEFT, -1,
						band.schrift_groesse()).x
				assert_float(text_b).override_failure_message(wo).is_less_equal(band.size.x - 32.0 + 0.5)
				assert_float(schrift.get_height(band.schrift_groesse())).override_failure_message(wo) \
						.is_less_equal(band.pillen_rechteck().size.y)
				assert_float(band.pillen_rechteck().size.y).is_less_equal(band.size.y)


func test_zu_langer_text_endet_mit_auslassung_und_pfeil() -> void:
	var band: Hinweisband = _band(&"speicher_voll", 320.0, 2000)
	assert_str(band.gezeigte_zeile()).starts_with("Speicher voll").ends_with("… ›")
	assert_str(band.band_text()).is_equal("Speicher voll · Exportieren")


func test_bei_100_prozent_steht_der_ganze_text_wie_bisher() -> void:
	var band: Hinweisband = _band(&"speicher_voll", 320.0, 1000)
	assert_str(band.gezeigte_zeile()).is_equal("Speicher voll · Exportieren ›")
	assert_float(band.pillen_rechteck().size.y).is_equal(32.0)
