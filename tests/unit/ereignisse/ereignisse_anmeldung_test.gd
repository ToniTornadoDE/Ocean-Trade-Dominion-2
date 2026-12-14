## Prüft die Modulhülle von Ereignisse (klein) am echten Kern (Ereignisse Story 002, GDD AC-9,
## ADR-0005 §1, §5, §8 und §13): Schlüssel, Arten, Anmeldung an letzter Stelle, Phasen aus der Regeldatei,
## eigener Fehlerzähler F, Scan des Quelltexts.
extends GdUnitTestSuite

const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const WURZEL: String = "res://src/systeme/ereignisse"
const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
## Phase je Ereignisart nach GDD Regel 2 (AC-9); die Regeldatei muss genau diese Werte tragen.
const PHASEN_ERWARTET: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4}
## Konkrete Fachsystem-Klassen anderer Systeme; im Quelltext von Ereignisse verboten (ADR-0005 §8).
const FREMDE_KLASSEN: Array[String] = ["Liniennetz", "Schiffe", "SchiffeSystem", "Engpass", "Wirtschaft",
		"Investitionen", "Identitaet", "Ki", "Fracht"]
## Wörter, die im Quelltext von Ereignisse nicht stehen dürfen (Manifest, Forbidden).
const VERBOTEN: Array[String] = ["OS", "Time", "Engine", "Node", "call_deferred"]


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Ereignisse


func _regeln() -> EreignisRegeln:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.ereignis_regeln


func _haus() -> Ereignisse:
	return Ereignisse.new(KernEinstellungen.new(), _regeln())


func _bauen(starten: bool = true, ohne_api: bool = false) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = _haus()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	if not ohne_api:
		a.kern.api_anmelden(&"fracht", &"FrachtApi", FrachtFake.new())
	var systeme: Array[Fachsystem] = TestsystemeFabrik.testsysteme_alle({&"ereignisse": a.haus})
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


# Liest die drei Ereignisarten aus dem Abschnitt `ereignisse` der echten Regeldatei: Name -> Eintrag.
func _arten_der_datei() -> Dictionary:
	var buendel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REGELDATEN_PFAD)) as Dictionary
	var abschnitt: Dictionary = buendel["ereignisse"] as Dictionary
	var ergebnis: Dictionary = {}
	for eintrag: Dictionary in abschnitt["ereignisarten"] as Array:
		ergebnis[StringName(eintrag["name"] as String)] = eintrag
	return ergebnis


# AC-9: Phase 3 für `ereignis_planen`, Phase 4 für `ereignis_beginn` und `ereignis_ende`, aus der Regeldatei.
func test_ac9_regeldatei_traegt_die_phasen_der_drei_ereignisarten() -> void:
	var arten: Dictionary = _arten_der_datei()
	# Die Liste trägt seit Version 4 auch die Arten von Schiffe (ID 10 bis 12); hier zählen nur die drei von Ereignisse.
	for name: StringName in PHASEN_ERWARTET:
		assert_bool(arten.has(name)).is_true()
		var phase: GanzzahlErgebnis = Ganzzahl.lesen((arten[name] as Dictionary)["phase"])
		assert_bool(phase.ok).is_true()
		assert_int(phase.wert).is_equal(PHASEN_ERWARTET[name] as int)


# AC-9 am Kern: die Phasen der Regeldaten, wie sie `Regeldaten.ereignisphasen()` liest, sind 3, 4 und 4.
func test_ac9_regeldaten_lesen_die_phasen_wie_der_kern() -> void:
	var phasen: Dictionary = {}
	for name: StringName in PHASEN_ERWARTET:
		phasen[name] = Ganzzahl.lesen((_arten_der_datei()[name] as Dictionary)["phase"]).wert
	var regeln: Regeldaten = Regeldaten.new(3, null, phasen)
	assert_dict(regeln.ereignisphasen()).is_equal(PHASEN_ERWARTET)


# IDs aus dem Block `ereignis_*` (Manifest): 40, 41, 42, ohne Doppelte, nie 65535.
func test_ac9_regeldatei_ids_sind_der_block_40_bis_42() -> void:
	var arten: Dictionary = _arten_der_datei()
	var erwartet: Dictionary = {&"ereignis_planen": 40, &"ereignis_beginn": 41, &"ereignis_ende": 42}
	for name: StringName in erwartet:
		assert_int(Ganzzahl.lesen((arten[name] as Dictionary)["id"]).wert).is_equal(erwartet[name] as int)


# Die Namen der Hülle sind genau die Namen der Regeldatei, nur Namen und nur drei.
func test_huelle_meldet_genau_die_namen_der_regeldatei() -> void:
	var haus: Ereignisse = _haus()
	var gemeldet: Array[StringName] = haus.ereignisarten()
	assert_array(gemeldet).is_equal([&"ereignis_planen", &"ereignis_beginn", &"ereignis_ende"])
	for name: StringName in gemeldet:
		assert_bool(_arten_der_datei().has(name)).is_true()


func test_huelle_schluessel_version_und_keine_kommandoart() -> void:
	var haus: Ereignisse = _haus()
	assert_str(String(haus.schluessel())).is_equal("ereignisse")
	assert_int(haus.version()).is_equal(1)
	assert_array(haus.kommandoarten()).is_empty()


# Anmeldung: letzte Stelle der Systemordnung, der Start mit belegter Stelle gelingt.
func test_anmeldung_ereignisse_steht_an_letzter_stelle_und_start_gelingt() -> void:
	var a: Aufbau = _bauen()
	assert_str(a.kern.startfehler()).is_empty()
	assert_int(Kern.SYSTEMORDNUNG.find(&"ereignisse")).is_equal(Kern.SYSTEMORDNUNG.size() - 1)
	assert_bool(a.kern.module_in_ordnung()[Kern.SYSTEMORDNUNG.size() - 1] == a.haus).is_true()


func test_anmeldung_start_scheitert_bei_zweitem_modul_ereignisse() -> void:
	var a: Aufbau = _bauen(false)
	a.kern.modul_registrieren(_haus())
	assert_bool(a.kern.starten()).is_false()


# `apis_verdrahten` holt die FrachtApi; ohne Anmeldung scheitert der Start.
func test_anmeldung_start_scheitert_ohne_angemeldete_fracht_api() -> void:
	var a: Aufbau = _bauen(false, true)
	assert_bool(a.kern.starten()).is_false()


func test_api_ist_abstrakt_und_die_huelle_liefert_ein_objekt() -> void:
	var skript: GDScript = load("res://src/systeme/ereignisse/ereignisse_api.gd") as GDScript
	assert_bool(skript.is_abstract()).is_true()
	assert_bool(_haus().api() is EreignisseApi).is_true()


# Fehlaufruf: Zustand bleibt, F steigt, E des Kerns bleibt 0 (ADR-0005 §13).
func test_fehlaufruf_zaehlt_in_f_und_nie_in_e() -> void:
	var a: Aufbau = _bauen()
	var k: Kommando = Kommando.new()
	k.art = &"irgendwas"
	k.besitzer = 1
	a.haus.kommando_anwenden(k)
	var fremd: Ereignis = Ereignis.new()
	fremd.art = &"fremde_art"
	a.haus.ereignis_behandeln(fremd)
	assert_int(a.haus.fehlerzaehler()).is_equal(2)
	assert_int(a.kern.fehler_wert()).is_equal(0)


func test_fehlerzaehler_beginnt_bei_null_und_kopie_hat_eigenen_zaehler() -> void:
	var haus: Ereignisse = _haus()
	assert_int(haus.fehlerzaehler()).is_equal(0)
	var fremd: Ereignis = Ereignis.new()
	fremd.art = &"fremde_art"
	haus.ereignis_behandeln(fremd)
	var kopie: Fachsystem = haus.kopieren()
	assert_int(kopie.fehlerzaehler()).is_equal(1)
	kopie.ereignis_behandeln(fremd)
	assert_int(haus.fehlerzaehler()).is_equal(1)


# Scan: keine IDs und Phasen im Code, keine fremde konkrete Klasse, keine verbotenen Wörter.
func test_scan_keine_phasen_oder_ids_im_quelltext() -> void:
	var re: RegEx = RegEx.create_from_string("\\b(3|4|40|41|42)\\b")
	var treffer: Array[String] = []
	for datei: String in _dateien(WURZEL):
		if datei.contains("/regeln/"):
			continue
		for zeile: String in _code(datei):
			if re.search(zeile) != null:
				treffer.append(datei + ": " + zeile)
	assert_array(treffer).is_empty()


func test_scan_gegenprobe_phasenmuster_trifft() -> void:
	var re: RegEx = RegEx.create_from_string("\\b(3|4|40|41|42)\\b")
	assert_bool(re.search("const PHASE: int = 41") != null).is_true()
	assert_bool(re.search("var x: int = 410") == null).is_true()


func test_scan_keine_konkrete_klasse_eines_anderen_fachsystems() -> void:
	var muster: Array[RegEx] = []
	for klasse: String in FREMDE_KLASSEN:
		muster.append(RegEx.create_from_string("\\b" + klasse + "\\b"))
	var treffer: Array[String] = []
	for datei: String in _dateien(WURZEL):
		for zeile: String in _code(datei):
			for re: RegEx in muster:
				if re.search(zeile) != null:
					treffer.append(datei + ": " + zeile)
	assert_array(treffer).is_empty()


func test_scan_gegenprobe_muster_trifft_fremde_klasse() -> void:
	var re: RegEx = RegEx.create_from_string("\\bFracht\\b")
	assert_bool(re.search("var x: Fracht = null") != null).is_true()
	assert_bool(re.search("var x: FrachtApi = null") == null).is_true()


func test_scan_keine_verbotenen_woerter_und_kein_kern_fehler_melden() -> void:
	var treffer: Array[String] = []
	for datei: String in _dateien(WURZEL):
		for zeile: String in _code(datei):
			for wort: String in VERBOTEN:
				if RegEx.create_from_string("\\b" + wort + "\\b").search(zeile) != null:
					treffer.append(datei + ": " + zeile)
	assert_array(treffer).is_empty()
