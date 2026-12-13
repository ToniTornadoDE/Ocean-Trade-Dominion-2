## Prüft Zustandsklasse der Linie und tiefe Kopie (Liniennetz Story 003, ADR-0005 §2, TR-liniennetz-001;
## GDD AC-3, AC-6 Teil Zustand).
extends GdUnitTestSuite

const FELDER_REIHENFOLGE: Array[String] = [
	"quelle", "besitzer", "haefen", "takt_stufe", "takt_seit", "status", "hin", "zurueck", "zaehler_abfahrt",
]


func _linie(quelle: int, folge: Array[int]) -> Linie:
	return Linie.new(quelle, 1, folge, 2)


func _ids(werte: Array) -> Array[int]:
	var ergebnis: Array[int] = []
	for w: int in werte:
		ergebnis.append(w)
	return ergebnis


## Bildet den gesamten Zustand einer Linie als flache Textfolge ab (Vergleich "bytegleich").
func _abbild(linie: Linie) -> String:
	var teile: Array = [
		linie.quelle, linie.besitzer, linie.haefen, linie.takt_stufe, linie.takt_seit, linie.status,
		linie.zaehler_abfahrt,
	]
	for r: int in [Linie.Richtung.HIN, Linie.Richtung.ZURUECK]:
		var rz: RichtungZustand = linie.richtung(r)
		teile.append([rz.letzte_abfahrt, rz.letzte_gefahren, rz.abstaende])
	return var_to_str(teile)


func _gefuellt() -> Linie:
	var linie: Linie = _linie(8388608, _ids([1, 2, 3]))
	linie.hin.letzte_abfahrt = 100
	linie.hin.letzte_gefahren = 90
	linie.hin.abstaende.append(600)
	linie.hin.abstaende.append(610)
	linie.zurueck.letzte_abfahrt = 200
	linie.zurueck.letzte_gefahren = 190
	linie.zurueck.abstaende.append(620)
	linie.zaehler_abfahrt = 7
	linie.takt_seit = 50
	return linie


# AC-3: Folge [1, 2, 3] hin, Rückfolge [3, 2, 1], Wendehäfen 1 und 3.
func test_ac3_haefen_je_richtung_und_wendehaefen() -> void:
	var linie: Linie = _linie(1, _ids([1, 2, 3]))
	assert_array(linie.haefen_in_richtung(Linie.Richtung.HIN)).is_equal([1, 2, 3])
	assert_array(linie.haefen_in_richtung(Linie.Richtung.ZURUECK)).is_equal([3, 2, 1])
	assert_int(linie.wendehafen_erster()).is_equal(1)
	assert_int(linie.wendehafen_letzter()).is_equal(3)


# AC-3: Folgen mit 2 und mit 4 Häfen sind darstellbar.
func test_ac3_folgen_mit_2_und_4_haefen() -> void:
	var zwei: Linie = _linie(1, _ids([5, 9]))
	assert_array(zwei.haefen_in_richtung(Linie.Richtung.ZURUECK)).is_equal([9, 5])
	assert_int(zwei.wendehafen_erster()).is_equal(5)
	assert_int(zwei.wendehafen_letzter()).is_equal(9)
	var vier: Linie = _linie(2, _ids([4, 2, 7, 1]))
	assert_array(vier.haefen_in_richtung(Linie.Richtung.HIN)).is_equal([4, 2, 7, 1])
	assert_array(vier.haefen_in_richtung(Linie.Richtung.ZURUECK)).is_equal([1, 7, 2, 4])


# Die Rückrichtung wird abgeleitet, die Eingabeliste nicht übernommen.
func test_haefen_sind_eigene_kopie_der_eingabe() -> void:
	var folge: Array[int] = _ids([1, 2, 3])
	var linie: Linie = _linie(1, folge)
	folge.append(99)
	assert_array(linie.haefen).is_equal([1, 2, 3])


# AC-6 (Teil Zustand): Stufe und Status ändern, kopieren: haefen unverändert, Liste der Kopie eigenes Objekt.
func test_ac6_stufe_status_aendern_haefen_bleiben() -> void:
	var linie: Linie = _linie(1, _ids([1, 2, 3]))
	linie.takt_stufe = 4
	linie.status = Linie.Status.AUFGELOEST
	var kopie: Linie = linie.kopieren()
	assert_array(kopie.haefen).is_equal([1, 2, 3])
	assert_array(linie.haefen).is_equal([1, 2, 3])
	assert_bool(is_same(kopie.haefen, linie.haefen)).is_false()
	assert_int(kopie.takt_stufe).is_equal(4)
	assert_int(kopie.status).is_equal(Linie.Status.AUFGELOEST)


# Original bleibt bytegleich, wenn die Kopie verändert wird.
func test_kopie_veraendern_laesst_original_bytegleich() -> void:
	var linie: Linie = _gefuellt()
	var vorher: String = _abbild(linie)
	var kopie: Linie = linie.kopieren()
	assert_str(_abbild(kopie)).is_equal(vorher)
	kopie.takt_stufe = 9
	kopie.takt_seit = 999
	kopie.status = Linie.Status.AUFGELOEST
	kopie.zaehler_abfahrt = 42
	kopie.hin.letzte_abfahrt = 1
	kopie.hin.letzte_gefahren = 2
	kopie.hin.abstaende.append(1)
	kopie.hin.abstaende[0] = 5
	kopie.zurueck.abstaende.clear()
	kopie.haefen.append(77)
	assert_str(_abbild(linie)).is_equal(vorher)
	assert_bool(is_same(kopie.hin, linie.hin)).is_false()
	assert_bool(is_same(kopie.zurueck.abstaende, linie.zurueck.abstaende)).is_false()


# Neu angelegt: takt_seit, letzte_abfahrt, letzte_gefahren = KEINE (-1), abstaende leer.
func test_neue_linie_startwerte() -> void:
	var linie: Linie = _linie(1, _ids([1, 2]))
	assert_int(Linie.KEINE).is_equal(-1)
	assert_int(linie.takt_seit).is_equal(Linie.KEINE)
	assert_int(linie.status).is_equal(Linie.Status.AKTIV)
	assert_int(linie.zaehler_abfahrt).is_equal(0)
	for r: int in [Linie.Richtung.HIN, Linie.Richtung.ZURUECK]:
		var rz: RichtungZustand = linie.richtung(r)
		assert_int(rz.letzte_abfahrt).is_equal(Linie.KEINE)
		assert_int(rz.letzte_gefahren).is_equal(Linie.KEINE)
		assert_array(rz.abstaende).is_empty()


# Keine Felder für Eingriffs-ID oder Tags; Feldliste in der Reihenfolge von Regel 1.
func test_feldliste_ohne_eingriff_und_tags() -> void:
	var felder: Array[String] = _felder(Linie)
	assert_array(felder).is_equal(FELDER_REIHENFOLGE)
	for klasse: GDScript in [Linie, RichtungZustand, LiniennetzZustand]:
		for name: String in _felder(klasse):
			var klein: String = name.to_lower()
			assert_bool(klein.contains("eingriff")).is_false()
			assert_bool(klein.contains("tag")).is_false()
	assert_array(_felder(RichtungZustand)).is_equal(["letzte_abfahrt", "letzte_gefahren", "abstaende"])


func _felder(klasse: GDScript) -> Array[String]:
	var ergebnis: Array[String] = []
	for p: Dictionary in klasse.get_script_property_list():
		var name: String = p["name"]
		if (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and not name.begins_with("_"):
			ergebnis.append(name)
	return ergebnis


# Container: Reihenfolge aufsteigend nach quelle, unabhängig von der Einfügereihenfolge.
func test_container_aufsteigend_nach_quelle() -> void:
	var netz: LiniennetzZustand = LiniennetzZustand.new()
	netz.setzen(_linie(30, _ids([1, 2])))
	netz.setzen(_linie(10, _ids([1, 3])))
	netz.setzen(_linie(20, _ids([2, 3])))
	assert_array(netz.quellen()).is_equal([10, 20, 30])
	var gelesen: Array[int] = []
	for l: Linie in netz.linien():
		gelesen.append(l.quelle)
	assert_array(gelesen).is_equal([10, 20, 30])
	assert_int(netz.anzahl()).is_equal(3)
	assert_bool(netz.hat(20)).is_true()
	assert_bool(netz.hat(21)).is_false()
	assert_object(netz.linie(21)).is_null()
	assert_int(netz.linie(20).quelle).is_equal(20)


# Container-Kopie ist tief und unabhängig.
func test_container_kopie_ist_unabhaengig() -> void:
	var netz: LiniennetzZustand = LiniennetzZustand.new()
	netz.setzen(_gefuellt())
	netz.setzen(_linie(5, _ids([1, 2])))
	var vorher: Array[String] = []
	for l: Linie in netz.linien():
		vorher.append(_abbild(l))
	var kopie: LiniennetzZustand = netz.kopieren()
	for l: Linie in kopie.linien():
		l.takt_stufe = 99
		l.hin.abstaende.append(1)
	kopie.setzen(_linie(1, _ids([8, 9])))
	var nachher: Array[String] = []
	for l: Linie in netz.linien():
		nachher.append(_abbild(l))
	assert_array(nachher).is_equal(vorher)
	assert_int(netz.anzahl()).is_equal(2)
	assert_int(kopie.anzahl()).is_equal(3)
	assert_array(kopie.quellen()).is_equal([1, 5, 8388608])
