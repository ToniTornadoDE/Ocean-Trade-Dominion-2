## Story 056 AC-3: `Gruendung.stammobjekt_vergeben` vergibt Stammobjekte nur während der Hooks der Gründung, aus dem
## `Besitz` der neuen Welt (ADR-0005 §1, Nachtrag 2026-12-14).
extends GdUnitTestSuite

const SEED: int = 20261214
const ERSTE_ANDERE: int = Kennungen.BEREICH_BIT

## Vergibt im Hook ein Stammobjekt und merkt Ergebnis und Gründungsobjekt.
class HookSystem extends TestSystemBasis:
	var vergeben: Array[int] = []
	## Besitzer, den der Hook anfragt; ein ungültiger löst den Fehlerweg aus.
	var besitzer: int = 0
	var gruendung_gemerkt: Gruendung = null

	func startzustand_anlegen(gruendung: Gruendung, _lesesichten: LesesichtRegister) -> void:
		gruendung_gemerkt = gruendung
		vergeben.append(gruendung.stammobjekt_vergeben(besitzer, Kennungen.BEREICH_ANDERE))

var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _hook: HookSystem


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_sz.kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_hook = HookSystem.new(&"schiffe")
	var vorgaben: Dictionary = {&"schiffe": _hook}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_sz.kern.modul_registrieren(system)
	assert_bool(_sz.kern.starten()).is_true()
	_kern = _sz.kern


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = SEED
	return g


func _erster_platz_besitz() -> Besitz:
	var daten: Array = bytes_to_var(_sz.speicher.platz_bytes(&"A")) as Array
	var abschnitte: Dictionary = daten[0] as Dictionary
	var kern: KernAbschnitt = KernAbschnitt.lesen(abschnitte["kern"] as Array)
	assert_object(kern).is_not_null()
	return kern.besitz


# AC-3 (i)
func test_ac3_hook_erhaelt_erstes_stammobjekt_und_zaehler_steht_im_ersten_platz() -> void:
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_int(_hook.vergeben.size()).is_equal(1)
	assert_int(_hook.vergeben[0]).is_equal(Kennungen.quelle_bilden(0, ERSTE_ANDERE))
	assert_int(_kern.besitz().stammobjekt_vormerken(0, Kennungen.BEREICH_ANDERE)) \
			.is_equal(Kennungen.quelle_bilden(0, ERSTE_ANDERE + 1))
	assert_int(_kern.besitz().naechste_laufnummer(0, Kennungen.BEREICH_ANDERE)).is_equal(ERSTE_ANDERE + 1)
	assert_int(_erster_platz_besitz().naechste_laufnummer(0, Kennungen.BEREICH_ANDERE)) \
			.is_equal(ERSTE_ANDERE + 1)
	assert_int(_kern.fehler_wert()).is_equal(0)


# AC-3 (ii)
func test_ac3_zweite_gruendung_vergibt_wieder_ab_der_ersten_laufnummer() -> void:
	_kern.welt_gruenden(_gruendung())
	_kern.welt_gruenden(_gruendung())
	assert_int(_hook.vergeben.size()).is_equal(2)
	assert_int(_hook.vergeben[1]).is_equal(Kennungen.quelle_bilden(0, ERSTE_ANDERE))
	assert_int(_kern.besitz().naechste_laufnummer(0, Kennungen.BEREICH_ANDERE)).is_equal(ERSTE_ANDERE + 1)
	assert_int(_kern.fehler_wert()).is_equal(0)


# AC-3 (iii)
func test_ac3_aufruf_nach_dem_hook_liefert_keine_quelle_und_erhoeht_e() -> void:
	_kern.welt_gruenden(_gruendung())
	var vorher: int = _kern.besitz().naechste_laufnummer(0, Kennungen.BEREICH_ANDERE)
	assert_int(_hook.gruendung_gemerkt.stammobjekt_vergeben(0, Kennungen.BEREICH_ANDERE)) \
			.is_equal(Kennungen.KEINE_QUELLE)
	assert_int(_kern.fehler_wert()).is_equal(1)
	assert_int(_kern.besitz().naechste_laufnummer(0, Kennungen.BEREICH_ANDERE)).is_equal(vorher)


func test_ac3_gruendung_ohne_ablauf_liefert_keine_quelle() -> void:
	var g: Gruendung = _gruendung()
	assert_int(g.stammobjekt_vergeben(0, Kennungen.BEREICH_ANDERE)).is_equal(Kennungen.KEINE_QUELLE)


# S18-03: Ein ungültiger Besitzer im Hook liefert keine Quelle, erhöht E um 1 und ändert keinen Zähler.
func test_ac3_ungueltiger_besitzer_im_hook_liefert_keine_quelle_und_erhoeht_e_um_1() -> void:
	_hook.besitzer = -1
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_int(_hook.vergeben.size()).is_equal(1)
	assert_int(_hook.vergeben[0]).is_equal(Kennungen.KEINE_QUELLE)
	assert_int(_kern.fehler_wert()).is_equal(1)
	assert_int(_kern.besitz().naechste_laufnummer(0, Kennungen.BEREICH_ANDERE)).is_equal(ERSTE_ANDERE)
