## Weltdaten Story 029 (S19-09): Die echten Regeldaten tragen die Phasen der Fracht-Ereignisarten
## (AC-1, AC-2) und die Kostenprobe-Werte der Klasse B (AC-3).
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const KLASSE_B_PFAD: String = "res://assets/data/regeldaten/kern_klasse_b.json"
const WELT_SEED: int = 20261214


func _echte_regeln() -> Regeldaten:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund.regeln


func _kern(regeln: Regeldaten, haus: Fracht) -> Kern:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, regeln, null, KernEinstellungen.new())
	kern.ereignisplan_anmelden(&"fracht")
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"fracht": haus}):
		kern.modul_registrieren(system)
	kern.api_anmelden(&"fracht", &"FrachtApi", haus.api())
	kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
	kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	return kern


# AC-1: Die Arten mit Phase stehen in der Datei (ADR-0005 §5: nachfrage_wandel 5, fracht_entsteht 10).
func test_ac1_phasen_der_fracht_ereignisarten_stehen_in_den_regeldaten() -> void:
	var phasen: Dictionary = _echte_regeln().ereignisphasen()
	assert_int(phasen.get(&"nachfrage_wandel", -1) as int).is_equal(5)
	assert_int(phasen.get(&"fracht_entsteht", -1) as int).is_equal(10)


# AC-2: Start über den Kern mit den echten Regeldaten meldet kein `ereignisphase_fehlt` (E bleibt 0).
func test_ac2_start_mit_echten_regeldaten_meldet_keine_fehlende_phase() -> void:
	var haus: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	var regionen: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		regionen[h] = FnWelt12.region(h)
	haus.regionen_setzen(regionen)
	var kern: Kern = _kern(_echte_regeln(), haus)
	assert_bool(kern.starten()).is_true()
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = WELT_SEED
	assert_int(kern.welt_gruenden(g)).is_greater_equal(0)
	assert_int(kern.fehler_wert()).is_equal(0)
	var n: int = 0
	for e: Ereignis in kern.warteschlange().eintraege_kopieren():
		if e.art == Fracht.EREIGNIS_FRACHT_ENTSTEHT or e.art == Fracht.EREIGNIS_NACHFRAGE_WANDEL:
			n += 1
	assert_int(n).is_equal(FnWelt12.ANZAHL + 1)


# AC-3: Die Klasse-B-Datei trägt `messschwelle_us` und `c_max_us`; der Kern baut damit die Kostensonde.
func test_ac3_kostenprobe_werte_stehen_in_den_echten_daten_und_der_kern_baut_die_sonde() -> void:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KLASSE_B_PFAD)) as Dictionary
	var b: Dictionary = daten["klasse_b"] as Dictionary
	assert_bool(Ganzzahl.lesen(b.get("messschwelle_us")).ok).is_true()
	assert_bool(Ganzzahl.lesen(b.get("c_max_us")).ok).is_true()
	var haus: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	var kern: Kern = _kern(_echte_regeln(), haus)
	# Der Kern nimmt nur einen vollständigen Block; die übrigen Werte kommen aus der Kern-Fixture, die zwei
	# Kostenprobe-Werte aus der echten Datei überschreiben deren Stand-in.
	var voll: Dictionary = ((JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary)["klasse_b"] as Dictionary).duplicate()
	voll["messschwelle_us"] = b["messschwelle_us"]
	voll["c_max_us"] = b["c_max_us"]
	assert_bool(kern.klasse_b_uebernehmen(voll)).is_true()
	assert_object(kern.kosten_sonde()).is_not_null()
