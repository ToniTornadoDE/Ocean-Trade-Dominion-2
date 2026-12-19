## Prüft den echten Spielstart über [method Host.starten] (host/026): alle 9 Stellen der Systemordnung mit
## Klassen aus `src/`, Regeldaten nur aus dem [LadeBefund], genau ein Start über [HostStart], Wirtschaft verdrahtet.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const DATEN: String = "res://assets/data/"
const UHR_START_S: int = 1_700_000_000


## Kern, der die Aufrufe von `starten` zählt.
class ZaehlKern extends Kern:
	var start_aufrufe: int = 0

	func starten() -> bool:
		start_aufrufe += 1
		return super.starten()


var _kern: ZaehlKern = null


func _kern_fabrik(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
	_kern = ZaehlKern.new(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)
	return _kern


func _werte() -> HostScheiben.Werte:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SCHEIBEN))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _eingaben(mit_systemen: bool = true) -> Host.Eingaben:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = FileAccess.get_file_as_string(DATEN + "regeldaten/regeldaten.json")
	e.vorgaben_roh = FileAccess.get_file_as_string(DATEN + "stellschrauben/vorgaben.json")
	e.stellschrauben_roh = FileAccess.get_file_as_string(DATEN + "stellschrauben/stellschrauben.json")
	e.darstellung_roh = FileAccess.get_file_as_string(DATEN + "darstellung/weltkarte.json")
	e.scheiben_werte = _werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return UHR_START_S
	e.tag_quelle = func(_name: StringName) -> bool: return false
	e.kern_fabrik = _kern_fabrik
	e.systeme_starten = mit_systemen
	e.unicode_tabellen_roh = FileAccess.get_file_as_string(UnicodeNamen.PFAD_TABELLEN)
	e.kern_klasse_b_roh = HostKlasseB.laden()
	return e


func _host() -> Host:
	return auto_free(load(HOST_SZENE).instantiate())


func _feld(objekt: Object, name: StringName) -> Object:
	return objekt.get(name) as Object


# AC-1: Alle 9 Stellen sind mit Klassen aus `src/` besetzt, E bleibt 0, `ereignisphase_fehlt` gibt es nicht.
func test_ac1_neun_stellen_mit_echten_klassen_e_bleibt_null() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben())
	assert_str(String(e.fehler)).is_empty()
	var module: Array[Fachsystem] = e.kern.module_in_ordnung()
	assert_int(module.size()).is_equal(Kern.SYSTEMORDNUNG.size())
	for i: int in Kern.SYSTEMORDNUNG.size():
		assert_str(String(module[i].schluessel())).is_equal(String(Kern.SYSTEMORDNUNG[i]))
		assert_str((module[i].get_script() as Script).resource_path).starts_with("res://src/")
	assert_int(e.kern.fehler_wert()).is_equal(0)


# AC-2: Die Regeldaten-Objekte der Systeme sind genau die Objekte des Befunds.
func test_ac2_regeldaten_stammen_aus_dem_befund() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben())
	var b: LadeBefund = e.befund
	var nach: Dictionary = {}
	for modul: Fachsystem in e.kern.module_in_ordnung():
		nach[modul.schluessel()] = modul
	assert_object(_feld(nach[&"liniennetz"], &"_regeldaten")).is_same(b.liniennetz_regeldaten)
	assert_object(_feld(nach[&"schiffe"], &"_regeldaten")).is_same(b.schiffe_regeldaten)
	assert_object(_feld(nach[&"engpass"], &"_regeldaten")).is_same(b.engpass_regeldaten)
	assert_object(_feld(nach[&"fracht"], &"_regeln")).is_same(b.fracht_regeln)
	assert_object(_feld(nach[&"wirtschaft"], &"_regeldaten")).is_same(b.wirtschaft_regeldaten)
	assert_object(_feld(nach[&"identitaet"], &"_regeldaten")).is_same(b.identitaet_regeldaten)
	assert_object(_feld(nach[&"ereignisse"], &"_regeln")).is_same(b.ereignis_regeln)


# AC-3: Genau ein Start über HostStart; scheitert er, gilt host/024 AC-3 (Fehlerart, kein zweiter Aufruf).
func test_ac3_genau_ein_kernstart() -> void:
	_host().starten(_eingaben())
	assert_int(_kern.start_aufrufe).is_equal(1)


func test_ac3_scheiternder_start_setzt_fehlerart_und_e_bleibt_null() -> void:
	var arten: Array[StringName] = []
	var ein: Host.Eingaben = _eingaben()
	ein.fehler_senke = func(art: StringName) -> void: arten.append(art)
	ein.regeldaten_roh = ein.regeldaten_roh.replace("\"welt\"", "\"weltx\"")
	var e: Host.Ergebnis = _host().starten(ein)
	assert_str(String(e.fehler)).is_not_empty()
	assert_array(arten).has_size(1)


# AC-4: Kein Verweis auf `tests/support` in `src/`.
func test_ac4_src_importiert_nichts_aus_tests_support() -> void:
	var treffer: Array[String] = []
	_scannen("res://src", treffer)
	assert_array(treffer).is_empty()


func _scannen(pfad: String, treffer: Array[String]) -> void:
	for unter: String in DirAccess.get_directories_at(pfad):
		_scannen(pfad + "/" + unter, treffer)
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd") and FileAccess.get_file_as_string(pfad + "/" + datei).contains("tests/support"):
			treffer.append(pfad + "/" + datei)


# AC-6: Wirtschaft ist angemeldet: Fracht und Engpass halten dieselbe Api wie die Wirtschaft; E bleibt 0.
func test_ac6_wirtschaft_ist_verdrahtet() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben())
	var nach: Dictionary = {}
	for modul: Fachsystem in e.kern.module_in_ordnung():
		nach[modul.schluessel()] = modul
	var api: WirtschaftApi = (nach[&"wirtschaft"] as Wirtschaft).api()
	assert_object(api).is_not_null()
	assert_object(_feld(nach[&"fracht"], &"_wirtschaft")).is_same(api)
	assert_object(_feld(nach[&"engpass"], &"_wirtschaft")).is_same(api)
	assert_int(e.kern.fehler_wert()).is_equal(0)
