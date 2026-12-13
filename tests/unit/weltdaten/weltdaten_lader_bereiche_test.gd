## Prüft Lader Stufe 2: `bereich`, `kennung`, `verweis` (Weltdaten Story 009, GDD Regel 13, AC-15, AC-16).
extends GdUnitTestSuite

const _LISTEN: Array = [
	["regionen", &"region"], ["haefen", &"hafen"], ["distanzen", &"distanz"], ["schiffsklassen", &"schiffsklasse"],
]


func _laden(m: Dictionary) -> LadeBefund:
	var abschnitt: Dictionary = AbdruckHelfer.mit_abdruck(m)
	abschnitt.erase("regeldaten_version")
	return RegeldatenLader.new().laden(JSON.stringify({"regeldaten_version": "1", "welt": abschnitt}), "", "", "")


func _setze(m: Dictionary, liste: String, index: int, feld: String, wert: String) -> void:
	((m[liste] as Array)[index] as Dictionary)[feld] = wert


func _art(befund: LadeBefund) -> StringName:
	assert_object(befund.regeln).is_null()
	assert_object(befund.verstoss_a).is_not_null()
	return befund.verstoss_a.art


# AC 1: jedes Zahlenfeld mit Bereich im Schema, Grenzen gültig, Grenze +-1 ungültig, kein Klemmen.
func test_jede_grenze_jedes_zahlenfelds() -> void:
	var geprueft: int = 0
	for paar: Array in _LISTEN:
		var felder: Dictionary = WeltSchema.EINTRAEGE[paar[1]]
		for name: StringName in felder.keys():
			var def: Dictionary = felder[name] as Dictionary
			if not def.has(WeltSchema.MIN):
				continue
			var lo: int = def[WeltSchema.MIN]
			var hi: int = def[WeltSchema.MAX]
			for gueltig: int in [lo, hi]:
				var m: Dictionary = WeltMini.daten()
				_setze(m, paar[0], 0, String(name), str(gueltig))
				assert_object(_laden(m).verstoss_a).is_null()
			for ungueltig: int in [lo - 1, hi + 1]:
				var m: Dictionary = WeltMini.daten()
				_setze(m, paar[0], 0, String(name), str(ungueltig))
				var befund: LadeBefund = _laden(m)
				assert_that(_art(befund)).is_equal(&"bereich")
				assert_that(befund.verstoss_a.feld).is_equal(name)
				assert_that(befund.verstoss_a.abschnitt).is_equal(&"welt")
				assert_str(befund.verstoss_a.kennung).is_equal("")
				assert_int(befund.verstoss_a.stufe).is_equal(2)
			geprueft += 1
	assert_int(geprueft).is_equal(4)


func test_geschwindigkeit_0_und_start_kais_0_sind_bereich() -> void:
	var m: Dictionary = WeltMini.daten()
	_setze(m, "schiffsklassen", 0, "geschwindigkeit", "0")
	assert_that(_art(_laden(m))).is_equal(&"bereich")
	m = WeltMini.daten()
	_setze(m, "haefen", 0, "start_kais", "0")
	assert_that(_art(_laden(m))).is_equal(&"bereich")


func test_ueberlauf_int64_ist_bereich() -> void:
	var m: Dictionary = WeltMini.daten()
	_setze(m, "haefen", 0, "region_id", "9223372036854775808")
	assert_that(_art(_laden(m))).is_equal(&"bereich")


# Überlauf in jedem Zahlenfeld: positiv, negativ, Geld, Kennung, Verweis, Version.
func test_ueberlauf_in_jeder_feldart_ist_bereich() -> void:
	var faelle: Array = [
		["regionen", 0, "id", "9223372036854775808"],
		["haefen", 0, "region_id", "-9223372036854775809"],
		["distanzen", 0, "hafen_a", "9223372036854775808"],
		["distanzen", 0, "distanz", "99999999999999999999"],
		["schiffsklassen", 0, "kaufpreis", "9223372036854775808"],
		["schiffsklassen", 0, "betriebskosten_tag", "-9223372036854775809"],
	]
	for f: Array in faelle:
		var m: Dictionary = WeltMini.daten()
		_setze(m, f[0], f[1], f[2], f[3])
		var befund: LadeBefund = _laden(m)
		assert_that(_art(befund)).override_failure_message(str(f)).is_equal(&"bereich")
		assert_that(befund.verstoss_a.feld).is_equal(StringName(f[2]))


# Der int64-Rand selbst ist kein Überlauf: für ein Geldfeld gültig (kein Bereich im Schema).
func test_int64_rand_im_geldfeld_ist_gueltig() -> void:
	for rand: String in ["9223372036854775807", "-9223372036854775808"]:
		var m: Dictionary = WeltMini.daten()
		_setze(m, "schiffsklassen", 0, "kaufpreis", rand)
		assert_object(_laden(m).verstoss_a).is_null()


func test_ueberlauf_der_version_ist_bereich() -> void:
	var abschnitt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	abschnitt.erase("regeldaten_version")
	var roh: String = JSON.stringify({"regeldaten_version": "9223372036854775808", "welt": abschnitt})
	var befund: LadeBefund = RegeldatenLader.new().laden(roh, "", "", "")
	assert_that(_art(befund)).is_equal(&"bereich")
	assert_that(befund.verstoss_a.feld).is_equal(&"regeldaten_version")


# AC 2
func test_negative_kennung_ist_kennung() -> void:
	var m: Dictionary = WeltMini.daten()
	_setze(m, "schiffsklassen", 0, "id", "-1")
	assert_that(_art(_laden(m))).is_equal(&"kennung")


func test_kennung_0_ist_kennung() -> void:
	var m: Dictionary = WeltMini.daten()
	_setze(m, "regionen", 0, "id", "0")
	var befund: LadeBefund = _laden(m)
	assert_that(_art(befund)).is_equal(&"kennung")
	assert_that(befund.verstoss_a.feld).is_equal(&"id")


func test_doppelte_kennung_ist_kennung() -> void:
	var m: Dictionary = WeltMini.daten()
	_setze(m, "haefen", 1, "id", "1")
	var befund: LadeBefund = _laden(m)
	assert_that(_art(befund)).is_equal(&"kennung")
	assert_str(befund.verstoss_a.kennung).is_equal("1")


func test_region_id_ohne_region_ist_verweis() -> void:
	var m: Dictionary = WeltMini.daten()
	_setze(m, "haefen", 2, "region_id", "9")
	var befund: LadeBefund = _laden(m)
	assert_that(_art(befund)).is_equal(&"verweis")
	assert_that(befund.verstoss_a.feld).is_equal(&"region_id")
	assert_str(befund.verstoss_a.kennung).is_equal("3")


func test_hafen_a_ohne_hafen_ist_verweis() -> void:
	var m: Dictionary = WeltMini.daten()
	_setze(m, "distanzen", 0, "hafen_a", "9")
	var befund: LadeBefund = _laden(m)
	assert_that(_art(befund)).is_equal(&"verweis")
	assert_that(befund.verstoss_a.feld).is_equal(&"hafen_a")
	assert_str(befund.verstoss_a.kennung).is_equal("9:2")


func test_hafen_b_ohne_hafen_ist_verweis() -> void:
	var m: Dictionary = WeltMini.daten()
	_setze(m, "distanzen", 0, "hafen_b", "9")
	assert_that(_laden(m).verstoss_a.feld).is_equal(&"hafen_b")


# AC 3: bereich vor kennung vor verweis
func test_bereich_geht_vor_kennung() -> void:
	var m: Dictionary = WeltMini.daten()
	_setze(m, "regionen", 0, "id", "0")
	_setze(m, "haefen", 0, "start_kais", "5")
	assert_that(_art(_laden(m))).is_equal(&"bereich")


func test_kennung_geht_vor_verweis() -> void:
	var m: Dictionary = WeltMini.daten()
	_setze(m, "haefen", 0, "region_id", "9")
	_setze(m, "schiffsklassen", 1, "id", "1")
	assert_that(_art(_laden(m))).is_equal(&"kennung")
