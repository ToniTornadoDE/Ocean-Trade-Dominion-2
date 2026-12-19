## Modulhülle der Prognose (Prognose Story 001, ADR-0006 §2, ADR-0005 §7): setzt den [PrognosePort] um, hält die
## Warteschlange der Anforderungen und legt beim Verarbeiten je Anforderung einen Fork des Hauptverlaufs an.
## Die Prognose ist kein registriertes Fachsystem und hält keinen Simulationszustand und keinen Abschnitt. Sie schreibt
## nie in Log, Journal oder Ereignisstrom. [method lauf_anfordern] rechnet und forkt nie im Aufruf; [method
## anforderungen_verarbeiten] ruft der Kern zu Beginn von `bild()` vor der Scheibe des Hauptverlaufs.
## Diese Story legt nur die Hülle an: ein Fork je Anforderung (die n + 1 Forks, den Kandidatenfilter und die Stufen
## bauen die Stories 007 und 008; die Abschluss-Forks, höchstens 6 zugleich nach ADR-0006 §4, folgen mit Story 008).
## Ein Fork kostet Zeit, das Fork-Budget kommt mit Story 012: Bis dahin verarbeitet [method anforderungen_verarbeiten]
## je Bild höchstens [constant ANFORDERUNGEN_JE_BILD] Anforderung, der Rest bleibt in der Warteschlange. Je Fork entstehen die Brennpunkte-Adapter über der Fabrik des Hosts (AC-4).
class_name Prognose
extends PrognosePort

## Guardrail ADR-0006 §4: höchstens so viele Lauf-Forks zugleich; ein neuer verdrängt den ältesten.
const LAUF_FORKS_MAX: int = 4
## Anforderungen, die ein Bild verarbeitet (ADR-0006 §2, Zeitregel: Forks entstehen im Bild; Budget folgt mit Story 012).
const ANFORDERUNGEN_JE_BILD: int = 1
## Besitzer, dessen Wirtschaft die Prognose liest (ADR-0005 §7: Besitzer 1).
const BESITZER: int = 1
## `massnahmen_je_brennpunkt` (GDD prognose.md, P0: 3), solange die Klasse-B-Einstellungen der Prognose nicht in der
## Hülle verdrahtet sind (Story 002 liefert sie). Danach ersetzt der Wert aus den Einstellungen diese Konstante.
const MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG: int = 3
## Zustandsschlüssel des Moduls Wirtschaft.
const SCHLUESSEL_WIRTSCHAFT: StringName = &"wirtschaft"


## Eine eingereihte Anforderung.
class Anforderung extends RefCounted:
	var nummer: int = 0
	var quelle: StringName = &""
	var kandidaten: Array[Kommando] = []
	var anlass: StringName = &""


## Ein verarbeiteter Lauf: der Fork, seine Adapter und die Daten der Anforderung.
class Lauf extends RefCounted:
	var nummer: int = 0
	var quelle: StringName = &""
	var kandidaten: Array[Kommando] = []
	var anlass: StringName = &""
	var fork: KernFork = null
	## Spielzeit des Hauptverlaufs, aus dem der Fork entstand.
	var start_s: int = 0
	## Ersatz-Seed des Forks ([method KernFork.prognose_seed]).
	var seed: int = 0
	## Die Adapter der Fabrik des Hosts (im Produktionsstart ein `HostBrennpunkte.Adapter`); null ohne Fabrik. Reiner
	## Verdrahtungsnachweis (AC-4): Die Prognose liest sie heute nicht, ein Leser folgt mit einer späteren Story.
	var brennpunkte: RefCounted = null


## Rechner der Prognose am [RechenPlaner]. Die Hülle rechnet nichts weiter; er hat nie Arbeit.
class HuelleRechner extends RechenPlaner.PrognoseRechner:
	var _prognose: Prognose

	func _init(prognose: Prognose) -> void:
		_prognose = prognose

	## Rückfall nach Nachholen: Die Läufe fallen weg, die Anforderungen bleiben für den nächsten Wechsel auf Live
	## (ADR-0006 §2, W-A).
	func verwerfen() -> void:
		_prognose.laeufe_verwerfen()


var _naechste_nummer: int = 1
var _warteschlange: Array[Anforderung] = []
var _laeufe: Array[Lauf] = []
var _forks_erzeugt: int = 0
var _fork_fabrik: Callable
var _rechner: HuelleRechner


## [param fork_fabrik] (`func(fork: KernFork) -> RefCounted`) baut die Adapter eines Forks; der Host reicht sie ein,
## weil der Kern den Host nie ruft. Ungültig heißt: keine Adapter.
func _init(fork_fabrik: Callable = Callable()) -> void:
	_fork_fabrik = fork_fabrik
	_rechner = HuelleRechner.new(self)


## Der Rechner für [method RechenPlaner.prognose_setzen].
func rechner() -> RechenPlaner.PrognoseRechner:
	return _rechner


## Fordert einen Lauf an. Die Nummer wird immer vergeben (ADR-0006 §2). Zuerst filtert [PrognoseKandidaten] die
## gelieferten Kandidaten (ohne Prognose verwerfen, auf `massnahmen_je_brennpunkt` begrenzen); bleibt keiner übrig, gibt
## es weder Anforderung noch Fork noch Lauf. Die Prognose prüft die Kandidaten nie selbst (GDD Regel 1).
func lauf_anfordern(quelle: StringName, kandidaten: Array[Kommando], anlass: StringName) -> int:
	var nummer: int = _naechste_nummer
	_naechste_nummer += 1
	var rechnet: Array[Kommando] = PrognoseKandidaten.filtern(kandidaten, MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG)
	if rechnet.is_empty():
		return nummer
	var a: Anforderung = Anforderung.new()
	a.nummer = nummer
	a.quelle = quelle
	a.kandidaten = rechnet
	a.anlass = anlass
	_warteschlange.append(a)
	return a.nummer


## Verwirft Warteschlange und Läufe; die Nummer des Zählers bleibt unberührt.
func lauf_verwerfen(_anlass: StringName) -> void:
	_warteschlange.clear()
	_laeufe.clear()


func anforderungen_offen() -> bool:
	return not _warteschlange.is_empty()


## Verwirft die Läufe und behält die Warteschlange.
func laeufe_verwerfen() -> void:
	_laeufe.clear()


## Legt für die ältesten Anforderungen, höchstens [constant ANFORDERUNGEN_JE_BILD], je einen Fork aus dem Stand von
## [param kern] an, in Aufrufreihenfolge. Ohne Kern oder ohne Fork des Kerns bleibt die Warteschlange unverändert.
func anforderungen_verarbeiten(kern: Kern) -> void:
	if kern == null:
		return
	var verarbeitet: int = 0
	while not _warteschlange.is_empty() and verarbeitet < ANFORDERUNGEN_JE_BILD:
		verarbeitet += 1
		var a: Anforderung = _warteschlange[0]
		var start_s: int = kern.spielzeit_s()
		var seed_wert: int = KernFork.prognose_seed(kern.welt_seed(), start_s, kern.log_laenge())
		var fork: KernFork = kern.fork(&"prognose", seed_wert)
		if fork == null:
			return
		_warteschlange.remove_at(0)
		_forks_erzeugt += 1
		var lauf: Lauf = Lauf.new()
		lauf.nummer = a.nummer
		lauf.quelle = a.quelle
		lauf.kandidaten = a.kandidaten
		lauf.anlass = a.anlass
		lauf.fork = fork
		lauf.start_s = start_s
		lauf.seed = seed_wert
		if _fork_fabrik.is_valid():
			lauf.brennpunkte = _fork_fabrik.call(fork) as RefCounted
		_laeufe.append(lauf)
		while _laeufe.size() > LAUF_FORKS_MAX:
			_laeufe.remove_at(0)


## Die Läufe, älteste zuerst.
func laeufe() -> Array[Lauf]:
	return _laeufe


## Zahl der Forks, die die Prognose seit ihrer Anlage erzeugt hat.
func forks_erzeugt() -> int:
	return _forks_erzeugt


## Lesesicht der Wirtschaft von Besitzer 1 im Fork des Laufs, zum Stand des Forks (nur lesend), über das Register des
## Forks ([LesesichtRegisterLesend], Hook `lesesicht` der Wirtschaft); null ohne Lauf, Fork oder Wirtschaft.
func wirtschaft_lesen(lauf: Lauf) -> Lesesicht:
	if lauf == null or lauf.fork == null:
		return null
	return LesesichtRegisterLesend.new(lauf.fork.register).sicht(SCHLUESSEL_WIRTSCHAFT)
