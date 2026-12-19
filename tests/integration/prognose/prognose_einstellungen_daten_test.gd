## Prüft die echten Klasse-B-Dateien der Prognose (Story prognose/002, AC-1): Vorgaben und aktive Datei tragen die Werte
## `P0`, der Lader liefert sie, und der Abschnitt `ereignisse` bleibt gegen `horizont_s` gültig. Liest Dateien.
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const VORGABEN_PFAD: String = "res://assets/data/stellschrauben/vorgaben.json"
const KERN_PFAD: String = "res://assets/data/regeldaten/kern_klasse_b.json"
const AKTIV_PFAD: String = "res://assets/data/stellschrauben/stellschrauben.json"


func _text(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _befund() -> LadeBefund:
	return RegeldatenLader.new().laden(_text(REGELDATEN_PFAD), _text(VORGABEN_PFAD), _text(AKTIV_PFAD), "")


func test_echte_dateien_liefern_die_werte_p0() -> void:
	var b: LadeBefund = _befund()

	assert_bool(b.ist_gueltig()).is_true()
	assert_array(b.protokoll).is_empty()
	var p: PrognoseEinstellungen = b.prognose_einstellungen
	assert_int(p.horizont_s).is_equal(172800)
	assert_array(p.messpunkte_s).is_equal([3600, 14400, 43200, 86400, 172800] as Array[int])
	assert_int(p.messpunkte_lohnt.size()).is_equal(5)
	assert_int(p.stufe_klein_pm).is_equal(20)
	assert_int(p.stufe_mittel_pm).is_equal(80)
	assert_int(p.stufe_gross_pm).is_equal(200)
	assert_int(p.ablage_max).is_equal(256)
	assert_int(p.abschluesse_max).is_equal(3)


func test_vorgaben_und_aktive_datei_tragen_dieselben_prognose_werte() -> void:
	var v: Dictionary = JSON.parse_string(_text(VORGABEN_PFAD)) as Dictionary
	var a: Dictionary = JSON.parse_string(_text(AKTIV_PFAD)) as Dictionary
	for name: String in ["horizont_s", "messpunkte_s", "messpunkte_lohnt", "stufe_klein_pm", "stufe_mittel_pm",
			"stufe_gross_pm", "ablage_max", "abschluesse_max"]:
		assert_bool(v.has(name)).is_true()
		assert_that(a.get(name)).is_equal(v[name])


# Die Vorgabe von `horizont_s` für INV-2 kommt aus den Daten: ein größerer Horizont in den Vorgaben bricht gegen `vorlauf_s`.
func test_horizont_der_vorgaben_steuert_die_pruefung_gegen_vorlauf_s() -> void:
	var d: Dictionary = JSON.parse_string(_text(VORGABEN_PFAD)) as Dictionary
	d["horizont_s"] = "604800"
	(d["messpunkte_s"] as Array)[4] = "604800"

	var b: LadeBefund = RegeldatenLader.new().laden(_text(REGELDATEN_PFAD), JSON.stringify(d), "", "")

	assert_bool(b.ist_gueltig()).is_false()
	assert_int(b.verstoss_a.stufe).is_equal(3)
	assert_that(b.verstoss_a.feld).is_equal(&"vorlauf_s")


# Der Kern führt `fenster_max_s`: die Vorgabe `horizont_s` gleicht ihm, und der Produktweg des Hosts prüft gegen den Kernwert.
func test_horizont_s_gleicht_fenster_max_s_des_kerns() -> void:
	var kern: String = FileAccess.get_file_as_string(KERN_PFAD)
	var bezug: Dictionary = HostKlasseB.prognose_bezug(kern)
	var v: Dictionary = JSON.parse_string(_text(VORGABEN_PFAD)) as Dictionary

	assert_int((v["horizont_s"] as String).to_int()).is_equal(bezug[&"fenster_max_s"])
	assert_int(bezug[&"eingriffe_nachweis_max"]).is_equal(3)


# Produktweg: ändert sich `fenster_max_s` des Kerns, lehnt die Ladeprüfung die Vorgaben ab (Stufe 4).
func test_lader_prueft_gegen_den_kernwert() -> void:
	var lader: RegeldatenLader = RegeldatenLader.new()
	var bezug: Dictionary = HostKlasseB.prognose_bezug(FileAccess.get_file_as_string(KERN_PFAD))
	lader.fenster_max_s = bezug[&"fenster_max_s"]
	lader.eingriffe_nachweis_max = bezug[&"eingriffe_nachweis_max"]
	assert_bool(lader.laden(_text(REGELDATEN_PFAD), _text(VORGABEN_PFAD), "", "").ist_gueltig()).is_true()

	lader.fenster_max_s = 176400

	var b: LadeBefund = lader.laden(_text(REGELDATEN_PFAD), _text(VORGABEN_PFAD), "", "")
	assert_bool(b.ist_gueltig()).is_false()
	assert_int(b.verstoss_a.stufe).is_equal(4)
	assert_that(b.verstoss_a.feld).is_equal(WeltSchema.INV_HORIZONT_FENSTER)


func test_vorgaben_ohne_lesbares_horizont_s_sind_ladefehler_der_stufe_4() -> void:
	var d: Dictionary = JSON.parse_string(_text(VORGABEN_PFAD)) as Dictionary
	d.erase("horizont_s")

	var b: LadeBefund = RegeldatenLader.new().laden(_text(REGELDATEN_PFAD), JSON.stringify(d), "", "")

	assert_bool(b.ist_gueltig()).is_false()
	assert_int(b.verstoss_a.stufe).is_equal(4)
	assert_that(b.verstoss_a.feld).is_equal(&"horizont_s")
