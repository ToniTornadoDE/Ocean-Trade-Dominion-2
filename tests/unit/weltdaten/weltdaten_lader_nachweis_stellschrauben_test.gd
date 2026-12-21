## Prüft die Gruppe `nachweis_stellschrauben` der Klasse B im Lader (Story nachweis/004, TR-nachweis-014, AC-1, AC-2; ADR-0004
## Abschnitt 5): Bereiche und Grenzen, Stufe 4 in den Vorgaben, Stufe 5 mit Rückfall je Gruppe und das unveränderliche Wertobjekt.
## Ohne Datei-I/O: Regeldaten aus [RegeldatenVarianten], Klasse-B-Texte als Dictionaries im Test. Die echten Dateien prüft
## `tests/integration/nachweis/nachweis_stellschrauben_daten_test.gd`.
extends GdUnitTestSuite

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
## Feld, untere gültige Grenze, obere gültige Grenze.
const BEREICHE: Array = [
	["ursache_min_pm", 100, 500], ["gew_wz_pm", 0, 2000], ["gew_wt_pm", 0, 2000], ["nachweis_fenster_max", 7, 60],
]


func _laden(vorgaben: Dictionary, aktiv: Dictionary) -> LadeBefund:
	return RegeldatenLader.new().laden(RegeldatenVarianten.roh(RegeldatenVarianten.R1_M), JSON.stringify(vorgaben),
			JSON.stringify(aktiv), "")


func _vorgaben_mit(feld: String, wert: Variant) -> LadeBefund:
	var v: Dictionary = GUELTIG.duplicate(true)
	v[feld] = wert
	return _laden(v, GUELTIG.duplicate(true))


func _beide_mit(feld: String, wert: Variant) -> LadeBefund:
	var d: Dictionary = GUELTIG.duplicate(true)
	d[feld] = wert
	return _laden(d, d.duplicate(true))


func _aktiv_mit(feld: String, wert: Variant) -> LadeBefund:
	var a: Dictionary = GUELTIG.duplicate(true)
	a[feld] = wert
	return _laden(GUELTIG.duplicate(true), a)


func _wert(b: LadeBefund, feld: String) -> int:
	match feld:
		"ursache_min_pm":
			return b.nachweis_stellschrauben.ursache_min_pm()
		"gew_wz_pm":
			return b.nachweis_stellschrauben.gew_wz_pm()
		"gew_wt_pm":
			return b.nachweis_stellschrauben.gew_wt_pm()
	return b.nachweis_stellschrauben.fenster_max()


# AC-1: Grenzen gültig, je ein Wert darüber und darunter nicht
func test_ac1_grenzwerte_sind_gueltig() -> void:
	for zeile: Array in BEREICHE:
		for grenze: int in [zeile[1] as int, zeile[2] as int]:
			var b: LadeBefund = _beide_mit(zeile[0] as String, str(grenze))
			assert_bool(b.ist_gueltig()).override_failure_message("%s=%d" % [zeile[0], grenze]).is_true()
			assert_int(_wert(b, zeile[0] as String)).is_equal(grenze)


func test_ac1_ausserhalb_der_grenzen_ist_stufe_4() -> void:
	for zeile: Array in BEREICHE:
		for falsch: int in [(zeile[1] as int) - 1, (zeile[2] as int) + 1]:
			var b: LadeBefund = _vorgaben_mit(zeile[0] as String, str(falsch))
			assert_bool(b.ist_gueltig()).is_false()
			assert_int(b.verstoss_a.stufe).is_equal(4)
			assert_that(b.verstoss_a.feld).is_equal(StringName(zeile[0] as String))
			assert_that(b.verstoss_a.art).is_equal(Verstoss.ART_BEREICH)
			assert_object(b.nachweis_stellschrauben).is_null()


func test_ac1_fehlendes_feld_ist_stufe_4() -> void:
	for zeile: Array in BEREICHE:
		var v: Dictionary = GUELTIG.duplicate(true)
		v.erase(zeile[0])
		var b: LadeBefund = _laden(v, GUELTIG.duplicate(true))
		assert_int(b.verstoss_a.stufe).is_equal(4)
		assert_that(b.verstoss_a.feld).is_equal(StringName(zeile[0] as String))
		assert_that(b.verstoss_a.art).is_equal(Verstoss.ART_FELD_FEHLT)


func test_ac1_keine_ganzzahl_ist_stufe_4() -> void:
	for roh: Variant in ["2x0", "200.5", "", 200, null]:
		var b: LadeBefund = _vorgaben_mit("ursache_min_pm", roh)
		assert_int(b.verstoss_a.stufe).is_equal(4)
		assert_that(b.verstoss_a.art).is_equal(Verstoss.ART_NICHT_GANZZAHLIG)


# AC-2: Rückfall nur dieser Gruppe
func test_ac2_fehler_in_der_aktiven_datei_faellt_nur_diese_gruppe_zurueck() -> void:
	var a: Dictionary = GUELTIG.duplicate(true)
	a["name_max"] = "20"
	a["ablage_max"] = "300"
	a["leer_min_schiffe"] = "3"
	a["schliessen_halten_ms"] = "500"
	for zeile: Array in BEREICHE:
		var kaputt: Dictionary = a.duplicate(true)
		kaputt[zeile[0]] = str((zeile[2] as int) + 1)
		kaputt["ursache_min_pm"] = "300" if zeile[0] != "ursache_min_pm" else "999"
		var b: LadeBefund = _laden(GUELTIG.duplicate(true), kaputt)

		assert_bool(b.ist_gueltig()).is_true()
		assert_int(b.protokoll.size()).is_equal(1)
		assert_int(b.protokoll[0].stufe).is_equal(5)
		assert_that(b.protokoll[0].feld).is_equal(StringName(zeile[0] as String))
		assert_int(b.nachweis_stellschrauben.ursache_min_pm()).is_equal(200)
		assert_int(b.nachweis_stellschrauben.gew_wz_pm()).is_equal(1000)
		assert_int(b.nachweis_stellschrauben.gew_wt_pm()).is_equal(500)
		assert_int(b.nachweis_stellschrauben.fenster_max()).is_equal(21)
		assert_int(b.nachweis_schliesszeiten.halten_ms()).is_equal(500)
		assert_int(b.identitaet_stellschrauben.name_max).is_equal(20)
		assert_int(b.prognose_einstellungen.ablage_max).is_equal(300)
		assert_int(b.brennpunkte_regeln.leer_min_schiffe).is_equal(3)


func test_ac2_fehlendes_feld_in_der_aktiven_datei_faellt_zurueck() -> void:
	var a: Dictionary = GUELTIG.duplicate(true)
	a.erase("gew_wt_pm")
	a["name_max"] = "20"

	var b: LadeBefund = _laden(GUELTIG.duplicate(true), a)

	assert_int(b.protokoll.size()).is_equal(1)
	assert_that(b.protokoll[0].feld).is_equal(&"gew_wt_pm")
	assert_int(b.nachweis_stellschrauben.gew_wt_pm()).is_equal(500)
	assert_int(b.identitaet_stellschrauben.name_max).is_equal(20)


func test_ac2_fehler_in_anderer_gruppe_laesst_diese_gruppe_aktiv() -> void:
	var a: Dictionary = GUELTIG.duplicate(true)
	a["ursache_min_pm"] = "300"
	a["gew_wz_pm"] = "0"
	a["gew_wt_pm"] = "2000"
	a["nachweis_fenster_max"] = "60"
	a["name_max"] = "99"
	a["schliessen_halten_ms"] = "1"
	a["stufe_klein_pm"] = "9"

	var b: LadeBefund = _laden(GUELTIG.duplicate(true), a)

	assert_int(b.protokoll.size()).is_equal(3)
	assert_int(b.nachweis_stellschrauben.ursache_min_pm()).is_equal(300)
	assert_int(b.nachweis_stellschrauben.gew_wz_pm()).is_equal(0)
	assert_int(b.nachweis_stellschrauben.gew_wt_pm()).is_equal(2000)
	assert_int(b.nachweis_stellschrauben.fenster_max()).is_equal(60)
	assert_int(b.identitaet_stellschrauben.name_max).is_equal(24)
	assert_int(b.nachweis_schliesszeiten.halten_ms()).is_equal(400)
	assert_int(b.prognose_einstellungen.stufe_klein_pm).is_equal(20)


func test_ac2_aktive_datei_kein_objekt_alle_gruppen_auf_vorgaben() -> void:
	var b: LadeBefund = RegeldatenLader.new().laden(RegeldatenVarianten.roh(RegeldatenVarianten.R1_M),
			JSON.stringify(GUELTIG), "[1]", "")

	assert_bool(b.ist_gueltig()).is_true()
	assert_int(b.nachweis_stellschrauben.ursache_min_pm()).is_equal(200)


# Wertobjekt
func test_wertobjekt_hat_nur_die_vier_getter() -> void:
	var w: NachweisStellschrauben = NachweisStellschrauben.new(200, 1000, 500, 21)
	assert_int(w.ursache_min_pm()).is_equal(200)
	assert_int(w.gew_wz_pm()).is_equal(1000)
	assert_int(w.gew_wt_pm()).is_equal(500)
	assert_int(w.fenster_max()).is_equal(21)

	var methoden: Array[String] = []
	for m: Dictionary in (NachweisStellschrauben as GDScript).get_script_method_list():
		if not (m["name"] as String).begins_with("_"):
			methoden.append(m["name"] as String)
	methoden.sort()
	assert_array(methoden).is_equal(["fenster_max", "gew_wt_pm", "gew_wz_pm", "ursache_min_pm"] as Array[String])
	var eigenschaften: Array[String] = []
	for p: Dictionary in (NachweisStellschrauben as GDScript).get_script_property_list():
		if (p["usage"] as int) & PROPERTY_USAGE_SCRIPT_VARIABLE and not (p["name"] as String).begins_with("_"):
			eigenschaften.append(p["name"] as String)
	assert_array(eigenschaften).is_empty()


func test_null_nur_bei_verstoss_a() -> void:
	var gut: LadeBefund = RegeldatenLader.new().laden(RegeldatenVarianten.roh(RegeldatenVarianten.R1_M),
			JSON.stringify(GUELTIG), "", "")
	assert_object(gut.nachweis_stellschrauben).is_not_null()
	assert_object(_vorgaben_mit("ursache_min_pm", "99").nachweis_stellschrauben).is_null()
