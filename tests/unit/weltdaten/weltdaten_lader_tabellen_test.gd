## Prüft Lader Stufe 2: `region_ohne_hafen`, `distanz_tabelle`, feste Prüfreihenfolge und Sortierung
## (Weltdaten Story 010, GDD Regeln 5, 8, 13, AC-13, AC-17).
extends GdUnitTestSuite

## Reihenfolge der Arten aus Regel 13.
const _REIHENFOLGE: Array[StringName] = [
	&"abdruck", &"tabelle_leer", &"feld_fehlt", &"nicht_ganzzahlig", &"bereich", &"kennung", &"verweis",
	&"region_ohne_hafen", &"distanz_tabelle",
]


func _laden(m: Dictionary, abdruck_gueltig: bool = true) -> LadeBefund:
	var abschnitt: Dictionary = AbdruckHelfer.mit_abdruck(m) if abdruck_gueltig else m.duplicate(true)
	abschnitt.erase("regeldaten_version")
	return RegeldatenLader.new().laden(JSON.stringify({"regeldaten_version": "1", "welt": abschnitt}), "", "", "")


func _art(befund: LadeBefund) -> StringName:
	assert_object(befund.regeln).is_null()
	assert_object(befund.verstoss_a).is_not_null()
	return befund.verstoss_a.art


# Baut `M` mit den Verstößen ab Index `ab` der Reihenfolge (Index 0 = abdruck, 1 = tabelle_leer ...).
# Verstöße vor `ab` sind behoben.
func _katalog(ab: int) -> Dictionary:
	var m: Dictionary = WeltMini.daten()
	var haefen: Array = m["haefen"] as Array
	if ab <= 1:
		m["schiffsklassen"] = []
	if ab <= 2:
		(haefen[0] as Dictionary).erase("start_kais")
	if ab <= 3:
		(haefen[1] as Dictionary)["start_kais"] = "1.5"
	if ab <= 4:
		(haefen[2] as Dictionary)["start_kais"] = "9"
	if ab <= 5:
		((m["regionen"] as Array)[1] as Dictionary)["id"] = "1"
	if ab <= 7:
		(haefen[2] as Dictionary)["region_id"] = "1"
		(haefen[3] as Dictionary)["region_id"] = "1"
	if ab <= 6:
		(haefen[3] as Dictionary)["region_id"] = "7"
	if ab <= 8:
		(m["distanzen"] as Array).remove_at(5)
	return m


# AC 2: je ein Verstoß jeder der acht Arten (plus Abdruck), jeweils die erste Art, wenn die vorherigen behoben sind.
func test_reihenfolge_der_arten() -> void:
	for i: int in _REIHENFOLGE.size():
		var befund: LadeBefund = _laden(_katalog(i), i > 0)
		assert_that(_art(befund)).override_failure_message("Stufe %d" % i).is_equal(_REIHENFOLGE[i])
	var ok: LadeBefund = _laden(_katalog(_REIHENFOLGE.size()))
	assert_object(ok.verstoss_a).is_null()
	assert_object(ok.regeln).is_not_null()


# AC 1: Region ohne Hafen.
func test_region_ohne_hafen() -> void:
	var m: Dictionary = WeltMini.daten()
	for i: int in [2, 3]:
		((m["haefen"] as Array)[i] as Dictionary)["region_id"] = "1"
	var befund: LadeBefund = _laden(m)
	assert_that(_art(befund)).is_equal(&"region_ohne_hafen")
	assert_that(befund.verstoss_a.kennung).is_equal("2")
	assert_that(befund.verstoss_a.abschnitt).is_equal(&"welt")
	assert_int(befund.verstoss_a.stufe).is_equal(2)


# AC 1: fehlende Zeile, doppelte Zeile, hafen_a >= hafen_b.
func test_fehlende_distanzzeile() -> void:
	var m: Dictionary = WeltMini.daten()
	(m["distanzen"] as Array).remove_at(1)
	var befund: LadeBefund = _laden(m)
	assert_that(_art(befund)).is_equal(&"distanz_tabelle")
	assert_that(befund.verstoss_a.kennung).is_equal("1:3")


func test_doppelte_distanzzeile() -> void:
	var m: Dictionary = WeltMini.daten()
	(m["distanzen"] as Array)[5] = ((m["distanzen"] as Array)[0] as Dictionary).duplicate()
	var befund: LadeBefund = _laden(m)
	assert_that(_art(befund)).is_equal(&"distanz_tabelle")
	assert_that(befund.verstoss_a.kennung).is_equal("1:2")


func test_hafen_a_nicht_kleiner_hafen_b() -> void:
	for paar: Array in [["2", "1"], ["2", "2"]]:
		var m: Dictionary = WeltMini.daten()
		var zeile: Dictionary = (m["distanzen"] as Array)[0] as Dictionary
		zeile["hafen_a"] = paar[0]
		zeile["hafen_b"] = paar[1]
		assert_that(_art(_laden(m))).override_failure_message(str(paar)).is_equal(&"distanz_tabelle")


# AC 1: leere Distanztabelle.
func test_leere_distanztabelle_ist_tabelle_leer() -> void:
	var m: Dictionary = WeltMini.daten()
	m["distanzen"] = []
	assert_that(_art(_laden(m))).is_equal(&"tabelle_leer")


# AC 3: verwürfelte Reihenfolge ändert weder Ergebnis, Durchlauf noch Abdruck.
func test_verwuerfelte_reihenfolge_laedt_sortiert() -> void:
	var befund: LadeBefund = _laden(WeltMini.daten_verwuerfelt())
	assert_object(befund.verstoss_a).is_null()
	var welt: WeltLeser = befund.regeln.welt
	assert_array(Array(welt.regionen())).is_equal([1, 2])
	assert_array(Array(welt.haefen())).is_equal([1, 2, 3, 4])
	assert_array(Array(welt.klassen())).is_equal([1, 2])
	assert_array(welt.distanz_paare()).is_equal([
		Vector2i(1, 2), Vector2i(1, 3), Vector2i(1, 4), Vector2i(2, 3), Vector2i(2, 4), Vector2i(3, 4),
	])
	assert_str(Abdruck.rechnen(WeltMini.daten_verwuerfelt())).is_equal(Abdruck.rechnen(WeltMini.daten()))


# Ein Verstoß ergibt nie ein Teilobjekt.
func test_verstoss_liefert_keine_regeln() -> void:
	var m: Dictionary = WeltMini.daten()
	(m["distanzen"] as Array).remove_at(0)
	assert_object(_laden(m).regeln).is_null()
