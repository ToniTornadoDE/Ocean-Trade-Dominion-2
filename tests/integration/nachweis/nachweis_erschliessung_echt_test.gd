## Nachweis Story 024, GDD AC-57, Teil Region: `region_erschliessen` trägt die Eingriffs-ID 0 und bekommt weder Eintrag noch
## Kontrollauftrag (GDD nachweis.md Regel 1; GDD investitionen Regel 8). Folgearbeit für investitionen/008 bzw. nachweis/024: AC-57
## verlangt im selben Fenster zusätzlich `linie_kaufen` mit eigenem Eintrag und ohne Rest bei k = 1; das geht erst mit 008. Echter Kern, echte Fachsysteme ([EchterKernAufbau]).
extends GdUnitTestSuite

const SPIELER: int = 1
const REGION: int = 2

var _a: EchterKernAufbau
var _nachweis: Nachweis


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	_nachweis = Nachweis.new()
	_a.kern.nachweis_anmelden(_nachweis)
	_nachweis.planer_quelle_setzen(_a.kern.kontroll_planer)
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_a.abarbeiten()


func after_test() -> void:
	_a = null
	_nachweis = null


func _senden(region: int) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = &"region_erschliessen"
	k.besitzer = SPIELER
	k.nutzdaten = {"region": region}
	return _a.kern.zwischenstand_ablauf().senden(k, _a.kern.spielzeit_s())


func test_ac57_region_erschliessung_hat_eingriffs_id_null_keinen_eintrag_und_keinen_auftrag() -> void:
	var e: PruefErgebnis = _senden(REGION)
	assert_str(String(e.grund)).is_equal("")
	assert_bool(e.angenommen).is_true()
	_a.abarbeiten()
	assert_int(e.eingriff_id).is_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(_a.kern.log_laenge()).is_equal(1)
	assert_int(_nachweis.eintraege().size()).is_equal(0)
	assert_int(_a.kern.kontroll_verwaltung().offene_in_reihenfolge().size()).is_equal(0)
	var inv: Investitionen = _a.system(&"investitionen") as Investitionen
	assert_bool(inv.regionen(SPIELER).has(REGION)).is_true()


func test_ac57_region_unbekannte_region_wird_abgelehnt_und_nicht_geloggt() -> void:
	var e: PruefErgebnis = _senden(99)
	assert_bool(e.angenommen).is_false()
	assert_str(String(e.grund)).is_equal("region_unbekannt")
	assert_int(_a.kern.log_laenge()).is_equal(0)
	assert_int(_nachweis.eintraege().size()).is_equal(0)
