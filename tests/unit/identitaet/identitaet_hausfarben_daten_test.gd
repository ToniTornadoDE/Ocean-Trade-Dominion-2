## Prüft die Schlüsselliste `hausfarben` (Klasse A), ihren Abgleich mit `hausfarben.json` und `name_max` (Klasse B) der
## Reederei-Identität (Story 003; GDD Regel 5 und Formel `name_live`; ADR-0004 Abschnitte 1, 4 und 5). Nur Werte im
## Speicher, kein Dateizugriff; die echten Dateien prüft `tests/integration/identitaet/identitaet_hausfarben_daten_integration_test.gd`.
extends GdUnitTestSuite

const SCHLUESSEL: Array[String] = ["minze", "blattgruen", "himmel", "kornblume", "violett", "orchidee", "rose"]
## Klasse-B-Werte der Vorgaben und einer aktiven Datei, die in allen Gruppen gültig sind.
const VORGABEN: Dictionary = {
	"brennpunkt_max": "3", "massnahmen_je_brennpunkt": "3", "frachtberg_pm": "1500", "leer_schwelle_pm": "250",
	"leer_min_schiffe": "2", "name_max": "24",
	"horizont_s": "172800", "messpunkte_s": ["3600", "14400", "43200", "86400", "172800"],
	"messpunkte_lohnt": ["a", "b", "c", "d", "e"], "stufe_klein_pm": "20", "stufe_mittel_pm": "80",
	"stufe_gross_pm": "200", "ablage_max": "256", "abschluesse_max": "3",
	"schliessen_halten_ms": "400", "schliessen_max_ms": ["1000", "1600"],
	"ursache_min_pm": "200", "gew_wz_pm": "1000", "gew_wt_pm": "500", "nachweis_fenster_max": "21",
	"messung_aktiv": "1", "besuche_max": "512", "eingriffe_max": "512", "builds_max": "16", "weltwechsel_max": "16", "test_tage": "14",
}


func _hausfarben_text(schluessel: Array[String]) -> String:
	var tabelle: Dictionary = {}
	for k: String in schluessel:
		tabelle[k] = "#40D0B0"
	return JSON.stringify({"hausfarben": tabelle})


# Bündel mit `welt` und `identitaet`; die Abdrücke werden gerechnet, damit Stufe 1 besteht.
func _roh(identitaet: Dictionary) -> String:
	var welt: Dictionary = WeltMini.daten()
	welt.erase("regeldaten_version")
	return JSON.stringify({"regeldaten_version": "9", "welt": AbdruckHelfer.mit_abdruck(welt),
			"identitaet": AbdruckHelfer.mit_abdruck(identitaet)})


func _identitaet(hausfarben: Variant = SCHLUESSEL) -> Dictionary:
	var d: Dictionary = {"spieler_heimathafen": "1"}
	if hausfarben != null:
		d["hausfarben"] = hausfarben
	return d


func _laden(identitaet: Dictionary, vorgaben: Dictionary = {}, aktiv: Dictionary = {}, hausfarben_roh: String = "") -> LadeBefund:
	var v: String = JSON.stringify(vorgaben) if not vorgaben.is_empty() else ""
	var a: String = JSON.stringify(aktiv) if not aktiv.is_empty() else ""
	return RegeldatenLader.new().laden(_roh(identitaet), v, a, "", hausfarben_roh)


func _mit(basis: Dictionary, aenderungen: Dictionary) -> Dictionary:
	var d: Dictionary = basis.duplicate()
	d.merge(aenderungen, true)
	return d


# AC-2: Schlüsselliste
func test_regeldaten_tragen_die_schluesselliste_in_der_reihenfolge() -> void:
	var befund: LadeBefund = _laden(_identitaet())

	assert_bool(befund.ist_gueltig()).is_true()
	assert_array(befund.identitaet_regeldaten.hausfarben).is_equal(SCHLUESSEL)


func test_leere_schluesselliste_wird_abgelehnt() -> void:
	var befund: LadeBefund = _laden(_identitaet([]))

	assert_str(String(befund.verstoss_a.abschnitt)).is_equal("identitaet")
	assert_str(String(befund.verstoss_a.feld)).is_equal("hausfarben")


func test_doppelter_schluessel_wird_abgelehnt() -> void:
	assert_str(String(_laden(_identitaet(["minze", "himmel", "minze"])).verstoss_a.feld)).is_equal("hausfarben")


func test_fehlende_oder_falsch_getypte_liste_wird_abgelehnt() -> void:
	assert_str(String(_laden(_identitaet(null)).verstoss_a.art)).is_equal("feld_fehlt")
	assert_str(String(_laden(_identitaet("minze")).verstoss_a.feld)).is_equal("hausfarben")
	assert_str(String(_laden(_identitaet(["minze", ""])).verstoss_a.feld)).is_equal("hausfarben")


# AC-2: Abgleich mit `hausfarben.json` (Stufe 6, nie blockierend)
func test_vollstaendige_hausfarben_ergeben_keinen_protokolleintrag() -> void:
	var befund: LadeBefund = _laden(_identitaet(), {}, {}, _hausfarben_text(SCHLUESSEL))

	assert_bool(befund.ist_gueltig()).is_true()
	assert_array(befund.protokoll).is_empty()


func test_schluessel_ohne_eintrag_ergibt_protokolleintrag_und_blockiert_nicht() -> void:
	var ohne_himmel: Array[String] = SCHLUESSEL.duplicate()
	ohne_himmel.erase("himmel")

	var befund: LadeBefund = _laden(_identitaet(), {}, {}, _hausfarben_text(ohne_himmel))

	assert_bool(befund.ist_gueltig()).is_true()
	assert_int(befund.protokoll.size()).is_equal(1)
	assert_int(befund.protokoll[0].stufe).is_equal(6)
	assert_str(String(befund.protokoll[0].art)).is_equal(String(Darstellung.ART_FEHLT))
	assert_str(String(befund.protokoll[0].feld)).is_equal("hausfarben")
	assert_str(befund.protokoll[0].kennung).is_equal("himmel")


func test_ohne_hausfarben_text_bleibt_der_abgleich_aus() -> void:
	assert_array(_laden(_identitaet()).protokoll).is_empty()


func test_abgleichen_meldet_jeden_fehlenden_schluessel() -> void:
	var protokoll: Array[Verstoss] = []
	var leser: HausfarbenLeser = HausfarbenLeser.aus_text(_hausfarben_text(["minze"]), protokoll)
	var liste: Array[StringName] = [&"minze", &"rose", &"himmel"]

	leser.abgleichen(liste, protokoll)

	assert_int(protokoll.size()).is_equal(2)
	assert_str(protokoll[0].kennung).is_equal("rose")
	assert_str(protokoll[1].kennung).is_equal("himmel")


# AC-3: `name_max` als eigene Klasse-B-Gruppe
func test_lader_liefert_name_max_aus_der_aktiven_datei() -> void:
	var befund: LadeBefund = _laden(_identitaet(), VORGABEN, _mit(VORGABEN, {"name_max": "30"}))

	assert_bool(befund.ist_gueltig()).is_true()
	assert_int(befund.identitaet_stellschrauben.name_max).is_equal(30)


func test_name_max_16_und_32_werden_angenommen() -> void:
	for wert: String in ["16", "32"]:
		var befund: LadeBefund = _laden(_identitaet(), _mit(VORGABEN, {"name_max": wert}))
		assert_bool(befund.ist_gueltig()).is_true()
		assert_int(befund.identitaet_stellschrauben.name_max).is_equal(wert.to_int())


func test_name_max_ausserhalb_16_bis_32_in_den_vorgaben_ist_ladefehler() -> void:
	for wert: String in ["15", "33", "0", "-1"]:
		var befund: LadeBefund = _laden(_identitaet(), _mit(VORGABEN, {"name_max": wert}))
		assert_int(befund.verstoss_a.stufe).is_equal(4)
		assert_str(String(befund.verstoss_a.feld)).is_equal("name_max")
		assert_str(String(befund.verstoss_a.art)).is_equal("bereich")


func test_fehlendes_oder_unlesbares_name_max_in_den_vorgaben_ist_ladefehler() -> void:
	var ohne: Dictionary = VORGABEN.duplicate()
	ohne.erase("name_max")
	assert_str(String(_laden(_identitaet(), ohne).verstoss_a.art)).is_equal("feld_fehlt")
	assert_str(String(_laden(_identitaet(), _mit(VORGABEN, {"name_max": "vierundzwanzig"})).verstoss_a.art)) \
			.is_equal("nicht_ganzzahlig")
	assert_str(String(_laden(_identitaet(), _mit(VORGABEN, {"name_max": 24})).verstoss_a.art)).is_equal("nicht_ganzzahlig")


# ADR-0013 Entscheidung 2: eigener Rückfall je Gruppe
func test_ungueltiges_name_max_der_aktiven_datei_laesst_die_brennpunkte_werte_aktiv() -> void:
	var aktiv: Dictionary = _mit(VORGABEN, {"name_max": "15", "brennpunkt_max": "2"})

	var befund: LadeBefund = _laden(_identitaet(), VORGABEN, aktiv)

	assert_bool(befund.ist_gueltig()).is_true()
	assert_int(befund.protokoll.size()).is_equal(1)
	assert_int(befund.protokoll[0].stufe).is_equal(5)
	assert_str(String(befund.protokoll[0].feld)).is_equal("name_max")
	assert_int(befund.identitaet_stellschrauben.name_max).is_equal(24)
	assert_int(befund.brennpunkte_regeln.brennpunkt_max).is_equal(2)


func test_ungueltiger_brennpunkte_wert_der_aktiven_datei_laesst_name_max_aktiv() -> void:
	var aktiv: Dictionary = _mit(VORGABEN, {"name_max": "30", "leer_min_schiffe": "9"})

	var befund: LadeBefund = _laden(_identitaet(), VORGABEN, aktiv)

	assert_int(befund.protokoll.size()).is_equal(1)
	assert_str(String(befund.protokoll[0].feld)).is_equal("leer_min_schiffe")
	assert_int(befund.identitaet_stellschrauben.name_max).is_equal(30)
	assert_int(befund.brennpunkte_regeln.leer_min_schiffe).is_equal(2)


func test_fehlt_name_max_in_der_aktiven_datei_gilt_der_vorgabewert_mit_protokolleintrag() -> void:
	var aktiv: Dictionary = _mit(VORGABEN, {"brennpunkt_max": "2"})
	aktiv.erase("name_max")

	var befund: LadeBefund = _laden(_identitaet(), _mit(VORGABEN, {"name_max": "20"}), aktiv)

	assert_int(befund.protokoll.size()).is_equal(1)
	assert_str(String(befund.protokoll[0].art)).is_equal("feld_fehlt")
	assert_int(befund.identitaet_stellschrauben.name_max).is_equal(20)
	assert_int(befund.brennpunkte_regeln.brennpunkt_max).is_equal(2)


# Ohne Vorgaben entsteht kein Stellschrauben-Objekt: Die aktive Datei allein genügt nicht (Stufe 4).
func test_ohne_vorgaben_kein_stellschrauben_objekt() -> void:
	var befund: LadeBefund = _laden(_identitaet(), {}, VORGABEN)

	assert_int(befund.verstoss_a.stufe).is_equal(4)
	assert_object(befund.identitaet_stellschrauben).is_null()
	assert_object(_laden(_identitaet()).identitaet_stellschrauben).is_null()
