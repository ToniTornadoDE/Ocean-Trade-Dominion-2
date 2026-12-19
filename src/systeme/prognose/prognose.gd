## Modulhülle der Prognose (Prognose Story 001, ADR-0006 §2, ADR-0005 §7): setzt den [PrognosePort] um, hält die
## Warteschlange der Anforderungen und legt beim Verarbeiten je Anforderung einen Fork des Hauptverlaufs an.
## Die Prognose ist kein registriertes Fachsystem und hält keinen Simulationszustand und keinen Abschnitt. Sie schreibt
## nie in Log, Journal oder Ereignisstrom. [method lauf_anfordern] rechnet und forkt nie im Aufruf; [method
## anforderungen_verarbeiten] ruft der Kern zu Beginn von `bild()` vor der Scheibe des Hauptverlaufs.
## Ein Lauf legt n + 1 Forks vom selben Stand an (Story 008, ADR-0006 §2): einen Basis-Fork ohne Kommando und je
## Kandidat einen Kandidaten-Fork, in dem das Kandidatenkommando in der Startsekunde über die Kommando-Schnittstelle des
## eigenen Forks wirkt. Alle Forks eines Laufs ziehen mit demselben [member Lauf.seed]. Höchstens
## [constant LAUF_FORKS_MAX] Lauf-Forks leben zugleich (ADR-0006 §4). Die Abschluss-Forks (höchstens 6 zugleich) bauen
## die Stories 013 und 014.
## Alle n + 1 Forks eines Laufs entstehen im selben Bild aus demselben Stand (ADR-0006 §2, Zeitregel); sie lassen sich
## nicht auf mehrere Bilder verteilen, ohne dass der Hauptverlauf dazwischen weiterrückt. Das Fork-Budget kommt mit
## Story 012: Bis dahin verarbeitet [method anforderungen_verarbeiten] je Bild höchstens [constant ANFORDERUNGEN_JE_BILD]
## Anforderung, der Rest bleibt in der Warteschlange. Je Fork entstehen die Brennpunkte-Adapter über der Fabrik des
## Hosts (AC-4).
class_name Prognose
extends PrognosePort

## Guardrail ADR-0006 §4: höchstens so viele Lauf-Forks zugleich (Basis-Fork und Kandidaten-Forks zusammen); ein neuer
## Lauf verdrängt die ältesten. Daraus folgen höchstens `LAUF_FORKS_MAX - 1` Kandidaten je Lauf; sie müssen
## `massnahmen_je_brennpunkt` (GDD Regel 2) einhalten, sonst wäre der Basis-Fork plus alle Kandidaten über der Grenze.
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
## `bk_min` aus dem GDD (prognose.md, Formel `basis_m`, Start 800 000), nur als Rückfall, solange der Host den Wert aus den
## Weltdaten nicht über [method bk_min_setzen] liefert; [method lesesicht] und der Rechner warnen dann einmal.
const BK_MIN_RUECKFALL: int = 800_000


## Eine eingereihte Anforderung.
class Anforderung extends RefCounted:
	var nummer: int = 0
	var quelle: StringName = &""
	var kandidaten: Array[Kommando] = []
	var anlass: StringName = &""


## Ein verarbeiteter Lauf: Basis-Fork, Kandidaten-Forks, Adapter und die Daten der Anforderung.
class Lauf extends RefCounted:
	var nummer: int = 0
	var quelle: StringName = &""
	var kandidaten: Array[Kommando] = []
	var anlass: StringName = &""
	## Der Basis-Fork: dieselbe Lage ohne Kandidatenkommando.
	var fork: KernFork = null
	## Je Kandidat (gleicher Index wie [member kandidaten]) sein Fork mit dem Kandidatenkommando in der Startsekunde.
	## null, wenn der Fork das Kommando abgelehnt hat: Der Kandidat ist dann nicht prognostizierbar (GDD Edge Cases).
	var kandidaten_forks: Array[KernFork] = []
	## Die Adapter der Fabrik je Kandidaten-Fork (gleicher Index; null ohne Fork oder ohne Fabrik).
	var kandidaten_brennpunkte: Array[RefCounted] = []
	## Spielzeit des Hauptverlaufs, aus dem der Fork entstand.
	var start_s: int = 0
	## Ersatz-Seed des Forks ([method KernFork.prognose_seed]).
	var seed: int = 0
	## Die Adapter der Fabrik des Hosts (im Produktionsstart ein `HostBrennpunkte.Adapter`); null ohne Fabrik. Reiner
	## Verdrahtungsnachweis (AC-4): Die Prognose liest sie heute nicht, ein Leser folgt mit einer späteren Story.
	var brennpunkte: RefCounted = null
	## Kopie der Messpunkte des Laufs in Sekunden ab Start; die Zahl der erreichbaren Stufen je Kandidat. Der Rechner und die
	## Lesesicht lesen nur diese Kopie, nie die Einstellungen (ein Wechsel mitten im Lauf ändert ihn nicht).
	var messpunkte_s: Array[int] = []
	## Sprachschlüssel „lohnt …“ je Messpunkt (Kopie) und die Schwellen sowie `bk_min` der Messung bei Laufbeginn.
	var lohnt_schluessel: Array[StringName] = []
	var stufe_klein_pm: int = 0
	var stufe_mittel_pm: int = 0
	var stufe_gross_pm: int = 0
	var bk_min: int = 0
	## Wahr, wenn ein Fork stehenblieb (Halt, kein Fortschritt): Der Lauf rechnet nicht weiter, kein Endloslauf.
	var fehlerhaft: bool = false
	## Erreichte Messpunkte (0 bis [member messpunkte_s]).
	var erreicht: int = 0
	## Wert-Quelle des Basis-Forks und je Kandidat (gleicher Index wie [member kandidaten]; null bei Ablehnung); werden beim
	## ersten Messen gebaut.
	var basis_quelle: PrognoseWertQuelle = null
	var kandidaten_quellen: Array[PrognoseWertQuelle] = []
	## Je Kandidat die Stufen der erreichten Messpunkte (leer bei Ablehnung).
	var stufen: Array[Array] = []
	## Je Kandidat `delta` der erreichten Messpunkte (nur für den Abschluss und die Ablage; die Lesesicht trägt es nie).
	var deltas: Array[Array] = []
	## `erl(Basis)` der erreichten Messpunkte.
	var erl_basis: Array[int] = []

	## Der Basis-Fork und die angenommenen Kandidaten-Forks.
	func aktive_forks() -> Array[KernFork]:
		var forks: Array[KernFork] = [fork]
		for f: KernFork in kandidaten_forks:
			if f != null:
				forks.append(f)
		return forks

	## Wahr, solange ein Messpunkt aussteht und mindestens ein Kandidat prognostizierbar ist.
	func hat_arbeit() -> bool:
		if fehlerhaft or erreicht >= messpunkte_s.size():
			return false
		for f: KernFork in kandidaten_forks:
			if f != null:
				return true
		return false

	## Ob der Fork Kandidat [param index] angenommen hat. Ein Index außerhalb ist nie prognostizierbar.
	func ist_prognostizierbar(index: int) -> bool:
		return index >= 0 and index < kandidaten_forks.size() and kandidaten_forks[index] != null


var _naechste_nummer: int = 1
var _warteschlange: Array[Anforderung] = []
var _laeufe: Array[Lauf] = []
var _forks_angelegt: int = 0
var _fork_fabrik: Callable
var _rechner: PrognoseLaufRechner
var _letzte_nummer: int = 0
var _einstellungen: PrognoseEinstellungen = null
var _bk_min: int = 0
var _ohne_messung_gewarnt: bool = false
var _bk_min_gewarnt: bool = false
var _quelle_fabrik: Callable
var _uhr_us: Callable
## Spielsekunden je Rechenschritt eines Forks ([constant PrognoseLaufRechner.SCHEIBE_S]); Tests setzen kleine Werte.
var scheibe_s: int = PrognoseLaufRechner.SCHEIBE_S


## [param fork_fabrik] (`func(fork: KernFork) -> RefCounted`) baut die Adapter eines Forks; der Host reicht sie ein,
## weil der Kern den Host nie ruft. Ungültig heißt: keine Adapter.
func _init(fork_fabrik: Callable = Callable()) -> void:
	_fork_fabrik = fork_fabrik
	_rechner = PrognoseLaufRechner.new(self)


## Setzt die Klasse-B-Einstellungen der Prognose (Story 002: Messpunkte mit Sprachschlüsseln, Schwellen). Der Host reicht
## sie ein, die Prognose liest keine Datei. Gilt für Läufe, die danach entstehen. Streng steigende Messpunkte und
## Schwellen prüft der Lader beim Laden; hier sichert ein `assert` sie als Programmfehler ab.
func einstellungen_setzen(einstellungen: PrognoseEinstellungen) -> void:
	assert(einstellungen != null, "Prognose: Einstellungen fehlen")
	var m: Array[int] = einstellungen.messpunkte_s
	assert(not m.is_empty() and m[0] > 0, "Prognose: Messpunkte müssen positiv sein")
	for i: int in range(1, m.size()):
		assert(m[i] > m[i - 1], "Prognose: Messpunkte müssen streng steigen")
	assert(einstellungen.stufe_klein_pm < einstellungen.stufe_mittel_pm
			and einstellungen.stufe_mittel_pm < einstellungen.stufe_gross_pm, "Prognose: Schwellen müssen streng steigen")
	assert(PrognoseLesesicht.schluessel_passen(m, einstellungen.messpunkte_lohnt), "Weniger Sprachschlüssel als Messpunkte")
	_einstellungen = einstellungen


## Setzt `bk_min`, das kleinste `betriebskosten_tag` der Weltdaten (GDD, Formel `basis_m`); der Host liefert es. Gilt für
## Läufe, die danach entstehen. Ohne Aufruf gilt [constant BK_MIN_RUECKFALL] mit einer Warnung.
func bk_min_setzen(wert: int) -> void:
	assert(wert >= 1, "Prognose: bk_min muss mindestens 1 sein")
	_bk_min = wert


## Verdrahtet die Messung des Lauf-Rechners: [param quelle_fabrik] (`func(fork: KernFork) -> PrognoseWertQuelle`) baut die
## Wert-Quelle eines Forks (Story 020: die echte Lesesicht der Wirtschaft), [param uhr_us] (`func() -> int`) liefert die
## Mikrosekunden für das Budget (im Host der Messer des ScheibenPorts, im Test eine Zählung). Ohne Quelle-Fabrik hat der
## Rechner keine Arbeit.
func messung_verdrahten(quelle_fabrik: Callable, uhr_us: Callable) -> void:
	_quelle_fabrik = quelle_fabrik
	_uhr_us = uhr_us


## Wahr, wenn Einstellungen und Quelle-Fabrik verdrahtet sind: Nur dann startet ein Lauf.
func messung_bereit() -> bool:
	return _einstellungen != null and _quelle_fabrik.is_valid()


func quelle_bauen(fork: KernFork) -> PrognoseWertQuelle:
	return _quelle_fabrik.call(fork) as PrognoseWertQuelle


## Mikrosekunden der Uhr der Prognose; 0 ohne Uhr (dann rechnet der Rechner den Lauf in einem Aufruf zu Ende).
func uhr_us() -> int:
	return int(_uhr_us.call()) if _uhr_us.is_valid() else 0


## Der jüngste Lauf; null ohne Lauf.
func juengster_lauf() -> Lauf:
	return _laeufe.back() if not _laeufe.is_empty() else null


## Lesesicht der Prognose ([method PrognosePort.lesesicht], gelesen über [method LesesichtPort.prognose_lesen]): der jüngste Lauf, sonst Wartet (eine
## Anforderung wartet auf das nächste Bild), sonst Ruht mit der zuletzt vergebenen Nummer. Reine Funktion des Zustands.
func lesesicht() -> Lesesicht:
	if not _warteschlange.is_empty():
		var a: Anforderung = _warteschlange.back()
		return PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_WARTET, a.nummer, a.kandidaten.size())
	var lauf: Lauf = juengster_lauf()
	if lauf == null:
		return PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, _letzte_nummer)
	if lauf.nummer < _letzte_nummer:
		return PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, _letzte_nummer)
	if lauf.fehlerhaft:
		return PrognoseLesesicht.leer(PrognoseLesesicht.ZUSTAND_RUHT, lauf.nummer, lauf.kandidaten.size())
	var keine: Array[bool] = []
	for f: KernFork in lauf.kandidaten_forks:
		keine.append(f == null)
	var stufen: Array[Array] = lauf.stufen.duplicate(true)
	return PrognoseLesesicht.aus_lauf(lauf.nummer, stufen, lauf.messpunkte_s, lauf.lohnt_schluessel, 0, keine)


## Der Rechner für [method RechenPlaner.prognose_setzen].
func rechner() -> RechenPlaner.PrognoseRechner:
	return _rechner


## Fordert einen Lauf an. Die Nummer wird immer vergeben (ADR-0006 §2). Zuerst filtert [PrognoseKandidaten] die
## gelieferten Kandidaten (ohne Prognose verwerfen, auf `massnahmen_je_brennpunkt` begrenzen); bleibt keiner übrig, gibt
## es weder Anforderung noch Fork noch Lauf. Die neue Anforderung ersetzt eine noch wartende (GDD Regel 2). Die Prognose prüft die Kandidaten nie selbst (GDD Regel 1).
func lauf_anfordern(quelle: StringName, kandidaten: Array[Kommando], anlass: StringName) -> int:
	assert(MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG + 1 <= LAUF_FORKS_MAX,
			"massnahmen_je_brennpunkt + 1 Forks dürfen LAUF_FORKS_MAX (ADR-0006 §4) nicht übersteigen")
	var nummer: int = _naechste_nummer
	_naechste_nummer += 1
	_letzte_nummer = nummer
	if not messung_bereit():
		# Ohne Einstellungen und Wert-Quelle gibt es nichts zu messen: Der Lauf startet nicht, die Sicht bleibt Ruht
		# (der GDD kennt nur fünf Zustände; „Rechnet“ ohne Aussicht auf Stufen wäre falsch). Story 020 verdrahtet es.
		if not _ohne_messung_gewarnt:
			_ohne_messung_gewarnt = true
			push_warning("Prognose: Messung nicht verdrahtet (einstellungen_setzen, messung_verdrahten), kein Lauf")
		return nummer
	var rechnet: Array[Kommando] = PrognoseKandidaten.filtern(kandidaten, MASSNAHMEN_JE_BRENNPUNKT_VORLAEUFIG)
	if rechnet.is_empty():
		return nummer
	var a: Anforderung = Anforderung.new()
	a.nummer = nummer
	a.quelle = quelle
	a.kandidaten = rechnet
	a.anlass = anlass
	# GDD Regel 2, höchstens ein Lauf: Eine noch wartende Anforderung weicht der neuen. Laufende Läufe zu ersetzen
	# ist Story 011.
	_warteschlange.clear()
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


## Rückfall von Live nach Nachholen (Story 010, ADR-0006 §2 „Rückfall bei offener Oberfläche (W-A)“, GDD Regel 10): Alle
## Läufe und ihre Forks fallen weg. War der jüngste Lauf noch der der letzten Anforderung (die Oberfläche ist offen, ihre
## Kandidaten gelten), stellt die Prognose ihn als wartende Anforderung wieder ein: gleiche Kandidaten, gleiche
## Anforderungsnummer, der Lauf steht auf Wartet und startet beim nächsten Wechsel auf Live vom dann aktuellen Stand neu.
## Eine neuere wartende Anforderung geht vor; ein Lauf einer überholten oder unterdrückten Anforderung kehrt nicht zurück.
## Wiederholte Aufrufe ohne Lauf ändern nichts.
func rueckfall() -> void:
	var lauf: Lauf = juengster_lauf()
	_laeufe.clear()
	if lauf == null or lauf.nummer != _letzte_nummer or not _warteschlange.is_empty():
		return
	var a: Anforderung = Anforderung.new()
	a.nummer = lauf.nummer
	a.quelle = lauf.quelle
	a.kandidaten = lauf.kandidaten
	a.anlass = lauf.anlass
	_warteschlange.append(a)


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
		var lauf: Lauf = _lauf_anlegen(kern, a, start_s, seed_wert)
		if lauf == null:
			return
		_warteschlange.remove_at(0)
		_laeufe.append(lauf)
		while _laeufe.size() > 1 and _lauf_forks() > LAUF_FORKS_MAX:
			_laeufe.remove_at(0)


## Legt den Basis-Fork und je Kandidat einen Kandidaten-Fork aus dem Stand von [param kern] an, alle mit
## [param seed_wert]. Das Kandidatenkommando geht als Prognose-Kommando in die Kommando-Schnittstelle des eigenen Forks;
## lehnt der Fork es ab, wird dessen Fork verworfen. null, wenn der Kern keinen Fork liefert.
func _lauf_anlegen(kern: Kern, a: Anforderung, start_s: int, seed_wert: int) -> Lauf:
	var basis: KernFork = _fork_anlegen(kern, seed_wert)
	if basis == null:
		return null
	var lauf: Lauf = Lauf.new()
	lauf.nummer = a.nummer
	lauf.quelle = a.quelle
	lauf.kandidaten = a.kandidaten
	lauf.anlass = a.anlass
	lauf.fork = basis
	lauf.start_s = start_s
	lauf.seed = seed_wert
	lauf.messpunkte_s = _einstellungen.messpunkte_s
	lauf.lohnt_schluessel = _einstellungen.messpunkte_lohnt
	lauf.stufe_klein_pm = _einstellungen.stufe_klein_pm
	lauf.stufe_mittel_pm = _einstellungen.stufe_mittel_pm
	lauf.stufe_gross_pm = _einstellungen.stufe_gross_pm
	lauf.bk_min = _bk_min_lesen()
	if _fork_fabrik.is_valid():
		lauf.brennpunkte = _fork_fabrik.call(basis) as RefCounted
	for kandidat: Kommando in a.kandidaten:
		var fork: KernFork = _fork_anlegen(kern, seed_wert)
		if fork != null and not fork.kommandos.kommando_senden(kandidat).angenommen:
			fork = null
		lauf.kandidaten_forks.append(fork)
		var adapter: RefCounted = null
		if fork != null and _fork_fabrik.is_valid():
			adapter = _fork_fabrik.call(fork) as RefCounted
		lauf.kandidaten_brennpunkte.append(adapter)
		lauf.stufen.append([] as Array)
		lauf.deltas.append([] as Array)
	return lauf


# `bk_min` des Hosts; ohne Wert der benannte Rückfall aus dem GDD, mit einer Warnung (einmal).
func _bk_min_lesen() -> int:
	if _bk_min >= 1:
		return _bk_min
	if not _bk_min_gewarnt:
		_bk_min_gewarnt = true
		push_warning("Prognose: bk_min nicht gesetzt, es gilt der GDD-Rückfall %d" % BK_MIN_RUECKFALL)
	return BK_MIN_RUECKFALL


func _fork_anlegen(kern: Kern, seed_wert: int) -> KernFork:
	var fork: KernFork = kern.fork(&"prognose", seed_wert)
	if fork != null:
		_forks_angelegt += 1
	return fork


## Zahl der lebenden Lauf-Forks (Basis-Forks und angenommene Kandidaten-Forks).
func _lauf_forks() -> int:
	var summe: int = 0
	for lauf: Lauf in _laeufe:
		summe += 1
		for fork: KernFork in lauf.kandidaten_forks:
			if fork != null:
				summe += 1
	return summe


## Die Läufe, älteste zuerst.
func laeufe() -> Array[Lauf]:
	return _laeufe


## Zahl der Forks, die die Prognose seit ihrer Anlage erzeugt hat.
func forks_angelegt() -> int:
	return _forks_angelegt


## Lesesicht der Wirtschaft von Besitzer 1 im Fork des Laufs, zum Stand des Forks (nur lesend), über das Register des
## Forks ([LesesichtRegisterLesend], Hook `lesesicht` der Wirtschaft); null ohne Lauf, Fork oder Wirtschaft.
func wirtschaft_lesen(lauf: Lauf) -> Lesesicht:
	if lauf == null or lauf.fork == null:
		return null
	return LesesichtRegisterLesend.new(lauf.fork.register).sicht(SCHLUESSEL_WIRTSCHAFT)
