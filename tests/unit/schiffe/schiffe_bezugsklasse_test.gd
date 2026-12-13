## Prüft die Bezugsklasse einer Linie (Schiffe und Reisen Story 003, AC-6 und Regel 4).
## Klassen der Mini-Welt: 1 = klein, geschwindigkeit 1200 (K); 2 = groß, 1800 (H).
## Der Test der Werte `umlauf_s` 204840 und 140000 hängt an Story 035 (Umlaufquelle) und steht aus.
extends GdUnitTestSuite

const K: int = 1
const H: int = 2


func _welt() -> WeltLeser:
	return WeltLeser.aus_abschnitt(WeltMini.daten_verwuerfelt())


func _zahlen(k: int, h: int) -> Dictionary[int, int]:
	var z: Dictionary[int, int] = {}
	if k > 0:
		z[K] = k
	if h > 0:
		z[H] = h
	return z


func _kennung(klasse: StringName) -> int:
	return K if klasse == &"klein" else H


func test_ac6_zwei_k_ein_h_ist_k() -> void:
	assert_int(Bezugsklasse.bestimmen(_welt(), _zahlen(2, 1))).is_equal(K)


func test_ac6_ein_k_zwei_h_ist_h() -> void:
	assert_int(Bezugsklasse.bestimmen(_welt(), _zahlen(1, 2))).is_equal(H)


func test_ac6_gleichstand_nimmt_kleinere_geschwindigkeit() -> void:
	assert_int(Bezugsklasse.bestimmen(_welt(), _zahlen(1, 1))).is_equal(K)


func test_ac6_ohne_schiffe_ist_k() -> void:
	assert_int(Bezugsklasse.bestimmen(_welt(), _zahlen(0, 0))).is_equal(K)


func test_ac6_unbekannte_linie_leere_zaehlung_ist_k() -> void:
	var zahlen: Dictionary[int, int] = Bezugsklasse.zaehlen([], 99, _kennung)
	assert_int(Bezugsklasse.bestimmen(_welt(), zahlen)).is_equal(K)


func test_kuestenfrachter_nach_geschwindigkeit_nicht_nach_kennung() -> void:
	# Kennungen vertauscht: die langsame Klasse trägt Kennung 2.
	var abschnitt: Dictionary = WeltMini.daten()
	var klassen: Array = abschnitt["schiffsklassen"]
	(klassen[0] as Dictionary)["geschwindigkeit"] = "1800"
	(klassen[1] as Dictionary)["geschwindigkeit"] = "1200"
	var welt: WeltLeser = WeltLeser.aus_abschnitt(abschnitt)
	assert_int(Bezugsklasse.bestimmen(welt, _zahlen(0, 0))).is_equal(H)


func test_ausscheidende_schiffe_zaehlen_nicht() -> void:
	var schiffe: Array[Schiff] = []
	for i: int in 3:
		var s: Schiff = Schiff.new(i + 1, 1, &"klein")
		s.linie = 7
		s.ausscheidend = (i > 0)  # nur ein K zählt
		schiffe.append(s)
	for i: int in 2:
		var h: Schiff = Schiff.new(10 + i, 1, &"gross")
		h.linie = 7
		schiffe.append(h)
	var zahlen: Dictionary[int, int] = Bezugsklasse.zaehlen(schiffe, 7, _kennung)
	assert_int(zahlen.get(K, 0)).is_equal(1)
	assert_int(zahlen.get(H, 0)).is_equal(2)
	assert_int(Bezugsklasse.bestimmen(_welt(), zahlen)).is_equal(H)


func test_zaehlen_ignoriert_andere_linien() -> void:
	var s: Schiff = Schiff.new(1, 1, &"klein")
	s.linie = 8
	var schiffe: Array[Schiff] = [s]
	assert_bool(Bezugsklasse.zaehlen(schiffe, 7, _kennung).is_empty()).is_true()


func test_ohne_klassen_keine() -> void:
	var abschnitt: Dictionary = WeltMini.daten()
	abschnitt["schiffsklassen"] = []
	var welt: WeltLeser = WeltLeser.aus_abschnitt(abschnitt)
	assert_int(Bezugsklasse.bestimmen(welt, _zahlen(1, 1))).is_equal(Bezugsklasse.KEINE)
