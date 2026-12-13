## Prüft `schiffe_bedarf` und `bedarf_vorschau` (Liniennetz Story 021, AC-31, AC-32 Teil Bedarf,
## AC-82, TR-liniennetz-008). Die Umlaufquelle ist ein Fake mit den Werten der GDD.
extends GdUnitTestSuite

const R1_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/regeldaten_r1.json"
const KUESTENFRACHTER: int = 1
const HOCHSEEFRACHTER: int = 2


## Fake mit festen Umläufen je Hafenfolge und Klasse; zählt die Aufrufe.
class FakeQuelle extends UmlaufQuelle:
	var tabelle: Dictionary = {}
	var aufrufe: int = 0

	func umlauf_s(haefen: Array[int], bezugsklasse: int) -> int:
		aufrufe += 1
		haefen.append(99)  # Eine Änderung der Kopie darf den Aufrufer nicht erreichen.
		return tabelle.get([haefen.size() - 1, bezugsklasse], UmlaufQuelle.KEINE)


func _stufen() -> Taktstufen:
	var wurzel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R1_PFAD))
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(wurzel["liniennetz"])
	return Taktstufen.new(p.regeldaten)


func _bedarf(quelle: UmlaufQuelle = null) -> SchiffeBedarf:
	return SchiffeBedarf.new(_stufen(), quelle if quelle != null else FakeQuelle.new())


func _ints(werte: Array) -> Array[int]:
	var ergebnis: Array[int] = []
	for w: int in werte:
		ergebnis.append(w)
	return ergebnis


func test_ac31_bedarf_je_stufe() -> void:
	var faelle: Dictionary = {
		23340: [1, 1, 1, 2], 19000: [1, 1, 1, 1], 204840: [3, 5, 8, 10], 140000: [2, 4, 5, 7],
		233520: [3, 6, 9, 11], 166000: [2, 4, 6, 8], 614520: [8, 15, 22, 29],
	}
	var b: SchiffeBedarf = _bedarf()
	for umlauf: int in faelle:
		assert_array(b.schiffe_bedarf_je_stufe(umlauf)).override_failure_message("umlauf_s %d" % umlauf).is_equal(_ints(faelle[umlauf]))


func test_ac32_grenzen_des_aufrundens() -> void:
	assert_int(SchiffeBedarf.bedarf(0, 21600)).is_equal(1)
	assert_int(SchiffeBedarf.bedarf(21600, 21600)).is_equal(1)
	assert_int(SchiffeBedarf.bedarf(21601, 21600)).is_equal(2)


func test_ungueltige_eingaben_liefern_fehler() -> void:
	assert_int(SchiffeBedarf.bedarf(100, 0)).is_equal(SchiffeBedarf.KEINE)
	assert_int(SchiffeBedarf.bedarf(100, -5)).is_equal(SchiffeBedarf.KEINE)
	assert_int(SchiffeBedarf.bedarf(-1, 21600)).is_equal(SchiffeBedarf.KEINE)
	assert_array(_bedarf().schiffe_bedarf_je_stufe(-1)).is_empty()


func test_ac82_vorschau_kuestenfrachter() -> void:
	var q: FakeQuelle = FakeQuelle.new()
	q.tabelle = {[2, UmlaufQuelle.OHNE_KLASSE]: 204840}
	var haefen: Array[int] = [1, 2]
	var vorher: Array[int] = haefen.duplicate()
	var zustand: LiniennetzZustand = LiniennetzZustand.new()
	var linie: Linie = Linie.new(1, 1, haefen, 2)
	zustand.setzen(linie)
	var abbild_vorher: String = var_to_str([linie.takt_stufe, linie.haefen, zustand.anzahl()])
	var ergebnis: Array[int] = _bedarf(q).bedarf_vorschau(haefen)
	assert_array(ergebnis).is_equal(_ints([3, 5, 8, 10]))
	assert_int(q.aufrufe).is_equal(1)
	assert_array(haefen).is_equal(vorher)
	assert_str(var_to_str([linie.takt_stufe, linie.haefen, zustand.anzahl()])).is_equal(abbild_vorher)


func test_vorschau_reicht_die_bezugsklasse_durch() -> void:
	var q: FakeQuelle = FakeQuelle.new()
	q.tabelle = {[2, KUESTENFRACHTER]: 204840, [2, HOCHSEEFRACHTER]: 140000}
	var haefen: Array[int] = [1, 2]
	assert_array(_bedarf(q).bedarf_vorschau(haefen, HOCHSEEFRACHTER)).is_equal(_ints([2, 4, 5, 7]))


func test_vorschau_bei_quellenfehler_ist_leer() -> void:
	var q: FakeQuelle = FakeQuelle.new()
	var einzeln: Array[int] = [1]
	assert_array(_bedarf(q).bedarf_vorschau(einzeln)).is_empty()
