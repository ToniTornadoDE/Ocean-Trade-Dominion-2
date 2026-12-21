## Lesefunktion `Wirtschaft.besitzer_aus_abschnitt` (KI Story ki/017, ADR-0002 §8): die Besitzer der Konten eines Abschnitts
## `wirtschaft`, ohne ein System zu bauen oder zu verändern. Unlesbar heißt `null`, nie "keine Besitzer".
extends GdUnitTestSuite


func _wirtschaft(besitzer: Array[int]) -> Wirtschaft:
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), WeltdatenW1.new(),
			SrLesesichtDouble.new(), besitzer)
	w.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	return w


func _werte(w: Wirtschaft) -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	w.abschnitt_schreiben(schreiber)
	return schreiber.werte().duplicate(true)


func test_zwei_konten_geben_beide_besitzer_aufsteigend() -> void:
	var werte: Array = _werte(_wirtschaft([2, 1] as Array[int]))

	assert_array(Wirtschaft.besitzer_aus_abschnitt(werte) as Array).is_equal([1, 2])


func test_abschnitt_ohne_konto_2_gibt_nur_besitzer_1_gegenlauf_zu_zwei_konten() -> void:
	var nur_eins: Array = _werte(_wirtschaft([1] as Array[int]))

	assert_array(Wirtschaft.besitzer_aus_abschnitt(nur_eins) as Array).is_equal([1])
	assert_array(Wirtschaft.besitzer_aus_abschnitt(_werte(_wirtschaft([] as Array[int]))) as Array).is_empty()


func test_unlesbarer_abschnitt_gibt_null() -> void:
	var werte: Array = _werte(_wirtschaft([1, 2] as Array[int]))
	var zu_lang: Array = werte.duplicate(true)
	zu_lang.append(5)
	var zu_kurz: Array = werte.slice(0, werte.size() - 1)

	assert_object(Wirtschaft.besitzer_aus_abschnitt(zu_lang)).is_null()
	assert_object(Wirtschaft.besitzer_aus_abschnitt(zu_kurz)).is_null()
	assert_object(Wirtschaft.besitzer_aus_abschnitt([] as Array)).is_null()
	assert_object(Wirtschaft.besitzer_aus_abschnitt(werte, Wirtschaft.VERSION + 1)).is_null()
	# Gegenlauf: der unveränderte Abschnitt ist lesbar.
	assert_object(Wirtschaft.besitzer_aus_abschnitt(werte)).is_not_null()


func test_lesen_aendert_die_werte_nicht() -> void:
	var werte: Array = _werte(_wirtschaft([1, 2] as Array[int]))
	var vorher: Array = werte.duplicate(true)

	Wirtschaft.besitzer_aus_abschnitt(werte)

	assert_array(werte).is_equal(vorher)
