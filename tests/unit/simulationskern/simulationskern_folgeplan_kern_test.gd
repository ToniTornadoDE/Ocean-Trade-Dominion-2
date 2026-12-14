## Story 056 AC-1 (S18-02): Der echte Kern meldet `ereignisphase_fehlt` über den FehlerPort, wenn ein angemeldetes
## System nach einem Ereignis eine Art ohne Phase plant: E steigt um 1, nichts wird eingereiht.
extends GdUnitTestSuite

const WELT_SEED: int = 20261214
const QUELLE: int = 7
const ART_X: StringName = &"x"
const ART_Y: StringName = &"y"
const PHASEN: Dictionary = {&"x": 10}

## Plant zuerst `x`; im Ereignis `x` kommt `y` (ohne Phase in den Regeldaten) zum Plan hinzu.
class PlanSystem extends TestSystemBasis:
	var plan: Array[Ereignis] = []
	var gelaufen: int = 0

	func ereignisarten() -> Array[StringName]:
		return [&"x", &"y"]

	func geplante_ereignisse() -> Array[Ereignis]:
		return plan

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		gelaufen += 1
		if ereignis.art == &"x":
			plan.append(ereignis_bauen(&"y", ereignis.zeit + 100, ereignis.quelle))

	static func ereignis_bauen(art: StringName, zeit: int, quelle: int) -> Ereignis:
		var e: Ereignis = Ereignis.new()
		e.art = art
		e.zeit = zeit
		e.quelle = quelle
		e.nummer = 0
		return e


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = WELT_SEED
	return g


func test_ac1_echter_kern_meldet_ereignisphase_fehlt_ueber_den_fehlerport() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var regeln: Regeldaten = Regeldaten.new(1, null, PHASEN)
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, regeln, null, KernEinstellungen.new())
	var system: PlanSystem = PlanSystem.new(&"schiffe")
	kern.ereignisplan_anmelden(&"schiffe")
	for s: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"schiffe": system}):
		kern.modul_registrieren(s)
	assert_bool(kern.starten()).is_true()
	var start_s: int = sz.uhr.jetzt_s()
	system.plan = [PlanSystem.ereignis_bauen(ART_X, start_s + 100, QUELLE)]
	assert_int(kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_int(kern.warteschlange().groesse()).is_equal(1)
	assert_int(kern.fehler_wert()).is_equal(0)
	sz.uhr.vorwaerts(150)
	kern.zeit_pruefen()
	var n: int = 0
	while kern.arbeit_offen() and n < 1000:
		kern.bild()
		n += 1
	assert_int(system.gelaufen).is_equal(1)
	assert_int(kern.fehler_wert()).is_equal(1)
	assert_str(String(kern.fehler_port().erste_art())).is_equal("ereignisphase_fehlt")
	assert_int(kern.fehler_port().erster_schluessel()).is_equal(QUELLE)
	assert_int(kern.warteschlange().groesse()).is_equal(0)
