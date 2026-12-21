## Prüft die Gruppe Nachweis-Schließzeiten der Klasse B im Lader (Story nachweis/001, TR-nachweis-014; ADR-0013 Entscheidungen 1
## bis 3, V1 und V2; ADR-0004 Abschnitt 5): Stufe 4 in den Vorgaben, Stufe 5 mit Rückfall je Gruppe und das unveränderliche
## Wertobjekt. Ohne Datei-I/O: Regeldaten aus [RegeldatenVarianten], Klasse-B-Texte als Dictionaries im Test. Die echten Dateien und
## die Scans (AC-1, AC-5, AC-6) prüft `tests/integration/weltdaten/weltdaten_nachweis_schliesszeiten_daten_test.gd`.
extends GdUnitTestSuite

const HALTEN: String = "schliessen_halten_ms"
const MAXIMUM: String = "schliessen_max_ms"
## Klasse-B-Werte, die in allen Gruppen gültig sind (Start-Werte der Datei).
const GUELTIG: Dictionary = {
	"brennpunkt_max": "3", "massnahmen_je_brennpunkt": "3", "frachtberg_pm": "1500", "leer_schwelle_pm": "250",
	"leer_min_schiffe": "2", "name_max": "24",
	"horizont_s": "172800", "messpunkte_s": ["3600", "14400", "43200", "86400", "172800"],
	"messpunkte_lohnt": ["a", "b", "c", "d", "e"], "stufe_klein_pm": "20", "stufe_mittel_pm": "80",
	"stufe_gross_pm": "200", "ablage_max": "256", "abschluesse_max": "3",
	"schliessen_halten_ms": "400", "schliessen_max_ms": ["1000", "1600"],
	"ursache_min_pm": "200", "gew_wz_pm": "1000", "gew_wt_pm": "500", "nachweis_fenster_max": "21",
	"messung_aktiv": "1", "besuche_max": "512", "eingriffe_max": "512", "builds_max": "16", "weltwechsel_max": "16", "test_tage": "14",
}


func _daten(_pfad: String = "") -> Dictionary:
	return GUELTIG.duplicate(true)


func _laden(vorgaben: Dictionary, aktiv: Dictionary) -> LadeBefund:
	return RegeldatenLader.new().laden(RegeldatenVarianten.roh(RegeldatenVarianten.R1_M), JSON.stringify(vorgaben), JSON.stringify(aktiv), "")


func _vorgaben_mit(halten: Variant, maximum: Variant) -> LadeBefund:
	var v: Dictionary = _daten()
	v[HALTEN] = halten
	v[MAXIMUM] = maximum
	var a: Dictionary = _daten()
	a[HALTEN] = halten
	a[MAXIMUM] = maximum
	return _laden(v, a)


func _aktiv_mit(halten: Variant, maximum: Variant) -> LadeBefund:
	var a: Dictionary = _daten()
	a[HALTEN] = halten
	a[MAXIMUM] = maximum
	return _laden(_daten(), a)


func _stufe4(b: LadeBefund, feld: StringName, art: StringName) -> void:
	assert_bool(b.ist_gueltig()).is_false()
	assert_int(b.verstoss_a.stufe).is_equal(4)
	assert_that(b.verstoss_a.feld).is_equal(feld)
	assert_that(b.verstoss_a.art).is_equal(art)
	assert_object(b.nachweis_schliesszeiten).is_null()


# AC-2: Pflichtfelder, Grammatik, Anzahl
func test_ac2_halten_fehlt_ist_stufe_4() -> void:
	var v: Dictionary = _daten()
	v.erase(HALTEN)
	_stufe4(_laden(v, _daten()), &"schliessen_halten_ms", Verstoss.ART_FELD_FEHLT)


func test_ac2_max_fehlt_ist_stufe_4() -> void:
	var v: Dictionary = _daten()
	v.erase(MAXIMUM)
	_stufe4(_laden(v, _daten()), &"schliessen_max_ms", Verstoss.ART_FELD_FEHLT)


func test_ac2_halten_keine_ganzzahl_ist_stufe_4() -> void:
	for roh: Variant in ["4x0", "400.5", "", 400, null]:
		_stufe4(_vorgaben_mit(roh, ["1000", "1600"]), &"schliessen_halten_ms", Verstoss.ART_NICHT_GANZZAHLIG)


func test_ac2_max_falsche_anzahl_ist_stufe_4() -> void:
	for roh: Variant in [[], ["1000"], ["1000", "1600", "2000"], "1000"]:
		_stufe4(_vorgaben_mit("400", roh), &"schliessen_max_ms", Verstoss.ART_BEREICH)


func test_ac2_max_eintrag_keine_ganzzahl_ist_stufe_4() -> void:
	for roh: Variant in [["x", "1600"], ["1000", "1.5"], [1000, "1600"], ["1000", null]]:
		_stufe4(_vorgaben_mit("400", roh), &"schliessen_max_ms", Verstoss.ART_NICHT_GANZZAHLIG)


func test_ac2_grenzen_halten() -> void:
	for ok: String in ["250", "600"]:
		var b: LadeBefund = _vorgaben_mit(ok, ["1000", "1600"])
		assert_bool(b.ist_gueltig()).is_true()
		assert_int(b.nachweis_schliesszeiten.halten_ms()).is_equal(ok.to_int())
	for falsch: String in ["249", "601"]:
		_stufe4(_vorgaben_mit(falsch, ["1000", "1600"]), &"schliessen_halten_ms", Verstoss.ART_BEREICH)


func test_ac2_grenzen_index_0() -> void:
	for ok: String in ["700", "1600"]:
		var b: LadeBefund = _vorgaben_mit("400", [ok, "2400"])
		assert_bool(b.ist_gueltig()).is_true()
		assert_int(b.nachweis_schliesszeiten.max_ein_fenster_ms()).is_equal(ok.to_int())
	for falsch: String in ["699", "1601"]:
		_stufe4(_vorgaben_mit("400", [falsch, "2400"]), &"schliessen_max_ms", Verstoss.ART_BEREICH)


func test_ac2_grenzen_index_1() -> void:
	for ok: String in ["1200", "2400"]:
		var b: LadeBefund = _vorgaben_mit("400", ["700", ok])
		assert_bool(b.ist_gueltig()).is_true()
		assert_int(b.nachweis_schliesszeiten.max_zwei_fenster_ms()).is_equal(ok.to_int())
	for falsch: String in ["1199", "2401"]:
		_stufe4(_vorgaben_mit("400", ["700", falsch]), &"schliessen_max_ms", Verstoss.ART_BEREICH)


func test_ac2_index_1_kleiner_als_index_0_ist_invariante() -> void:
	_stufe4(_vorgaben_mit("400", ["1500", "1400"]), WeltSchema.INV_SCHLIESSEN_MAX, Verstoss.ART_INVARIANTE)


func test_ac2_index_1_gleich_index_0_ist_gueltig() -> void:
	var b: LadeBefund = _vorgaben_mit("400", ["1300", "1300"])

	assert_bool(b.ist_gueltig()).is_true()


# AC-3: Rückfall nur dieser Gruppe
func test_ac3_aktive_datei_verletzt_nur_diese_gruppe_faellt_zurueck() -> void:
	var a: Dictionary = _daten()
	a["name_max"] = "20"
	a["ablage_max"] = "300"
	a["leer_min_schiffe"] = "3"
	var fehler: Array = [["249", ["1000", "1600"]], ["400", ["1500", "1400"]], ["400", ["1000"]], ["x", ["1000", "1600"]],
			["400", ["699", "1600"]]]
	for f: Array in fehler:
		a[HALTEN] = f[0]
		a[MAXIMUM] = f[1]
		var b: LadeBefund = _laden(_daten(), a)

		assert_bool(b.ist_gueltig()).is_true()
		assert_int(b.protokoll.size()).is_equal(1)
		assert_int(b.protokoll[0].stufe).is_equal(5)
		assert_int(b.nachweis_schliesszeiten.halten_ms()).is_equal(400)
		assert_int(b.nachweis_schliesszeiten.max_ein_fenster_ms()).is_equal(1000)
		assert_int(b.nachweis_schliesszeiten.max_zwei_fenster_ms()).is_equal(1600)
		assert_int(b.identitaet_stellschrauben.name_max).is_equal(20)
		assert_int(b.prognose_einstellungen.ablage_max).is_equal(300)
		assert_int(b.brennpunkte_regeln.leer_min_schiffe).is_equal(3)


func test_ac3_fehlende_felder_in_der_aktiven_datei_fallen_zurueck() -> void:
	var a: Dictionary = _daten()
	a.erase(MAXIMUM)
	a["name_max"] = "20"

	var b: LadeBefund = _laden(_daten(), a)

	assert_bool(b.ist_gueltig()).is_true()
	assert_int(b.protokoll.size()).is_equal(1)
	assert_that(b.protokoll[0].feld).is_equal(&"schliessen_max_ms")
	assert_int(b.nachweis_schliesszeiten.max_zwei_fenster_ms()).is_equal(1600)
	assert_int(b.identitaet_stellschrauben.name_max).is_equal(20)


func test_ac3_andere_gruppe_fehlerhaft_diese_gruppe_traegt_aktive_werte() -> void:
	var a: Dictionary = _daten()
	a[HALTEN] = "500"
	a[MAXIMUM] = ["900", "1800"]
	a["name_max"] = "99"
	a["ablage_max"] = "300"

	var b: LadeBefund = _laden(_daten(), a)

	assert_bool(b.ist_gueltig()).is_true()
	assert_int(b.protokoll.size()).is_equal(1)
	assert_int(b.nachweis_schliesszeiten.halten_ms()).is_equal(500)
	assert_int(b.nachweis_schliesszeiten.max_ein_fenster_ms()).is_equal(900)
	assert_int(b.nachweis_schliesszeiten.max_zwei_fenster_ms()).is_equal(1800)
	assert_int(b.identitaet_stellschrauben.name_max).is_equal(24)
	assert_int(b.prognose_einstellungen.ablage_max).is_equal(300)


func test_ac3_aktive_datei_kein_objekt_alle_gruppen_auf_vorgaben() -> void:
	var b: LadeBefund = RegeldatenLader.new().laden(RegeldatenVarianten.roh(RegeldatenVarianten.R1_M), JSON.stringify(_daten()), "[1]", "")

	assert_bool(b.ist_gueltig()).is_true()
	assert_int(b.nachweis_schliesszeiten.halten_ms()).is_equal(400)


# AC-4
func test_ac4_wertobjekt_hat_nur_die_drei_getter() -> void:
	var w: NachweisSchliesszeiten = NachweisSchliesszeiten.new(400, 1000, 1600)
	assert_bool(w is RefCounted).is_true()
	assert_int(w.halten_ms()).is_equal(400)
	assert_int(w.max_ein_fenster_ms()).is_equal(1000)
	assert_int(w.max_zwei_fenster_ms()).is_equal(1600)

	var methoden: Array[String] = []
	for m: Dictionary in (NachweisSchliesszeiten as GDScript).get_script_method_list():
		if not (m["name"] as String).begins_with("_"):
			methoden.append(m["name"] as String)
	methoden.sort()
	assert_array(methoden).is_equal(["halten_ms", "max_ein_fenster_ms", "max_zwei_fenster_ms"] as Array[String])
	var eigenschaften: Array[String] = []
	for p: Dictionary in (NachweisSchliesszeiten as GDScript).get_script_property_list():
		if (p["usage"] as int) & PROPERTY_USAGE_SCRIPT_VARIABLE and not (p["name"] as String).begins_with("_"):
			eigenschaften.append(p["name"] as String)
	assert_array(eigenschaften).is_empty()


func test_ac4_null_nur_bei_verstoss_a() -> void:
	var gut: LadeBefund = RegeldatenLader.new().laden(RegeldatenVarianten.roh(RegeldatenVarianten.R1_M), JSON.stringify(_daten()), "", "")
	assert_object(gut.nachweis_schliesszeiten).is_not_null()

	var schlecht: LadeBefund = _vorgaben_mit("1", ["1000", "1600"])
	assert_object(schlecht.verstoss_a).is_not_null()
	assert_object(schlecht.nachweis_schliesszeiten).is_null()
