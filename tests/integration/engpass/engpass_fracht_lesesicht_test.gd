## Engpass Story 036: `wartend_b` der Paarsicht kommt im echten Kern aus der Lesesicht `fracht` des
## [LesesichtRegister] (ADR-0005 §3 und §7); ohne Sicht meldet Engpass einen benannten Fehler (E + 1).
extends GdUnitTestSuite

const HAFEN: int = 1
const BESITZER: int = 1
const PHASEN: Dictionary = {&"nachfrage_wandel": 5, &"fracht_entsteht": 10, &"fracht_start": 20,
		&"nachfrage_phase": 30}


## Double der [SchiffeApi]: nimmt nur Rückrufe auf.
class SchiffeDouble extends SchiffeApi:
	func kai_zugewiesen(_schiff: int) -> void:
		return

	func takt_geaendert(_linie: int) -> void:
		return

	func linie_aufgeloest(_linie: int) -> void:
		return

	func schiff_anlegen_pruefen(_besitzer: int, _hafen: int, _klasse: int) -> PruefErgebnis:
		return PruefErgebnis.new()

	func schiff_anlegen(_quelle: int, _besitzer: int, _hafen: int, _klasse: int) -> void:
		return


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Engpass
	var fracht: Fracht = null


func _engpass() -> Engpass:
	var p: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(14400, 600, 60, 1200, 6, 300, 120)
	assert_bool(p.ok()).is_true()
	return Engpass.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))


# Echter Kern mit echtem Engpass; `mit_fracht` false lässt die Stelle `fracht` ein Testsystem ohne Lesesicht belegen.
func _bauen(mit_fracht: bool) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.haus = _engpass()
	var vorgaben: Dictionary = {&"engpass": a.haus}
	if mit_fracht:
		a.fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
		vorgaben[&"fracht"] = a.fracht
	var regeln: Regeldaten = Regeldaten.new(1, null, PHASEN)
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, regeln, null, KernEinstellungen.new())
	if mit_fracht:
		a.kern.ereignisplan_anmelden(&"fracht")
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	a.kern.api_anmelden(&"schiffe", &"SchiffeApi", SchiffeDouble.new())
	a.kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	a.kern.api_anmelden(&"engpass", &"EngpassApi", a.haus.api())
	var ok: bool = a.kern.starten()
	assert_str(a.kern.startfehler()).is_empty()
	assert_bool(ok).is_true()
	assert_int(a.kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	return a


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HAFEN
	g.welt_seed = 20261215
	return g


func _ladung_legen(a: Aufbau, menge: int) -> void:
	a.fracht.zustand().ladung_anlegen(HAFEN, 2, menge, BESITZER, HAFEN, 0)


# AC-1, AC-2: ohne eingespeistes Register und ohne gesetzte Quelle ändert wartende Ladung in B die Paarsicht.
func test_ac2_wartende_ladung_in_b_aendert_die_paarsicht_im_echten_kern() -> void:
	var a: Aufbau = _bauen(true)
	assert_int(a.haus.paar_sicht(BESITZER, HAFEN).wartend_b).is_equal(0)
	_ladung_legen(a, 70)
	assert_int(a.haus.paar_sicht(BESITZER, HAFEN).wartend_b).is_equal(70)
	_ladung_legen(a, 30)
	assert_int(a.haus.paar_sicht(BESITZER, HAFEN).wartend_b).is_equal(100)
	assert_int(a.haus.paar_sicht(BESITZER, 2).wartend_b).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-1: der Wert stammt aus der Fracht-Lesesicht des Kern-Registers, nicht aus einem Double.
func test_ac1_wert_gleicht_der_fracht_lesesicht_des_registers() -> void:
	var a: Aufbau = _bauen(true)
	_ladung_legen(a, 55)
	var sicht: FrachtLesesicht = a.fracht.lesesicht(LesesichtRegister.new(null, a.kern.module_in_ordnung())) as FrachtLesesicht
	assert_int(sicht.wartend_besitzer(HAFEN, BESITZER)).is_equal(55)
	assert_int(a.haus.paar_sicht(BESITZER, HAFEN).wartend_b).is_equal(sicht.wartend_besitzer(HAFEN, BESITZER))


# AC-3: ohne Lesesicht `fracht` meldet Engpass einen benannten Fehler; E steigt um 1, der Wert ist 0.
func test_ac3_fehlende_fracht_sicht_meldet_fehler_und_e_steigt_um_eins() -> void:
	var a: Aufbau = _bauen(false)
	var vorher: int = a.kern.fehler_wert()
	assert_int(a.haus.paar_sicht(BESITZER, HAFEN).wartend_b).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(vorher + 1)
	assert_str(String(Engpass.FEHLER_FRACHT_SICHT_FEHLT)).is_equal("engpass_fracht_sicht_fehlt")
