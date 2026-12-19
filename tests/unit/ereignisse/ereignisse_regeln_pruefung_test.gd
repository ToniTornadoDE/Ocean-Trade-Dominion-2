## Prüft das Laden und die Prüfungen 1 bis 7 des Abschnitts `ereignisse` (Ereignisse Story 001; GDD AC-22 bis AC-24,
## Core Rules 5 und 6; ADR-0004 Abschnitte 5 und 6; TR-ereignisse-005).
extends GdUnitTestSuite

const EV_R0_PFAD: String = "res://tests/fixtures/ereignisse/ev_r0.json"
const BM0_PFAD: String = "res://tests/fixtures/brennpunkte/stellschrauben_bm0.json"
const SCHLUESSEL_REIHE: Array[String] = ["ernte", "hafenmesse", "hafenstreik", "handelsabkommen", "sturmsaison", "zollstreit"]


func _ev_r0() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(EV_R0_PFAD)) as Dictionary


# Wendet Änderungen [Anlass, Feld, Wert] an. Anlass "" ändert den Kopf, "*" alle Anlässe, "richtung:x" alle einer Richtung.
# Ein Wert null löscht das Feld im Kopf. "#2" wählt den zweiten Anlass.
func _aendern(ev: Dictionary, aenderungen: Array) -> Dictionary:
	for c: Array in aenderungen:
		var ziel: String = c[0]
		if ziel == "":
			if c[2] == null:
				ev.erase(c[1])
			else:
				ev[c[1]] = c[2]
			continue
		var liste: Array = ev["anlaesse"] as Array
		for i: int in liste.size():
			var a: Dictionary = liste[i] as Dictionary
			var trifft: bool = ziel == "*" or a["schluessel"] == ziel \
					or (ziel.begins_with("richtung:") and a["richtung"] == ziel.substr(9)) \
					or (ziel == "#2" and i == 1)
			if trifft:
				a[c[1]] = c[2]
	return ev


func _bundel(ev: Variant) -> String:
	var welt: Dictionary = AbdruckHelfer.mit_abdruck(WeltMini.daten())
	welt.erase("regeldaten_version")
	var b: Dictionary = {"regeldaten_version": "1", "welt": welt}
	if ev != null:
		b["ereignisse"] = AbdruckHelfer.mit_abdruck(ev as Dictionary)
	return JSON.stringify(b)


func _laden(ev: Variant, vorgaben: String = "", aktiv: String = "", fenster_max_s: int = 0) -> LadeBefund:
	var lader: RegeldatenLader = RegeldatenLader.new()
	if fenster_max_s > 0:
		lader.fenster_max_s = fenster_max_s
	return lader.laden(_bundel(ev), vorgaben, aktiv, "")


func _bm0_mit(horizont: String) -> String:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BM0_PFAD)) as Dictionary
	if horizont != "":
		# Der letzte Messpunkt der Prognose gleicht `horizont_s` (GDD Prognose, Tuning Knobs).
		d["horizont_s"] = horizont
		(d["messpunkte_s"] as Array)[(d["messpunkte_s"] as Array).size() - 1] = horizont
	return JSON.stringify(d)


func _pruefnummer(b: LadeBefund) -> int:
	if b.verstoss_a == null:
		return 0
	assert_that(b.verstoss_a.art).is_equal(Verstoss.ART_REGEL)
	return b.verstoss_a.pruefnummer


# Fixture EV-R0 ist gültig, trägt die Startliste in Schlüsselreihenfolge mit G = 100 und die Startwerte.
func test_ev_r0_wird_angenommen_und_gelesen() -> void:
	var b: LadeBefund = _laden(_ev_r0())
	assert_bool(b.ist_gueltig()).is_true()
	assert_array(b.protokoll).is_empty()
	var r: EreignisRegeln = b.ereignis_regeln
	assert_int(r.vorlauf_s).is_equal(176400)
	assert_int(r.nachlauf_s).is_equal(259200)
	assert_int(r.ereignis_takt_s).is_equal(86400)
	assert_int(r.streu_pm).is_equal(500)
	assert_int(r.gewicht_summe()).is_equal(100)
	assert_int(r.anlass_zahl()).is_equal(6)
	for i: int in 6:
		assert_str(r.anlass(i)["schluessel"] as String).is_equal(SCHLUESSEL_REIHE[i])
	assert_int(r.anlass(3)["gewicht"] as int).is_equal(10)
	assert_dict(r.anlass(6)).is_empty()


# Die Schlüsselreihenfolge hängt nicht von der Dateireihenfolge ab.
func test_anlassliste_folgt_der_schluesselreihenfolge() -> void:
	var ev: Dictionary = _ev_r0()
	(ev["anlaesse"] as Array).reverse()
	var r: EreignisRegeln = _laden(ev).ereignis_regeln
	for i: int in 6:
		assert_str(r.anlass(i)["schluessel"] as String).is_equal(SCHLUESSEL_REIHE[i])


# Der Abschnitt ist optional: ohne ihn bleiben die Regeldaten gültig.
func test_ohne_abschnitt_ereignisse_bleiben_die_regeldaten_gueltig() -> void:
	var b: LadeBefund = _laden(null)
	assert_bool(b.ist_gueltig()).is_true()
	assert_object(b.ereignis_regeln).is_null()


# AC-22: vorlauf_s gegen horizont_s 172 800 (Vorgabe) und die Obergrenze 604 800.
func test_ac22_vorlauf_grenzen(vorlauf: String, nummer: int,
		test_parameters: Array = [["172800", 1], ["172801", 0], ["604800", 0], ["604801", 1]]) -> void:
	var b: LadeBefund = _laden(_aendern(_ev_r0(), [["", "vorlauf_s", vorlauf]]))
	assert_int(_pruefnummer(b)).is_equal(nummer)
	assert_bool(b.ist_gueltig()).is_equal(nummer == 0)
	if nummer == 1:
		assert_object(b.regeln).is_null()
		assert_object(b.ereignis_regeln).is_null()
		assert_that(b.verstoss_a.feld).is_equal(&"vorlauf_s")


# AC-22 mit dem Wert aus dem Lader: ein anderer `horizont_vorgabe_s` verschiebt die untere Grenze.
func test_ac22_untere_grenze_folgt_der_vorgabe() -> void:
	var lader: RegeldatenLader = RegeldatenLader.new()
	lader.horizont_vorgabe_s = 176400
	assert_int(_pruefnummer(lader.laden(_bundel(_ev_r0()), "", "", ""))).is_equal(1)
	lader.horizont_vorgabe_s = 176399
	assert_bool(lader.laden(_bundel(_ev_r0()), "", "", "").ist_gueltig()).is_true()


# Regel 6, Fall 1: Die Vorgaben der Klasse B verletzen INV-2 gegen vorlauf_s: Regeldaten ungültig. Der Horizont kommt aus
# den Vorgaben (Prognose Story 002), darum meldet schon die Prüfung 1 von Ereignisse (Stufe 2) den Verstoß.
func test_vorgaben_mit_horizont_ab_vorlauf_sind_ladefehler() -> void:
	var b: LadeBefund = _laden(_ev_r0(), _bm0_mit("176400"), "", 176400)
	assert_bool(b.ist_gueltig()).is_false()
	assert_int(_pruefnummer(b)).is_equal(1)
	assert_that(b.verstoss_a.feld).is_equal(&"vorlauf_s")
	assert_bool(_laden(_ev_r0(), _bm0_mit("176399"), "", 176399).ist_gueltig()).is_true()


# Regel 6, Fall 2: Erst die aktive Datei verletzt INV-2: Die Gruppe Prognose wird abgelehnt, ihre Vorgaben gelten, ein
# Protokolleintrag. Die übrigen Gruppen (Brennpunkte) bleiben aktiv (eigener Rückfall je Gruppe).
func test_aktive_datei_mit_horizont_ab_vorlauf_wird_abgelehnt() -> void:
	var aktiv: Dictionary = JSON.parse_string(_bm0_mit("176400")) as Dictionary
	aktiv["brennpunkt_max"] = "2"
	var b: LadeBefund = _laden(_ev_r0(), _bm0_mit("172800"), JSON.stringify(aktiv))
	assert_bool(b.ist_gueltig()).is_true()
	assert_object(b.ereignis_regeln).is_not_null()
	assert_int(b.prognose_einstellungen.horizont_s).is_equal(172800)
	assert_int(b.brennpunkte_regeln.brennpunkt_max).is_equal(2)
	assert_int(b.protokoll.size()).is_equal(1)
	assert_int(b.protokoll[0].stufe).is_equal(5)
	assert_that(b.protokoll[0].art).is_equal(Verstoss.ART_INVARIANTE)
	assert_that(b.protokoll[0].feld).is_equal(WeltSchema.INV_VORLAUF)
	assert_str(b.protokoll[0].kennung).is_equal("vorlauf_s=176400 horizont_s=176400")


# Ohne Abschnitt `ereignisse` gilt INV-2 nicht: derselbe horizont_s ist dann kein Verstoß.
func test_horizont_ohne_abschnitt_ereignisse_ist_kein_verstoss() -> void:
	var b: LadeBefund = _laden(null, _bm0_mit("999999"), _bm0_mit("999999"), 999999)
	assert_bool(b.ist_gueltig()).is_true()
	assert_array(b.protokoll).is_empty()


# AC-23: genau eine Änderung an EV-R0, je Zeile der GDD-Tabelle ein Fall. Nummer 0 heißt angenommen.
func test_ac23_zeile(name: String, aenderungen: Array, erwartet: int,
		test_parameters: Array = [
			["2 Richtung steigt", [["ernte", "richtung", "steigt"]], 2],
			["2 hafenmesse f_min 1000", [["hafenmesse", "f_min", "1000"]], 2],
			["2 zollstreit f_max 1000", [["zollstreit", "f_max", "1000"]], 2],
			["2 hafenstreik f_min 700 f_max 500", [["hafenstreik", "f_min", "700"], ["hafenstreik", "f_max", "500"]], 2],
			["2 hafenstreik f_min 249 Schritt 1", [["hafenstreik", "f_min", "249"], ["hafenstreik", "f_schritt", "1"]], 2],
			["2 hafenstreik f_min 250", [["hafenstreik", "f_min", "250"]], 0],
			["2 ernte f_max 3000", [["ernte", "f_max", "3000"]], 0],
			["2 ernte f_max 3001 Schritt 1", [["ernte", "f_max", "3001"], ["ernte", "f_schritt", "1"]], 2],
			["3 hafenstreik f_schritt 30", [["hafenstreik", "f_schritt", "30"]], 3],
			["3 f_schritt 0", [["ernte", "f_schritt", "0"]], 3],
			["3 d_schritt 0", [["ernte", "d_schritt", "0"]], 3],
			["3 f_schritt 501", [["ernte", "f_schritt", "501"]], 3],
			["3 d_schritt 3599", [["hafenstreik", "d_schritt", "3599"]], 3],
			["3 d_schritt 86401", [["hafenstreik", "d_schritt", "86401"]], 3],
			["3 ernte f_schritt 400", [["ernte", "f_schritt", "400"]], 0],
			["3 hafenstreik d_schritt 43200", [["hafenstreik", "d_schritt", "43200"]], 0],
			["3 hafenstreik d_schritt 50000", [["hafenstreik", "d_schritt", "50000"]], 3],
			["3 d_min 64800", [["hafenstreik", "d_min", "64800"]], 3],
			["3 d_max 626400", [["hafenmesse", "d_max", "626400"]], 3],
			["4 Gewicht -1", [["ernte", "gewicht", "-1"]], 4],
			["4 alle Gewichte 0", [["*", "gewicht", "0"]], 4],
			["4 Schlüssel ernte doppelt", [["hafenmesse", "schluessel", "ernte"]], 4],
			["5 takt 21599", [["", "ereignis_takt_s", "21599"]], 5],
			["5 takt 259201", [["", "ereignis_takt_s", "259201"]], 5],
			["5 takt 21600 streu 900", [["", "ereignis_takt_s", "21600"], ["", "streu_pm", "900"]], 0],
			["5 streu 901", [["", "streu_pm", "901"]], 5],
			["6 nachlauf -1", [["", "nachlauf_s", "-1"]], 6],
			["6 nachlauf 0", [["", "nachlauf_s", "0"]], 0],
		]) -> void:
	var b: LadeBefund = _laden(_aendern(_ev_r0(), aenderungen))
	assert_int(_pruefnummer(b)).override_failure_message(name).is_equal(erwartet)
	assert_bool(b.ist_gueltig()).override_failure_message(name).is_equal(erwartet == 0)


# AC-23 Prüfung 6, Weltdaten ohne Hafen: Der Lader meldet leere Weltdaten schon in Stufe 2 (`tabelle_leer`),
# darum prüft dieser Fall die Prüfung direkt mit hafen_zahl 0 (die Weltdaten geben die Zahl der Häfen).
func test_ac23_pruefung_6_ohne_hafen() -> void:
	var warnungen: Array[Verstoss] = []
	var v: Verstoss = EreignisRegelnPruefung.pruefen(_ev_r0(), 172800, 0, warnungen)
	assert_int(v.pruefnummer).is_equal(6)
	assert_that(v.feld).is_equal(&"haefen")
	assert_object(EreignisRegelnPruefung.pruefen(_ev_r0(), 172800, 1, warnungen)).is_null()


# Der Verstoß nennt den Schlüssel des Anlasses und das Feld, und kein Wert wird korrigiert.
func test_verstoss_nennt_anlass_und_feld() -> void:
	var b: LadeBefund = _laden(_aendern(_ev_r0(), [["zollstreit", "f_max", "1000"]]))
	assert_that(b.verstoss_a.feld).is_equal(&"f_max")
	assert_str(b.verstoss_a.kennung).is_equal("zollstreit")
	assert_int(b.verstoss_a.stufe).is_equal(2)


# Erster Verstoß nach Prüfnummer: Prüfung 2 vor 4, Prüfung 1 vor allen.
func test_erster_verstoss_folgt_der_nummer() -> void:
	var zwei_und_vier: Array = [["ernte", "richtung", "steigt"], ["*", "gewicht", "0"]]
	assert_int(_pruefnummer(_laden(_aendern(_ev_r0(), zwei_und_vier)))).is_equal(2)
	zwei_und_vier.append(["", "vorlauf_s", "172800"])
	assert_int(_pruefnummer(_laden(_aendern(_ev_r0(), zwei_und_vier)))).is_equal(1)


# Formatfehler vor den Prüfungen: Feld fehlt, Zahl nicht ganzzahlig, Zahl roh, Liste leer.
func test_felder_und_grammatik() -> void:
	var fehlt: LadeBefund = _laden(_aendern(_ev_r0(), [["", "streu_pm", null]]))
	assert_that(fehlt.verstoss_a.art).is_equal(Verstoss.ART_FELD_FEHLT)
	var gebrochen: LadeBefund = _laden(_aendern(_ev_r0(), [["ernte", "f_min", "1300.5"]]))
	assert_that(gebrochen.verstoss_a.art).is_equal(Verstoss.ART_NICHT_GANZZAHLIG)
	assert_str(gebrochen.verstoss_a.kennung).is_equal("ernte")
	var ueberlauf: LadeBefund = _laden(_aendern(_ev_r0(), [["", "nachlauf_s", "99999999999999999999"]]))
	assert_that(ueberlauf.verstoss_a.art).is_equal(Verstoss.ART_BEREICH)
	var leer: Dictionary = _ev_r0()
	leer["anlaesse"] = []
	assert_that(_laden(leer).verstoss_a.art).is_equal(Verstoss.ART_TABELLE_LEER)
	var kein_text: LadeBefund = _laden(_aendern(_ev_r0(), [["ernte", "name_key", ""]]))
	assert_that(kein_text.verstoss_a.art).is_equal(Verstoss.ART_FELD_FEHLT)


# AC-24: ohne Flaute oder ohne Schub mit Gewicht > 0: angenommen, genau eine Warnung (Prüfung 7).
func test_ac24_warnung(richtung: String,
		test_parameters: Array = [["flaute"], ["schub"]]) -> void:
	var b: LadeBefund = _laden(_aendern(_ev_r0(), [["richtung:" + richtung, "gewicht", "0"]]))
	assert_bool(b.ist_gueltig()).is_true()
	assert_int(b.protokoll.size()).is_equal(1)
	assert_int(b.protokoll[0].pruefnummer).is_equal(7)
	assert_that(b.protokoll[0].art).is_equal(Verstoss.ART_REGEL)
	assert_object(b.ereignis_regeln).is_not_null()


# EV-R0 selbst erzeugt keine Warnung.
func test_ev_r0_ohne_warnung() -> void:
	assert_array(_laden(_ev_r0()).protokoll).is_empty()
