## Prüft Story 053: Doppelte Kommando- und Ereignisarten lassen den Start scheitern
## (ADR-0005, Kommandoarten). Der Kern prüft vor jeder Verdrahtung und nennt Art und beide Systeme.
extends GdUnitTestSuite


## Testsystem mit frei wählbaren Arten.
class ArtenSystem extends TestSystemBasis:
	var _kommando: Array[StringName]
	var _ereignis: Array[StringName]

	func _init(schluessel_: StringName, kommando: Array[StringName], ereignis: Array[StringName]) -> void:
		super._init(schluessel_)
		_kommando = kommando
		_ereignis = ereignis

	func kommandoarten() -> Array[StringName]:
		return _kommando

	func ereignisarten() -> Array[StringName]:
		return _ereignis


func _kern() -> Kern:
	return Kern.new(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(),
			null, KernEinstellungen.new())


func _mit(vorgaben: Dictionary) -> Kern:
	var kern: Kern = _kern()
	for s: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(s)
	return kern


# AC-1
func test_ac1_doppelte_kommandoart_laesst_start_scheitern() -> void:
	var a: ArtenSystem = ArtenSystem.new(&"liniennetz", [&"doppelt"] as Array[StringName], [] as Array[StringName])
	var b: ArtenSystem = ArtenSystem.new(&"fracht", [&"doppelt"] as Array[StringName], [] as Array[StringName])
	var kern: Kern = _mit({&"liniennetz": a, &"fracht": b})

	assert_bool(kern.starten()).is_false()
	var fehler: String = kern.startfehler()
	assert_str(fehler).contains("doppelt")
	assert_str(fehler).contains("liniennetz")
	assert_str(fehler).contains("fracht")
	assert_int(kern.module_in_ordnung().size()).is_equal(0)


# AC-2
func test_ac2_doppelte_ereignisart_laesst_start_scheitern() -> void:
	var a: ArtenSystem = ArtenSystem.new(&"schiffe", [] as Array[StringName], [&"tick"] as Array[StringName])
	var b: ArtenSystem = ArtenSystem.new(&"wirtschaft", [] as Array[StringName], [&"tick"] as Array[StringName])
	var kern: Kern = _mit({&"schiffe": a, &"wirtschaft": b})

	assert_bool(kern.starten()).is_false()
	var fehler: String = kern.startfehler()
	assert_str(fehler).contains("Ereignisart tick")
	assert_str(fehler).contains("schiffe")
	assert_str(fehler).contains("wirtschaft")
	assert_int(kern.module_in_ordnung().size()).is_equal(0)


func test_gleiche_art_als_kommando_und_ereignis_ist_erlaubt() -> void:
	var a: ArtenSystem = ArtenSystem.new(&"liniennetz", [&"x"] as Array[StringName], [] as Array[StringName])
	var b: ArtenSystem = ArtenSystem.new(&"fracht", [] as Array[StringName], [&"x"] as Array[StringName])
	var kern: Kern = _mit({&"liniennetz": a, &"fracht": b})

	assert_bool(kern.starten()).is_true()


# AC-3
func test_ac3_produktive_systeme_starten_in_jeder_anmeldereihenfolge() -> void:
	for umgekehrt: bool in [false, true]:
		var kern: Kern = _kern()
		var fracht: Fracht = Fracht.new(KernEinstellungen.new(), FrachtRegeln.new())
		var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen([86400, 43200, 28800, 21600] as Array[int], 4, 12, 6, 250)
		var sp: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.pruefen(500, 1200, 6, 500, 10, 600)
		var besitzer: Array[int] = [2, 1]
		var liniennetz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
		var schiffe: SchiffeSystem = SchiffeSystem.new(KernEinstellungen.new(), sp.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
		var wirtschaft: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
				WeltdatenW1.new(), SrLesesichtDouble.new(), besitzer)
		var systeme: Array[Fachsystem] = TestsystemeFabrik.testsysteme_alle({
			&"liniennetz": liniennetz, &"schiffe": schiffe, &"fracht": fracht, &"wirtschaft": wirtschaft})
		if umgekehrt:
			systeme.reverse()
		for s: Fachsystem in systeme:
			kern.modul_registrieren(s)
		kern.api_anmelden(&"fracht", &"FrachtApi", fracht.api())
		kern.api_anmelden(&"liniennetz", &"LiniennetzApi", liniennetz.api())
		kern.api_anmelden(&"schiffe", &"SchiffeApi", schiffe.api())
		kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
		kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())

		assert_bool(kern.starten()).is_true()
		assert_str(kern.startfehler()).is_empty()
