## Prüft die Modulhülle von Fracht am echten Kern (Fracht Story 002, ADR-0005 §1, §5, §8, §13).
##
## Abweichung zum GDD und zur Story: Es gibt keinen eigenen Fehlerzähler F. Fehlaufrufe zählen
## über den FehlerPort in E des Kerns (ADR-0005 §13, Fracht Story 030).
extends GdUnitTestSuite

## Konkrete Fachsystem-Klassen anderer Systeme; im Quelltext von Fracht verboten (ADR-0005 §8).
const FREMDE_KLASSEN: Array[String] = ["Liniennetz", "Schiffe", "Engpass", "Wirtschaft",
		"Investitionen", "Identitaet", "Ki", "Ereignisse"]
const WURZEL: String = "res://src/systeme/fracht"


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Fracht


func _bauen(starten: bool = true) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var vorgaben: Dictionary = {&"fracht": a.haus, a.sz.termine.schluessel(): a.sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	a.kern.api_anmelden(&"fracht", &"FrachtApi", a.haus.api())
	a.kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
	a.kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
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


# AC-1
func test_ac1_anmeldung_schluessel_fracht_version_1_an_stelle_fracht() -> void:
	var a: Aufbau = _bauen()
	assert_str(a.kern.startfehler()).is_empty()
	assert_str(String(a.haus.schluessel())).is_equal("fracht")
	assert_int(a.haus.version()).is_equal(1)
	assert_bool(a.kern.module_in_ordnung()[Kern.SYSTEMORDNUNG.find(&"fracht")] == a.haus).is_true()


func test_ac1_start_scheitert_bei_zweitem_modul_fracht() -> void:
	var a: Aufbau = _bauen(false)
	a.kern.modul_registrieren(Fracht.new(KernEinstellungen.new(), FrachtRegeln.new()))
	assert_bool(a.kern.starten()).is_false()


func test_ac1_keine_kommandoart_und_vier_ereignisarten_nur_namen() -> void:
	var haus: Fracht = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	assert_array(haus.kommandoarten()).is_empty()
	assert_array(haus.ereignisarten()).is_equal(
			[&"nachfrage_wandel", &"fracht_entsteht", &"fracht_start", &"nachfrage_phase"])


func test_ac1_fremdes_kommando_wird_abgelehnt_ohne_fehler() -> void:
	var a: Aufbau = _bauen()
	var k: Kommando = Kommando.new()
	k.art = &"irgendwas"
	assert_bool(a.haus.kommando_pruefen(k).angenommen).is_false()
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-2
func test_ac2_api_ist_abstrakt_mit_fuenf_methoden_und_festen_parametern() -> void:
	var skript: GDScript = load("res://src/systeme/fracht/api/fracht_api.gd") as GDScript
	assert_bool(skript.is_abstract()).is_true()
	var erwartet: Dictionary = {"ladung_holen": 4, "ladung_abgeben": 2, "ladung_zurueck": 2,
			"linie_bedient": 2, "nachfrage_faktor": 3}
	var gefunden: Dictionary = {}
	for m: Dictionary in skript.get_script_method_list():
		var name: String = str(m["name"])
		if erwartet.has(name):
			gefunden[name] = (m["args"] as Array).size()
			assert_int((m["flags"] as int) & METHOD_FLAG_VARARG).is_equal(0)
	assert_dict(gefunden).is_equal(erwartet)
	assert_bool(_bauen().haus.api() is FrachtApi).is_true()


func test_ac2_api_ruempfe_aendern_nichts_und_melden_keinen_fehler() -> void:
	var a: Aufbau = _bauen()
	var api: FrachtApi = a.haus.api()
	assert_array(api.ladung_holen(1, 1, Linie.Richtung.HIN, 10)).is_empty()
	api.linie_bedient(1, true)
	assert_int(a.kern.fehler_wert()).is_equal(0)


func test_ac2_scan_keine_konkrete_klasse_eines_anderen_fachsystems() -> void:
	var muster: Array[RegEx] = []
	for klasse: String in FREMDE_KLASSEN:
		muster.append(RegEx.create_from_string("\\b" + klasse + "\\b"))
	var dateien: Array[String] = _dateien(WURZEL)
	assert_bool(dateien.size() >= 3).is_true()
	var treffer: Array[String] = []
	for datei: String in dateien:
		for zeile: String in FileAccess.get_file_as_string(datei).split("\n"):
			var code: String = zeile.split("#")[0]
			for re: RegEx in muster:
				if re.search(code) != null:
					treffer.append(datei + ": " + zeile)
	assert_array(treffer).is_empty()


func test_ac2_gegenprobe_scan_muster_trifft_fremde_klasse() -> void:
	var re: RegEx = RegEx.create_from_string("\\bLiniennetz\\b")
	assert_bool(re.search("var x: Liniennetz = null") != null).is_true()
	assert_bool(re.search("var x: LiniennetzApi = null") == null).is_true()


# AC-3 (angepasst: E über den Port statt eigenem Zähler F)
func test_ac3_fehlaufruf_zaehlt_in_e_und_nicht_in_f() -> void:
	var a: Aufbau = _bauen()
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_int(a.haus.fehlerzaehler()).is_equal(0)
	a.haus.fehler_melden(&"test", 7)
	assert_int(a.kern.fehler_wert()).is_equal(1)
	assert_int(a.haus.fehlerzaehler()).is_equal(0)


func test_ac3_zustand_meldet_ueber_denselben_port() -> void:
	var a: Aufbau = _bauen()
	a.haus.zustand().fehler_melden(&"test", 7)
	assert_int(a.kern.fehler_wert()).is_equal(1)


func test_ac3_ereignis_ohne_behandlung_ist_fehlaufruf_in_e() -> void:
	var a: Aufbau = _bauen()
	a.haus.ereignis_behandeln(Ereignis.new())
	assert_int(a.kern.fehler_wert()).is_equal(1)


func test_ac3_ohne_verlauf_geschieht_nichts() -> void:
	var haus: Fracht = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
	haus.fehler_melden(&"test", 1)
	assert_int(haus.fehlerzaehler()).is_equal(0)


func test_ac3_kopie_ist_unverdrahtet_und_meldet_nicht_in_das_original() -> void:
	var a: Aufbau = _bauen()
	a.haus.zustand().ladung_anlegen(1, 2, 10, 3, 1, 5)
	var kopie: Fracht = a.haus.kopieren() as Fracht
	assert_int(kopie.zustand().ladungen_anzahl()).is_equal(1)
	kopie.fehler_melden(&"test", 1)
	assert_int(a.kern.fehler_wert()).is_equal(0)
