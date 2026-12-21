## Prüft die Stellschrauben der Klasse B der Prognose und ihre Ladeprüfung (Prognose Story 002; GDD Tuning Knobs, „Prüfung
## beim Laden“, AC-23 und AC-50 je Ladeteil; ADR-0004 Abschnitte 5 und 6, INV-3). Nur Werte im Speicher; die echten Dateien
## prüft `tests/integration/prognose/prognose_einstellungen_daten_test.gd`.
extends GdUnitTestSuite

const SCHLUESSEL: Array[String] = ["prognose.lohnt.sofort", "prognose.lohnt.bald", "prognose.lohnt.halber_tag",
		"prognose.lohnt.morgen", "prognose.lohnt.uebermorgen"]
## Alle Gruppen der Klasse B in den Vorgaben; gültig.
const VORGABEN: Dictionary = {
	"brennpunkt_max": "3", "massnahmen_je_brennpunkt": "3", "frachtberg_pm": "1500", "leer_schwelle_pm": "250",
	"leer_min_schiffe": "2", "name_max": "24",
	"horizont_s": "172800", "messpunkte_s": ["3600", "14400", "43200", "86400", "172800"],
	"messpunkte_lohnt": SCHLUESSEL,
	"stufe_klein_pm": "20", "stufe_mittel_pm": "80", "stufe_gross_pm": "200", "ablage_max": "256", "abschluesse_max": "3",
	"schliessen_halten_ms": "400", "schliessen_max_ms": ["1000", "1600"],
	"ursache_min_pm": "200", "gew_wz_pm": "1000", "gew_wt_pm": "500", "nachweis_fenster_max": "21",
	"messung_aktiv": "1", "besuche_max": "512", "eingriffe_max": "512", "builds_max": "16", "weltwechsel_max": "16", "test_tage": "14",
}


func _roh() -> String:
	var welt: Dictionary = WeltMini.daten()
	welt.erase("regeldaten_version")
	return JSON.stringify({"regeldaten_version": "9", "welt": AbdruckHelfer.mit_abdruck(welt)})


func _mit(aenderungen: Dictionary) -> Dictionary:
	var d: Dictionary = VORGABEN.duplicate(true)
	d.merge(aenderungen, true)
	return d


func _ohne(feld: String) -> Dictionary:
	var d: Dictionary = VORGABEN.duplicate(true)
	d.erase(feld)
	return d


func _laden(vorgaben: Dictionary, aktiv: Dictionary = {}) -> LadeBefund:
	var a: String = JSON.stringify(aktiv) if not aktiv.is_empty() else ""
	return RegeldatenLader.new().laden(_roh(), JSON.stringify(vorgaben), a, "")


# Ein Verstoß der aktiven Datei: genau ein Protokolleintrag der Stufe 5, die Vorgaben gelten, das Spiel startet.
func _aktiv_abgelehnt(aenderungen: Dictionary, feld: StringName) -> void:
	var b: LadeBefund = _laden(VORGABEN, _mit(aenderungen))
	assert_bool(b.ist_gueltig()).is_true()
	assert_int(b.protokoll.size()).is_equal(1)
	assert_int(b.protokoll[0].stufe).is_equal(5)
	assert_str(String(b.protokoll[0].feld)).is_equal(String(feld))
	assert_int(b.prognose_einstellungen.stufe_gross_pm).is_equal(200)
	assert_int(b.prognose_einstellungen.abschluesse_max).is_equal(3)


# Ein Verstoß der Vorgaben: Ladefehler der Stufe 4, kein Spielstart.
func _vorgaben_abgelehnt(aenderungen: Dictionary, feld: StringName) -> void:
	var b: LadeBefund = _laden(_mit(aenderungen))
	assert_bool(b.ist_gueltig()).is_false()
	assert_int(b.verstoss_a.stufe).is_equal(4)
	assert_str(String(b.verstoss_a.feld)).is_equal(String(feld))
	assert_object(b.prognose_einstellungen).is_null()


# AC-1: Vorgaben P0
func test_vorgaben_p0_werden_gelesen() -> void:
	var b: LadeBefund = _laden(VORGABEN)

	assert_bool(b.ist_gueltig()).is_true()
	var p: PrognoseEinstellungen = b.prognose_einstellungen
	assert_int(p.horizont_s).is_equal(172800)
	assert_array(p.messpunkte_s).is_equal([3600, 14400, 43200, 86400, 172800] as Array[int])
	assert_array(p.messpunkte_lohnt).is_equal(SCHLUESSEL)
	assert_int(p.stufe_klein_pm).is_equal(20)
	assert_int(p.stufe_mittel_pm).is_equal(80)
	assert_int(p.stufe_gross_pm).is_equal(200)
	assert_int(p.ablage_max).is_equal(256)
	assert_int(p.abschluesse_max).is_equal(3)


func test_aktive_datei_ueberschreibt_die_vorgaben_wenn_gueltig() -> void:
	var b: LadeBefund = _laden(VORGABEN, _mit({"stufe_gross_pm": "300", "ablage_max": "512"}))

	assert_array(b.protokoll).is_empty()
	assert_int(b.prognose_einstellungen.stufe_gross_pm).is_equal(300)
	assert_int(b.prognose_einstellungen.ablage_max).is_equal(512)


func test_einstellungen_geben_die_messpunkte_als_kopie_heraus() -> void:
	var p: PrognoseEinstellungen = _laden(VORGABEN).prognose_einstellungen

	p.messpunkte_s.append(1)

	assert_int(_laden(VORGABEN).prognose_einstellungen.messpunkte_s.size()).is_equal(5)
	assert_int(p.messpunkte_s.size()).is_equal(5)


# AC-2 (GDD AC-23): Schwellen
func test_schwellen_80_80_200_in_der_aktiven_datei_werden_abgelehnt() -> void:
	_aktiv_abgelehnt({"stufe_klein_pm": "80"}, &"stufe_klein_pm")
	# Schwellen im sicheren Bereich, aber nicht streng steigend.
	_aktiv_abgelehnt({"stufe_klein_pm": "50", "stufe_mittel_pm": "50"}, &"schwellen_steigend")
	_aktiv_abgelehnt({"stufe_mittel_pm": "150", "stufe_gross_pm": "120"}, &"schwellen_steigend")


func test_schwelle_ausserhalb_des_sicheren_bereichs_wird_abgelehnt() -> void:
	_aktiv_abgelehnt({"stufe_klein_pm": "9"}, &"stufe_klein_pm")
	_aktiv_abgelehnt({"stufe_klein_pm": "51"}, &"stufe_klein_pm")
	_aktiv_abgelehnt({"stufe_mittel_pm": "49"}, &"stufe_mittel_pm")
	_aktiv_abgelehnt({"stufe_mittel_pm": "151"}, &"stufe_mittel_pm")
	_aktiv_abgelehnt({"stufe_gross_pm": "119"}, &"stufe_gross_pm")
	_aktiv_abgelehnt({"stufe_gross_pm": "401"}, &"stufe_gross_pm")


func test_schwellen_an_den_grenzen_werden_angenommen() -> void:
	var b: LadeBefund = _laden(VORGABEN, _mit({"stufe_klein_pm": "10", "stufe_mittel_pm": "50", "stufe_gross_pm": "400"}))

	assert_array(b.protokoll).is_empty()
	assert_int(b.prognose_einstellungen.stufe_klein_pm).is_equal(10)


# AC-2 (GDD AC-50): abschluesse_max
func test_abschluesse_max_0_7_und_unter_eingriffe_nachweis_max_werden_abgelehnt() -> void:
	_aktiv_abgelehnt({"abschluesse_max": "0"}, &"abschluesse_max")
	_aktiv_abgelehnt({"abschluesse_max": "7"}, &"abschluesse_max")
	_aktiv_abgelehnt({"abschluesse_max": "2"}, &"abschluesse_max>=eingriffe_nachweis_max")


func test_abschluesse_max_folgt_dem_eingriffe_nachweis_max_des_laders() -> void:
	var lader: RegeldatenLader = RegeldatenLader.new()
	lader.eingriffe_nachweis_max = 2

	var b: LadeBefund = lader.laden(_roh(), JSON.stringify(VORGABEN), JSON.stringify(_mit({"abschluesse_max": "2"})), "")

	assert_array(b.protokoll).is_empty()
	assert_int(b.prognose_einstellungen.abschluesse_max).is_equal(2)


# AC-2: Messpunkte
func test_messpunkte_nicht_streng_steigend_werden_abgelehnt() -> void:
	_aktiv_abgelehnt({"messpunkte_s": ["3600", "3600", "43200", "86400", "172800"]}, &"messpunkte_steigend")
	_aktiv_abgelehnt({"messpunkte_s": ["3600", "14400", "10000", "86400", "172800"]}, &"messpunkte_steigend")


func test_messpunkte_mit_1_oder_6_punkten_werden_abgelehnt() -> void:
	_aktiv_abgelehnt({"messpunkte_s": ["172800"], "messpunkte_lohnt": ["a"]}, &"messpunkte_zahl")
	_aktiv_abgelehnt({"messpunkte_s": ["1000", "2000", "3000", "4000", "5000", "172800"],
			"messpunkte_lohnt": ["a", "b", "c", "d", "e", "f"]}, &"messpunkte_zahl")


func test_messpunkte_mit_2_und_5_punkten_werden_angenommen() -> void:
	var zwei: LadeBefund = _laden(VORGABEN, _mit({"messpunkte_s": ["900", "172800"], "messpunkte_lohnt": ["a", "b"]}))
	assert_array(zwei.protokoll).is_empty()
	assert_array(zwei.prognose_einstellungen.messpunkte_s).is_equal([900, 172800] as Array[int])


func test_erster_messpunkt_unter_900_wird_abgelehnt() -> void:
	_aktiv_abgelehnt({"messpunkte_s": ["899", "14400", "43200", "86400", "172800"]}, &"messpunkt_erster")


func test_letzter_messpunkt_ungleich_horizont_wird_abgelehnt() -> void:
	_aktiv_abgelehnt({"messpunkte_s": ["3600", "14400", "43200", "86400", "100000"]}, &"messpunkt_letzter")


func test_horizont_ungleich_fenster_max_wird_abgelehnt() -> void:
	_aktiv_abgelehnt({"horizont_s": "176400", "messpunkte_s": ["3600", "14400", "43200", "86400", "176400"]},
			&"horizont_s=fenster_max_s")


func test_messpunkt_ohne_sprachschluessel_wird_abgelehnt() -> void:
	_aktiv_abgelehnt({"messpunkte_lohnt": ["a", "b", "c", "d"]}, &"messpunkte_lohnt")
	_aktiv_abgelehnt({"messpunkte_lohnt": ["a", "b", "", "d", "e"]}, &"messpunkte_lohnt")


func test_messpunkte_kein_array_oder_nicht_ganzzahlig_werden_abgelehnt() -> void:
	_aktiv_abgelehnt({"messpunkte_s": "3600"}, &"messpunkte_s")
	_aktiv_abgelehnt({"messpunkte_s": ["3600", "viel", "43200", "86400", "172800"]}, &"messpunkte_s")


# Eigener Rückfall je Gruppe
func test_verletzte_prognose_gruppe_laesst_brennpunkte_und_name_max_aktiv() -> void:
	var b: LadeBefund = _laden(VORGABEN, _mit({"stufe_klein_pm": "80", "brennpunkt_max": "2", "name_max": "30"}))

	assert_int(b.protokoll.size()).is_equal(1)
	assert_int(b.brennpunkte_regeln.brennpunkt_max).is_equal(2)
	assert_int(b.identitaet_stellschrauben.name_max).is_equal(30)
	assert_int(b.prognose_einstellungen.stufe_klein_pm).is_equal(20)


func test_verletzte_brennpunkte_gruppe_laesst_die_prognose_werte_aktiv() -> void:
	var b: LadeBefund = _laden(VORGABEN, _mit({"leer_min_schiffe": "9", "ablage_max": "300"}))

	assert_int(b.protokoll.size()).is_equal(1)
	assert_int(b.prognose_einstellungen.ablage_max).is_equal(300)
	assert_int(b.brennpunkte_regeln.leer_min_schiffe).is_equal(2)


func test_fehlt_ein_prognose_feld_in_der_aktiven_datei_gilt_der_vorgabewert() -> void:
	var b: LadeBefund = _laden(VORGABEN, _ohne("ablage_max"))

	assert_int(b.protokoll.size()).is_equal(1)
	assert_str(String(b.protokoll[0].art)).is_equal("feld_fehlt")
	assert_int(b.prognose_einstellungen.ablage_max).is_equal(256)


# AC-3: Vorgaben verletzt
func test_vorgaben_mit_schwellen_80_80_200_sind_ladefehler() -> void:
	_vorgaben_abgelehnt({"stufe_klein_pm": "80"}, &"stufe_klein_pm")
	_vorgaben_abgelehnt({"stufe_klein_pm": "50", "stufe_mittel_pm": "50"}, &"schwellen_steigend")


func test_vorgaben_mit_unzulaessigen_werten_sind_ladefehler() -> void:
	_vorgaben_abgelehnt({"abschluesse_max": "0"}, &"abschluesse_max")
	_vorgaben_abgelehnt({"abschluesse_max": "2"}, &"abschluesse_max>=eingriffe_nachweis_max")
	_vorgaben_abgelehnt({"messpunkte_s": ["3600", "3600", "43200", "86400", "172800"]}, &"messpunkte_steigend")
	_vorgaben_abgelehnt({"messpunkte_lohnt": ["a", "b", "c", "d", ""]}, &"messpunkte_lohnt")
	_vorgaben_abgelehnt({"ablage_max": "127"}, &"ablage_max")


func test_fehlendes_prognose_feld_in_den_vorgaben_ist_ladefehler() -> void:
	var b: LadeBefund = _laden(_ohne("horizont_s"))

	assert_str(String(b.verstoss_a.art)).is_equal("feld_fehlt")
	assert_int(b.verstoss_a.stufe).is_equal(4)
