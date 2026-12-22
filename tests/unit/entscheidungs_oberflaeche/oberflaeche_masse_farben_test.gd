## Farben und Griffmaße des Sheets in [OberflaecheMasse] (EO Story 023, Befund Web: Sheet deckend, Griff; UX `brennpunkt.md`
## Sheet: Petrol-Hoch, Radius 12 oben, Griff 36 × 5 dp Knochen-Zwei).
extends GdUnitTestSuite

const Fx := preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")


func test_oberflaeche_masse_farben_startwerte_liefert_deckende_farben() -> void:
	# Act
	var m: OberflaecheMasse = Fx.masse()
	# Assert
	assert_object(m).is_not_null()
	assert_str(m.sheet_grund.to_html(false)).is_equal(String(Fx.STARTWERTE["farben"]["sheet_grund"]).trim_prefix("#").to_lower())
	assert_str(m.griff_farbe.to_html(false)).is_equal(String(Fx.STARTWERTE["farben"]["griff"]).trim_prefix("#").to_lower())
	assert_float(m.sheet_grund.a).is_equal(1.0)
	assert_float(m.griff_b).is_equal(float(Fx.STARTWERTE["griff_b"]))
	assert_float(m.griff_dicke).is_equal(float(Fx.STARTWERTE["griff_dicke"]))
	assert_float(m.sheet_radius).is_equal(float(Fx.STARTWERTE["sheet_radius"]))


func test_oberflaeche_masse_farben_ohne_farben_liefert_null() -> void:
	var d: Dictionary = Fx.STARTWERTE.duplicate(true)
	d.erase("farben")
	assert_object(OberflaecheMasse.aus_text(JSON.stringify(d))).is_null()


func test_oberflaeche_masse_farben_ungueltige_farbe_liefert_null() -> void:
	assert_object(_mit_farbe("sheet_grund", "kein hex")).is_null()


func test_oberflaeche_masse_farben_durchsichtige_flaeche_liefert_null() -> void:
	assert_object(_mit_farbe("sheet_grund", "#184C5880")).is_null()


func test_oberflaeche_masse_farben_griff_ohne_breite_liefert_null() -> void:
	assert_object(Fx.masse({"griff_b": 0})).is_null()


# Maße mit nur einer abweichenden Farbe; alle anderen Farben bleiben gültig.
func _mit_farbe(name: String, hex: String) -> OberflaecheMasse:
	var farben: Dictionary = (Fx.STARTWERTE["farben"] as Dictionary).duplicate()
	farben[name] = hex
	return Fx.masse({"farben": farben})
