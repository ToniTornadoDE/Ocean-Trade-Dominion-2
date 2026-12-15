## Prüft die Modulhülle von Schiffe und Reisen am echten Kern (Schiffe Story 007, ADR-0005 §1, §4,
## §8, §13): Schlüssel, Arten, Anmeldung an dritter Stelle, Scan des Quelltexts.
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const WURZEL: String = "res://src/systeme/schiffe"
## Konkrete Fachsystem-Klassen anderer Systeme; im Quelltext von Schiffe verboten (ADR-0005 §8).
const FREMDE_KLASSEN: Array[String] = ["Liniennetz", "Fracht", "Engpass", "Wirtschaft",
		"Investitionen", "Identitaet", "Ki", "Ereignisse"]


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: SchiffeSystem


func _haus() -> SchiffeSystem:
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.pruefen(500, 1200, 6, 500, 10, 600)
	assert_bool(p.ok()).is_true()
	return SchiffeSystem.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))


# Baut den Kern; [param ordnung] ist die Reihenfolge der Registrierung (Indizes in SYSTEMORDNUNG).
func _bauen(starten: bool = true, umgekehrt: bool = false, ohne_apis: bool = false) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = _haus()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	if not ohne_apis:
		a.kern.api_anmelden(&"liniennetz", &"LiniennetzApi", LiniennetzFake.new())
		a.kern.api_anmelden(&"fracht", &"FrachtApi", FrachtFake.new())
		a.kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
	var vorgaben: Dictionary = {&"schiffe": a.haus, a.sz.termine.schluessel(): a.sz.termine}
	var systeme: Array[Fachsystem] = TestsystemeFabrik.testsysteme_alle(vorgaben)
	if umgekehrt:
		systeme.reverse()
	for system: Fachsystem in systeme:
		a.kern.modul_registrieren(system)
	if starten:
		assert_bool(a.kern.starten()).is_true()
	return a


func _dateien(ordner: String) -> Array[String]:
	var r: Array[String] = []
	for f: String in DirAccess.get_files_at(ordner):
		if f.ends_with(".gd"):
			r.append(ordner + "/" + f)
	for d: String in DirAccess.get_directories_at(ordner):
		r.append_array(_dateien(ordner + "/" + d))
	return r


func _code(datei: String) -> Array[String]:
	var zeilen: Array[String] = []
	for zeile: String in FileAccess.get_file_as_string(datei).split("\n"):
		zeilen.append(zeile.split("#")[0])
	return zeilen


# AC-12
func test_ac12_kommandoarten_genau_schiffszahl_setzen() -> void:
	var haus: SchiffeSystem = _haus()
	assert_array(haus.kommandoarten()).is_equal([&"schiffszahl_setzen"])
	assert_bool(haus.kommandoarten().has(&"schiff_anlegen")).is_false()


func test_ac12_api_kennt_kein_kommando_schiffszahl_setzen_mit_schiff_hafen_oder_abfahrt() -> void:
	var skript: GDScript = load("res://src/systeme/schiffe/api/schiffe_api.gd") as GDScript
	for m: Dictionary in skript.get_script_method_list():
		assert_str(str(m["name"])).is_not_equal("schiffszahl_setzen")


func test_ac12_fremdes_kommando_wird_abgelehnt_ohne_fehler() -> void:
	var a: Aufbau = _bauen()
	var k: Kommando = Kommando.new()
	k.art = &"irgendwas"
	assert_bool(a.haus.kommando_pruefen(k).angenommen).is_false()
	assert_int(a.kern.fehler_wert()).is_equal(0)


# Hülle
func test_huelle_schluessel_version_und_ereignisarten() -> void:
	var haus: SchiffeSystem = _haus()
	assert_str(String(haus.schluessel())).is_equal("schiffe")
	assert_int(haus.version()).is_equal(1)
	assert_array(haus.ereignisarten()).is_equal([&"liegezeit_ende", &"abfahrt", &"ankunft"])


func test_huelle_quelltext_ohne_phasen_und_ohne_kommandonummer() -> void:
	var treffer: Array[String] = []
	var re: RegEx = RegEx.create_from_string("\\b(10|20|30|40)\\b")
	for datei: String in [WURZEL + "/schiffe_system.gd", WURZEL + "/api/schiffe_api.gd"]:
		for zeile: String in _code(datei):
			if re.search(zeile) != null:
				treffer.append(datei + ": " + zeile)
	assert_array(treffer).is_empty()


func test_huelle_gegenprobe_phasenmuster_trifft() -> void:
	var re: RegEx = RegEx.create_from_string("\\b(10|20|30|40)\\b")
	assert_bool(re.search("const PHASE: int = 20") != null).is_true()
	assert_bool(re.search("var x: int = 200") == null).is_true()


# Anmeldung
func test_anmeldung_schiffe_steht_an_dritter_stelle_und_start_gelingt() -> void:
	var a: Aufbau = _bauen()
	assert_str(a.kern.startfehler()).is_empty()
	assert_int(Kern.SYSTEMORDNUNG.find(&"schiffe")).is_equal(2)
	assert_bool(a.kern.module_in_ordnung()[2] == a.haus).is_true()


func test_anmeldung_in_umgekehrter_reihenfolge_ordnet_gleich() -> void:
	var a: Aufbau = _bauen(true, true)
	assert_bool(a.kern.module_in_ordnung()[2] == a.haus).is_true()


func test_anmeldung_start_scheitert_bei_zweitem_modul_schiffe() -> void:
	var a: Aufbau = _bauen(false)
	a.kern.modul_registrieren(_haus())
	assert_bool(a.kern.starten()).is_false()


func test_anmeldung_start_scheitert_ohne_angemeldete_liniennetz_api() -> void:
	var a: Aufbau = _bauen(false, false, true)
	assert_bool(a.kern.starten()).is_false()


func test_anmeldung_api_und_umlauf_quelle_sind_nutzbar() -> void:
	var a: Aufbau = _bauen()
	assert_bool(a.haus.api() is SchiffeApi).is_true()
	assert_bool(a.haus.umlauf_quelle() is SchiffeUmlaufQuelle).is_true()
	a.haus.api().takt_geaendert(1)
	assert_int(a.kern.fehler_wert()).is_equal(0)
	# Seit Story 017 ist `kai_zugewiesen` an ein unbekanntes Schiff ein Fehlaufruf (E + 1).
	a.haus.api().kai_zugewiesen(8388608)
	assert_int(a.kern.fehler_wert()).is_equal(1)


func test_api_ist_abstrakt_mit_festen_methoden() -> void:
	var skript: GDScript = load("res://src/systeme/schiffe/api/schiffe_api.gd") as GDScript
	assert_bool(skript.is_abstract()).is_true()
	var erwartet: Dictionary = {"kai_zugewiesen": 1, "takt_geaendert": 1, "linie_aufgeloest": 1,
			"schiff_anlegen_pruefen": 3, "schiff_anlegen": 4}
	var gefunden: Dictionary = {}
	for m: Dictionary in skript.get_script_method_list():
		var name: String = str(m["name"])
		if erwartet.has(name):
			gefunden[name] = (m["args"] as Array).size()
	assert_dict(gefunden).is_equal(erwartet)


# Fehlaufruf über E, kein eigener Zähler
func test_fehlaufruf_zaehlt_in_e_ohne_eigenen_zaehler() -> void:
	var a: Aufbau = _bauen()
	var k: Kommando = Kommando.new()
	k.art = &"schiffszahl_setzen"
	k.besitzer = 1
	a.haus.kommando_anwenden(k)
	assert_int(a.kern.fehler_wert()).is_equal(1)
	assert_int(a.haus.fehlerzaehler()).is_equal(0)


# Scan
func test_scan_keine_konkrete_klasse_eines_anderen_fachsystems() -> void:
	var muster: Array[RegEx] = []
	for klasse: String in FREMDE_KLASSEN:
		muster.append(RegEx.create_from_string("\\b" + klasse + "\\b"))
	var dateien: Array[String] = _dateien(WURZEL)
	assert_bool(dateien.size() >= 3).is_true()
	var treffer: Array[String] = []
	for datei: String in dateien:
		for zeile: String in _code(datei):
			for re: RegEx in muster:
				if re.search(zeile) != null:
					treffer.append(datei + ": " + zeile)
	assert_array(treffer).is_empty()


func test_scan_gegenprobe_muster_trifft_fremde_klasse() -> void:
	var re: RegEx = RegEx.create_from_string("\\bLiniennetz\\b")
	assert_bool(re.search("var x: Liniennetz = null") != null).is_true()
	assert_bool(re.search("var x: LiniennetzApi = null") == null).is_true()
