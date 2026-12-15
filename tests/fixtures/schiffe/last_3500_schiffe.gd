## Lastfixture für die Burst-Grenze (Schiffe Story 032, GDD AC-59 und AC-60): viele Schiffe liegen am
## Zwischenhafen 2 der Linie L ([1, 2, 3]) und haben `liegezeit_ende` in derselben Sekunde [constant T].
## Die Schiffe stehen direkt im Zustand (Seam), nicht über Kommandos, weil `flotte_max` sonst im Weg steht.
## Echt sind [SchiffeSystem], [EreignisWarteschlange] und [EreignisLauf] mit den Phasen aus den Regeldaten;
## die Höchstzahl je Sekunde kommt aus `kern_regeln.json` (Klasse A), nicht aus einem Literal.
## Je Aufruf wird neu gebaut, es gibt keinen geteilten Zustand.
class_name Last3500Schiffe
extends RefCounted

const T: int = 1794110000
const L: int = 100
const ZWISCHENHAFEN: int = 2
const KLASSE_K: StringName = &"1"
const REGELN_PFAD: String = "res://tests/fixtures/simulationskern/kern_regeln.json"
const PHASE_LIEGEZEIT_ENDE: int = 20
const PHASE_ABFAHRT: int = 30


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return Last3500Schiffe.T


var haus: SchiffeSystem
var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
var lauf: EreignisLauf
var fehler: Fehlerzaehler = Fehlerzaehler.new()
var fehler_schiffe: Fehlerzaehler = Fehlerzaehler.new()
var max_je_sekunde: int = 0
## Quellen aller Schiffe in aufsteigender Reihenfolge.
var quellen: Array[int] = []
var _engpass: EngpassDouble = EngpassDouble.new()


## `ereignisse_je_sekunde_max` (Klasse A) aus der Regeldatei des Kerns.
static func max_aus_datei() -> int:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REGELN_PFAD))
	return int((daten["klasse_a"] as Dictionary)["ereignisse_je_sekunde_max"])


## Baut [param anzahl] Schiffe, gleichmäßig auf [param besitzer_anz] Besitzer verteilt, alle am Zwischenhafen mit
## Liegezeitende in [constant T]. [param limit] ist die Höchstzahl je Sekunde (0: aus der Datei). Mit
## [param folgeplan] reiht der Lauf `abfahrt` selbst ein (echte Kette, aber O(n²) in der Schiffszahl); ohne ihn plant die
## Fixture alle `abfahrt` der Sekunde T vorab ein, die Phase 30 hält sie hinter jedem `liegezeit_ende`.
static func bauen(anzahl: int, besitzer_anz: int = 1, limit: int = 0, folgeplan: bool = false) -> Last3500Schiffe:
	var a: Last3500Schiffe = Last3500Schiffe.new()
	a.max_je_sekunde = limit if limit > 0 else max_aus_datei()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.haus.fehler_port_setzen(FehlerPort.new(a.fehler_schiffe))
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen([86400, 43200, 28800, 21600], 4, 12, 6, 250)
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, SchiffeFixture.welt_leser())
	var haefen: Array[int] = [1, 2, 3]
	netz.zustand().setzen(Linie.new(L, 1, haefen, 1))
	var register: Register = Register.new()
	register.liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T)
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): netz.api(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): FrachtDouble.new(),
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): a._engpass,
	}
	a.haus.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	a.haus.nach_laden_ableiten(register)
	a._engpass.schiffe_setzen(a.haus.api())
	for i: int in anzahl:
		var besitzer: int = 1 + i % besitzer_anz
		var quelle: int = (besitzer << 23) + 1 + i / besitzer_anz
		var s: Schiff = Schiff.new(quelle, besitzer, KLASSE_K, ZWISCHENHAFEN, Linie.Richtung.HIN)
		s.linie = L
		s.abschnitt = 1
		s.zustand = SchiffZustand.Wert.AM_KAI
		s.t_abfahrt = T
		s.planungsnummer = 3
		s.posten = [] as Array[Posten]
		a.haus.zustand().schiff_setzen(s)
		a.quellen.append(quelle)
	a.quellen.sort()
	var phasen: Dictionary = SrLauf.phasen()
	var systeme: Array[Fachsystem] = [a.haus]
	a.lauf = EreignisLauf.new(a.schlange, Spielzeit.new(T), a.fehler, systeme, a.max_je_sekunde)
	a.lauf.phasen_setzen(phasen)
	if folgeplan:
		a.lauf.folgeplan_setzen([a.haus.schluessel()])
	for e: Ereignis in a.haus.geplante_ereignisse():
		# Die Aufrufe stehen ausserhalb von `assert`: das Export-Release wertet `assert` nicht aus.
		var geplant: bool = a.lauf.ereignis_planen(e, phasen[e.art] as int)
		assert(geplant)
		if not folgeplan:
			var ab: Ereignis = Ereignis.new()
			ab.art = SchiffeSystem.EREIGNIS_ABFAHRT
			ab.quelle = e.quelle
			ab.nummer = e.nummer
			ab.zeit = T
			var ab_geplant: bool = a.lauf.ereignis_planen(ab, phasen[ab.art] as int)
			assert(ab_geplant)
	return a


## Lässt die Sekunde [param sekunde] laufen und zählt je Phase die gelaufenen und die verschobenen Ereignisse:
## `{"gelaufen": {phase: n}, "verschoben": n}`.
func sekunde_laufen(sekunde: int) -> Dictionary:
	var gelaufen: Dictionary = {}
	var verschoben: int = 0
	while true:
		var vor: Ereignis = schlange.vorschau()
		if vor == null or vor.zeit > sekunde:
			break
		var phase: int = schlange.naechster_schluessel().hoch & 255
		var r: int = lauf.schritt(sekunde)
		if r == EreignisLauf.SCHRITT_GELAUFEN:
			gelaufen[phase] = (gelaufen.get(phase, 0) as int) + 1
		elif r == EreignisLauf.SCHRITT_VERSCHOBEN:
			verschoben += 1
	return {"gelaufen": gelaufen, "verschoben": verschoben}
