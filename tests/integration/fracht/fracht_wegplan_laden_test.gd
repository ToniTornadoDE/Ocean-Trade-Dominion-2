## Fracht Story 017: Der Wegplan wird nach Laden und Fork in `nach_laden_ableiten` neu gebaut
## (AC-46, GDD Regel 13, TR-fracht-006, TR-fracht-012). Netz `WP`, Regeldaten `R0`. Der Stand geht
## durch Schreiben und Lesen des Abschnitts `fracht` in eine frische Instanz.
extends GdUnitTestSuite

const T0: int = 1794096000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const L: int = 1
const Q: int = 2

# Ein Callable hält sein RefCounted-Ziel nicht am Leben: der Test behält den Stub.
var _stub: ZwStub = ZwStub.new()
var _netz: Liniennetz
var _register: Register


## Umlaufquelle ohne Wert: der Wegplan braucht keinen Bedarf.
class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit der aktuellen Liniennetz-Sicht.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return T0


func before_test() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	_netz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	var defs: Array[NetzWp.LinienDef] = NetzWp.linien()
	for i: int in defs.size():
		_netz.zustand().setzen(Linie.new(i + 1, defs[i].besitzer, defs[i].haefen, 1))
	_register = Register.new()
	_register.liniennetz = LiniennetzLesesicht.aufbauen(_netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T0)


func _neu() -> Fracht:
	var fracht: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	fracht.zufall_setzen(_stub.zufall_wert)
	fracht.welt_setzen(WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	return fracht


# Ungespeicherter Lauf: vier bediente Linien, zwei wartende Ladungen am Hafen 1, Plan gerechnet.
func _lauf() -> Fracht:
	var fracht: Fracht = _neu()
	fracht.startzustand_anlegen(Gruendung.new(), _register)
	var sr: SrDouble = SrDouble.new(fracht.api())
	for q: int in [L, Q, 3, 4]:
		sr.bedient_melden(q, true)
	fracht.abschluss_nach_aufruf()
	fracht.zustand().kennungszaehler_setzen(1, 0)
	fracht.zustand().ladung_anlegen(1, 3, 30, 0, 1, T0 - 500)
	fracht.zustand().ladung_anlegen(1, 2, 40, 0, 1, T0 - 400)
	return fracht


# Abschnitt `fracht` durch Schreiben in eine frische Instanz gelesen; der Plan ist noch nicht abgeleitet.
func _geladen(quelle: Fracht) -> Fracht:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = quelle.schluessel()
	s.version = quelle.version()
	quelle.abschnitt_schreiben(s)
	var geladen: Fracht = _neu()
	assert_bool(geladen.abschnitt_lesen(AbschnittLeser.new(s.werte()), s.version)).is_true()
	return geladen


func _text(posten: Array[Posten]) -> String:
	var teile: PackedStringArray = []
	for p: Posten in posten:
		teile.append("%d/%d/%d" % [p.kennung, p.menge_teu, p.ausstieg_hafen])
	return ",".join(teile)


# AC-46: Nach dem Laden ist der Plan gerechnet, bevor ein Ereignis läuft; `ladung_holen` liefert
# dieselben Posten wie im ungespeicherten Lauf.
func test_ac46_laden_rechnet_wegplan_vor_dem_ersten_ereignis() -> void:
	var lauf: Fracht = _lauf()
	var geladen: Fracht = _geladen(lauf)
	assert_int(geladen.wegplan_rechnungen()).is_equal(0)

	geladen.nach_laden_ableiten(_register)

	assert_int(geladen.wegplan_rechnungen()).is_greater(0)
	var vorher: int = geladen.wegplan_rechnungen()
	var erwartet: Array[Posten] = SrDouble.new(lauf.api()).holen(1, L, Linie.Richtung.HIN, 100)
	var erhalten: Array[Posten] = SrDouble.new(geladen.api()).holen(1, L, Linie.Richtung.HIN, 100)
	assert_str(_text(erwartet)).is_not_empty()
	assert_str(_text(erhalten)).is_equal(_text(erwartet))
	assert_int(geladen.wegplan_rechnungen()).is_equal(vorher)


# Fork: `nach_laden_ableiten` an der Kopie baut einen gültigen Plan; der Zähler des Hauptverlaufs bleibt.
func test_fork_hat_gueltigen_wegplan_und_laesst_hauptzaehler_unberuehrt() -> void:
	var haupt: Fracht = _lauf()
	var haupt_zaehler: int = haupt.wegplan_rechnungen()
	assert_int(haupt_zaehler).is_greater(0)
	var fork: Fracht = haupt.kopieren() as Fracht
	assert_int(fork.wegplan_rechnungen()).is_equal(0)

	fork.nach_laden_ableiten(_register)

	assert_int(fork.wegplan_rechnungen()).is_greater(0)
	assert_int(haupt.wegplan_rechnungen()).is_equal(haupt_zaehler)
	var erwartet: Array[Posten] = SrDouble.new(haupt.api()).holen(1, L, Linie.Richtung.HIN, 100)
	var erhalten: Array[Posten] = SrDouble.new(fork.api()).holen(1, L, Linie.Richtung.HIN, 100)
	assert_str(_text(erhalten)).is_equal(_text(erwartet))
	assert_int(haupt.wegplan_rechnungen()).is_equal(haupt_zaehler)
