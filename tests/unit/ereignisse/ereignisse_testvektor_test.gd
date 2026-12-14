## Prüft AC-7 von Ereignisse (Story 012): `FN-Welt12`, `EV-R0` und der echte `Zufall.zufall_wert` mit dem festen
## Welt-Seed der Fixture `sz_seed.json`; die Planungen k = 0, 1 und 2 stimmen mit dem Testvektor überein. Der Vektor
## stammt aus der Spike-Referenz (`referenz.py`), siehe `testvektor_k0_k2.json` und `testvektor_erzeugen.py`.
extends GdUnitTestSuite

const VEKTOR_PFAD: String = "res://tests/fixtures/ereignisse/testvektor_k0_k2.json"
const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const SEED_PFAD: String = "res://tests/fixtures/simulationskern/sz_seed.json"
const HAEFEN_ZAHL: int = 12


## Zeichnet jeden Aufruf der echten Zufallsquelle auf: `(quelle, art, index) -> w`.
class Aufzeichner:
	extends RefCounted
	var welt_seed: int = 0
	var werte: Array[int] = []
	var indizes: Array[int] = []

	func zufall(quelle: int, art: int, index: int) -> int:
		var w: int = Zufall.zufall_wert(welt_seed, quelle, art, index)
		werte.append(w)
		indizes.append(index)
		return w


func _vektor() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(VEKTOR_PFAD))
	assert_bool(d is Dictionary).is_true()
	return d as Dictionary


func _regeln() -> EreignisRegeln:
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EV_R0_PFAD)) as Dictionary
	var welt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	welt.erase("regeldaten_version")
	var b: Dictionary = {"regeldaten_version": "1", "welt": welt, "ereignisse": AbdruckHelfer.mit_abdruck(ev)}
	var befund: LadeBefund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.ereignis_regeln


func _haefen() -> Array[int]:
	var h: Array[int] = []
	for i: int in range(1, HAEFEN_ZAHL + 1):
		h.append(i)
	return h


# Der Seed des Vektors ist der feste Welt-Seed der Fixture des Simulationskerns.
func test_seed_ist_der_feste_welt_seed() -> void:
	var seed_datei: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SEED_PFAD)) as Dictionary
	assert_int(_vektor()["welt_seed"].to_int()).is_equal((seed_datei["welt_seed"] as String).to_int())


# Die Regeldatei des Spiels vergibt die Art-ID des Vektors.
func test_art_id_stimmt_mit_dem_vektor() -> void:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	assert_int(befund.ereignis_regeln.art_id(Ereignisse.EREIGNIS_PLANEN)).is_equal(_vektor()["art"].to_int())


# AC-7: 15 w-Werte (Indizes 8k + i) und je Planung Hafen, Anlass, Faktor, Dauer und Abstand.
func test_ac7_planungen_k0_bis_k2_stimmen_mit_dem_testvektor() -> void:
	var v: Dictionary = _vektor()
	var zeilen: Array = v["planungen"] as Array
	assert_int(zeilen.size()).is_equal(3)
	var z: EreignisseZustand = EreignisseZustand.new()
	z.quelle = v["quelle_w"].to_int()
	var regeln: EreignisRegeln = _regeln()
	var art: int = v["art"].to_int()
	var rec: Aufzeichner = Aufzeichner.new()
	rec.welt_seed = v["welt_seed"].to_int()
	var jetzt: int = v["start_s"].to_int()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	for zeile: Dictionary in zeilen:
		var k: int = (zeile["k"] as String).to_int()
		assert_int(z.k).is_equal(k)
		rec.werte.clear()
		rec.indizes.clear()
		EreignisPlanung.planen(z, regeln, _haefen(), jetzt, art, rec.zufall, fehler)
		var erwartet_w: Array[int] = []
		var erwartete_indizes: Array[int] = []
		for i: int in 5:
			erwartet_w.append((zeile["w"] as Array)[i].to_int())
			erwartete_indizes.append(8 * k + i)
		assert_array(rec.werte).is_equal(erwartet_w)
		assert_array(rec.indizes).is_equal(erwartete_indizes)
		var e: EreignisEintrag = z.eintrag(k)
		assert_object(e).is_not_null()
		assert_int(e.hafen).is_equal((zeile["hafen"] as String).to_int())
		assert_that(e.anlass).is_equal(StringName(zeile["anlass"] as String))
		assert_int(e.faktor).is_equal((zeile["faktor_pm"] as String).to_int())
		assert_int(e.dauer).is_equal((zeile["dauer_s"] as String).to_int())
		var abstand: int = (zeile["abstand_s"] as String).to_int()
		assert_int(z.naechste_planung - jetzt).is_equal(abstand)
		jetzt = z.naechste_planung
	assert_int(fehler.wert).is_equal(0)
	assert_int(z.k).is_equal(3)
