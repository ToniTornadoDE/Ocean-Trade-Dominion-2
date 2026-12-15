## Story 061: Gründung und Fork halten den ersten Fehlertyp fest, wie der Start es tut (ADR-0005 §8 und §13).
extends GdUnitTestSuite

const SEED: int = 20261215
const UNGUELTIGER_BESITZER: int = -3

## Fragt im Gründungs-Hook ein Stammobjekt für einen ungültigen Besitzer an: ein Fehlaufruf während der Gründung.
class HookSystem extends TestSystemBasis:
	func startzustand_anlegen(gruendung: Gruendung, _lesesichten: LesesichtRegister) -> void:
		gruendung.stammobjekt_vergeben(UNGUELTIGER_BESITZER, Kennungen.BEREICH_ANDERE)


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = SEED
	return g


func _kern_mit_hook() -> Kern:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, sz.regeln, null, KernEinstellungen.new())
	var vorgaben: Dictionary = {&"schiffe": HookSystem.new(&"schiffe")}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_true()
	return kern


func _verlauf() -> KernFork.Verlauf:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = [TestSystemBasis.new(&"identitaet")]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(100)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	return v


# AC-1
func test_ac1_gruendung_haelt_den_ersten_fehlertyp_fest() -> void:
	var kern: Kern = _kern_mit_hook()
	assert_int(kern.welt_gruenden(_gruendung())).is_greater_equal(0)
	assert_int(kern.fehler_wert()).is_equal(1)
	assert_str(String(kern.erster_fehler_art())).is_equal(String(Gruendung.FEHLER_STAMMOBJEKT))
	assert_int(kern.erster_fehler_schluessel()).is_equal(UNGUELTIGER_BESITZER)


# AC-2
func test_ac2_fork_haelt_seinen_ersten_fehlertyp_getrennt_vom_hauptverlauf() -> void:
	var verlauf: KernFork.Verlauf = _verlauf()
	var haupt: FehlerPort = FehlerPort.new(verlauf.fehler)
	var fork: KernFork = KernFork.erzeugen(&"prognose", KernFork.KEIN_ERSATZ, verlauf)
	fork.systeme()[0].fehler_melden(&"fork_fehlaufruf", 9)
	assert_int(fork.fehler_wert()).is_equal(1)
	assert_str(String(fork.fehler_port().erste_art())).is_equal("fork_fehlaufruf")
	assert_int(fork.fehler_port().erster_schluessel()).is_equal(9)
	assert_int(verlauf.fehler.wert).is_equal(0)
	assert_bool(haupt.hat_ersten_fehler()).is_false()
