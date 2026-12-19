## Prüft den Produktionsstart über die Hauptszene (einstieg/001, Befunde B2, B23, B32): `Host._ready` baut die
## Eingaben aus `assets/data/`, setzt `systeme_starten` und startet genau einmal. Der Test ersetzt nur Uhr, Speicher,
## Scheibenwerte und Kern-Fabrik über [member Host.eingaben_anpassen]; Systeme, Startweg und Regeldaten sind echt.
## Offen (Gerät): Screenshot-Nachweis der Hauptszene im Browser (Playwright), nicht Teil dieses Tests.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const SCHEIBEN_ANZAHL: int = 12


## Kern, der Start, Plananmeldungen und Modulabfragen zählt.
class ZaehlKern extends Kern:
	var start_aufrufe: int = 0
	var ereignisse_plan_aufrufe: int = 0
	var bild_aufrufe: int = 0

	func starten() -> bool:
		start_aufrufe += 1
		return super.starten()

	# Nur `Startweg.vor_start` meldet den Plan `ereignisse` an.
	func ereignisplan_anmelden(schluessel: StringName) -> void:
		if schluessel == &"ereignisse":
			ereignisse_plan_aufrufe += 1
		super.ereignisplan_anmelden(schluessel)

	func bild() -> void:
		bild_aufrufe += 1
		super.bild()


var _kern: ZaehlKern = null
var _kern_fabrik_aufrufe: int = 0
var _speicher: FakeSpeicher = null
var _uhr_us: int = 0


var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_kern = null
	_kern_fabrik_aufrufe = 0
	_speicher = FakeSpeicher.new()
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _kern_fabrik(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
	_kern_fabrik_aufrufe += 1
	_kern = ZaehlKern.new(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)
	return _kern


func _scheiben_werte() -> HostScheiben.Werte:
	return HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))


## Haken des Tests: Fake-Uhr, Fake-Speicher, Scheibenwerte der Fixture, Zähl-Kern, Tags ohne `web`.
func _anpassen(e: Host.Eingaben) -> void:
	e.uhr_quelle = func() -> float: return UHR_START_S
	e.scheiben_zeit = func() -> int:
		_uhr_us += 1000
		return _uhr_us
	e.scheibe_uhr = func() -> int:
		_uhr_us += 1000
		return _uhr_us
	e.tag_quelle = func(_name: StringName) -> bool: return false
	e.scheiben_werte = _scheiben_werte()
	e.speicher = _speicher
	e.kern_fabrik = _kern_fabrik
	e.fehler_senke = func(_art: StringName) -> void: pass
	e.max_fps_schnittstelle = HostTakt.MaxFps.new()


## Hängt die Hauptszene in den Baum; `_ready` startet. [param manipulieren] ändert die Eingaben noch.
func _hauptszene(manipulieren: Callable = Callable()) -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		_anpassen(e)
		if manipulieren.is_valid():
			manipulieren.call(e)
	add_child(host)
	return auto_free(host)


# AC-1: `_ready` baut die Eingaben aus den Dateien, setzt den Schalter und startet genau einmal.
func test_ac1_produktions_eingaben_kommen_aus_den_dateien_und_setzen_den_schalter() -> void:
	var host: Host = auto_free(load(HOST_SZENE).instantiate())
	var e: Host.Eingaben = host.produktions_eingaben()
	assert_bool(e.systeme_starten).is_true()
	assert_str(e.regeldaten_roh).is_equal(FileAccess.get_file_as_string("res://assets/data/regeldaten/regeldaten.json"))
	assert_str(e.vorgaben_roh).is_equal(FileAccess.get_file_as_string("res://assets/data/stellschrauben/vorgaben.json"))
	assert_str(e.stellschrauben_roh).is_equal(FileAccess.get_file_as_string("res://assets/data/stellschrauben/stellschrauben.json"))
	assert_str(e.darstellung_roh).is_equal(FileAccess.get_file_as_string("res://assets/data/darstellung/weltkarte.json"))
	assert_str(e.kern_klasse_b_roh).is_equal(HostKlasseB.laden())
	assert_str(e.kern_klasse_b_roh).is_not_empty()
	assert_object(e.speicher).is_not_null()


func test_ac1_ready_startet_genau_einmal_auch_nach_erneutem_einhaengen() -> void:
	var host: Host = _hauptszene()
	assert_int(_kern_fabrik_aufrufe).is_equal(1)
	remove_child(host)
	add_child(host)
	assert_int(_kern_fabrik_aufrufe).is_equal(1)
	host._ready()
	assert_int(_kern_fabrik_aufrufe).is_equal(1)
	assert_int(_kern.start_aufrufe).is_equal(1)


func test_ac1_nur_host_setzt_systeme_starten_in_src() -> void:
	var treffer: Array[String] = []
	_scannen("res://src", treffer)
	assert_array(treffer).is_equal(["res://src/host/host.gd"])


func _scannen(pfad: String, treffer: Array[String]) -> void:
	for unter: String in DirAccess.get_directories_at(pfad):
		_scannen(pfad + "/" + unter, treffer)
	for datei: String in DirAccess.get_files_at(pfad):
		if not datei.ends_with(".gd"):
			continue
		for zeile: String in FileAccess.get_file_as_string(pfad + "/" + datei).split("\n"):
			var t: String = zeile.strip_edges()
			if not t.begins_with("#") and t.contains("systeme_starten =") and not t.contains("var systeme_starten"):
				treffer.append(pfad + "/" + datei)
				break


# AC-2: Über die Hauptszene sind alle Stellen angemeldet, Kern und Startweg liefen je einmal, E bleibt 0.
func test_ac2_hauptszene_startet_alle_stellen_und_e_bleibt_null() -> void:
	var host: Host = _hauptszene()
	var erg: Host.Ergebnis = host.start_ergebnis()
	assert_object(erg).is_not_null()
	assert_str(String(erg.fehler)).is_empty()
	assert_str(host.startmeldung()).is_empty()
	var module: Array[Fachsystem] = erg.kern.module_in_ordnung()
	assert_int(module.size()).is_equal(Kern.SYSTEMORDNUNG.size())
	for i: int in Kern.SYSTEMORDNUNG.size():
		assert_str(String(module[i].schluessel())).is_equal(String(Kern.SYSTEMORDNUNG[i]))
	assert_int(_kern.start_aufrufe).is_equal(1)
	# vor_start: der Plan `ereignisse` wird nur dort angemeldet.
	assert_int(_kern.ereignisse_plan_aufrufe).is_equal(1)
	assert_int(erg.startweg_vor_aufrufe).is_equal(1)
	assert_int(erg.startweg_nach_aufrufe).is_equal(1)
	# nach_start: Fracht kennt die Weltdaten erst durch den Startweg.
	var fracht: Fracht = _system(module, &"fracht") as Fracht
	assert_object(fracht._wegplan.welt()).is_same(erg.befund.regeln.welt)
	for _i: int in SCHEIBEN_ANZAHL:
		host._process(0.016)
	assert_int(_kern.bild_aufrufe).is_greater_equal(10)
	assert_int(_kern.fehler_wert()).is_equal(0)


func _system(module: Array[Fachsystem], schluessel: StringName) -> Fachsystem:
	for s: Fachsystem in module:
		if s.schluessel() == schluessel:
			return s
	return null


# AC-3: Echte Regeldaten, `HostSysteme.bauen`, echter Kern: Start angenommen, kein Ereignis vor der Laufzeit.
func test_ac3_echter_kern_nimmt_alle_systeme_an_und_plant_nichts_vor_der_laufzeit() -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_int(a.kern.module_in_ordnung().size()).is_equal(Kern.SYSTEMORDNUNG.size())
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_bool(a.gruenden()).is_true()
	a.bestuecken()
	a.live(7 * 86400, 3600)
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_str(String(a.kern.erster_fehler_art())).is_not_equal(String(Wirtschaft.FEHLER_FLOTTE_ZEIT))
	for ereignis: Ereignis in a.kern.warteschlange().eintraege_kopieren():
		assert_int(ereignis.zeit).is_greater_equal(EchterKernAufbau.UHR_START_S)


# AC-4: Beschädigte Regeldaten: keine Systeme, kein Kernstart, Wortlaut der Meldung, Speicher unberührt.
func test_ac4_beschaedigte_regeldaten_bauen_keine_systeme() -> void:
	var host: Host = _hauptszene(func(e: Host.Eingaben) -> void:
		e.regeldaten_roh = e.regeldaten_roh.replace("\"welt\"", "\"weltx\""))
	var erg: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(erg.fehler)).is_equal(String(Host.FEHLER_DATEN))
	assert_str(host.startmeldung()).starts_with("Spieldaten beschädigt")
	assert_str(host.startmeldung()).is_equal(Host.MELDUNG_DATEN_BESCHAEDIGT)
	assert_object(erg.kern).is_null()
	assert_int(_kern_fabrik_aufrufe).is_equal(0)
	assert_object(_kern).is_null()
	assert_int(_speicher.offene_auftraege()).is_equal(0)
	assert_int(_speicher.journal_anzahl()).is_equal(0)
	assert_int(_speicher.gespeicherte_generation()).is_equal(0)


# AC-1: Die Scheibenwerte der Produktion liegen unter `assets/data/host/` und sind gültig.
func test_ac1_scheibenwerte_der_produktion_sind_lesbar() -> void:
	var w: HostScheiben.Werte = HostScheiben.Werte.laden()
	assert_object(w).is_not_null()
	assert_int(w.frame_us).is_equal(16667)
	assert_int(w.budget_max_us).is_equal(10000)


# AC-4 (Prüfung des Defekts): "welt" -> "weltx" ist wirklich ein Klasse-A-Verstoß, nicht nur ein leerer Start.
func test_ac4_defekt_meldet_verstoss_der_klasse_a() -> void:
	var host: Host = _hauptszene(func(e: Host.Eingaben) -> void:
		e.regeldaten_roh = e.regeldaten_roh.replace("\"welt\"", "\"weltx\""))
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_DATEN))
	assert_object(host.start_ergebnis().verstoss).is_not_null()


# Fehlende Pflichtdatei: eigener Grund "Datei fehlt: <pfad>", nicht "Spieldaten beschädigt"; kein Kern, Speicher unberührt.
func test_fehlende_pflichtdatei_scheitert_mit_eigenem_grund() -> void:
	var faelle: Dictionary = {
		Host.PFAD_VORGABEN: func(e: Host.Eingaben) -> void: e.vorgaben_roh = "",
		Host.PFAD_STELLSCHRAUBEN: func(e: Host.Eingaben) -> void: e.stellschrauben_roh = "",
		Host.PFAD_DARSTELLUNG: func(e: Host.Eingaben) -> void: e.darstellung_roh = "",
		Host.PFAD_REGELDATEN: func(e: Host.Eingaben) -> void: e.regeldaten_roh = "",
	}
	for pfad: String in faelle:
		_kern_fabrik_aufrufe = 0
		var host: Host = _hauptszene(faelle[pfad])
		var erg: Host.Ergebnis = host.start_ergebnis()
		assert_str(String(erg.fehler)).is_equal(String(Host.FEHLER_DATEI_FEHLT))
		assert_str(erg.fehler_grund).is_equal("Datei fehlt: %s" % pfad)
		assert_str(host.startmeldung()).is_not_equal(Host.MELDUNG_DATEN_BESCHAEDIGT)
		assert_object(erg.kern).is_null()
		assert_int(_kern_fabrik_aufrufe).is_equal(0)
		assert_int(_speicher.journal_anzahl()).is_equal(0)


# Der HostTakt läuft im Spiel (host_werte_roh gesetzt), über die Fake-Schnittstelle und ohne Wirkung auf die Engine.
func test_host_takt_entsteht_aus_host_werten() -> void:
	var host: Host = _hauptszene()
	assert_object(host.start_ergebnis().takt).is_not_null()
	assert_int(Engine.max_fps).is_equal(_max_fps_vorher)
