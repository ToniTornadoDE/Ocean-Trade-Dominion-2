## Aufbau des echten Kerns mit den produktiven Fachsystemen für den Determinismus-Test (Story simulationskern/066,
## Befund B6). Der Aufbau folgt dem Spielstart: Regeldaten aus `assets/data/`, [HostSysteme] baut die Systeme,
## [HostStart] meldet sie und die APIs an und startet den Kern, danach gründet [method gruenden] die Welt.
## Es gibt keinen Testläufer und keine Doubles für Fachsysteme; Uhr, Scheibe und Speicher sind die Fakes der Ports.
## [method bestuecken] legt Linie und Schiff über die Teilwirkungen der echten Systeme an, weil kein Kommando
## der Produktion eine Linie oder ein Schiff erzeugt (Investitionen hat noch keine Kommandoart).
class_name EchterKernAufbau
extends RefCounted

const DATEN: String = "res://assets/data/"
## Beginn der Spielzeit in Sekunden (wie [Fracht30Lauf]).
const UHR_START_S: int = 1_700_000_000
const WELT_SEED: int = 20261215
const HEIMATHAFEN: int = 1
const BESITZER: int = 1
const LINIE: int = 1
## Hafenfolge der Linie; Hafen 1 ist der Heimathafen.
const HAEFEN: Array[int] = [1, 2, 3]
const KLASSE_K: int = 1
const SCHIFF_NUMMER: int = 1
const EREIGNISSE_JE_SEKUNDE: int = 7000

var kern: Kern = null
var uhr: FakeUhr = null
var speicher: FakeSpeicher = null
var befund: LadeBefund = null
## Ergebnis des Starts wie im Host (Adapter und Zähler des Startwegs); `null` vor [method bauen].
var ergebnis: Host.Ergebnis = null
## Die Angaben der letzten Gründung ([method gruenden]); der Kern schreibt den wirksamen Vorlauf hinein.
var gruendung: Gruendung = null
## Fehlerarten, die der Start meldete (leer bei gutem Start).
var startfehler: Array[StringName] = []


## Baut Kern und Systeme wie der Spielstart und startet sie. [param uhr_start_s] ist die Startzeit der Fake-Uhr.
## [param startladung_teu] ab 0 ersetzt den ausgelieferten Wert (`IN0`: 0, `IN0-Start`: 120); -1 behält ihn.
## Liefert den Aufbau; bei Fehlern steht der Grund in [member startfehler] und [member kern] bleibt ungestartet.
static func bauen(uhr_start_s: int = UHR_START_S, startladung_teu: int = -1) -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.new()
	a.befund = RegeldatenLader.new().laden(
			regeldaten_text(startladung_teu),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/vorgaben.json"),
			FileAccess.get_file_as_string(DATEN + "stellschrauben/stellschrauben.json"),
			FileAccess.get_file_as_string(DATEN + "darstellung/weltkarte.json"))
	if not a.befund.ist_gueltig():
		a.startfehler.append(&"regeldaten")
		return a
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.einfrieren()
	a.uhr = FakeUhr.new(uhr_start_s)
	a.speicher = FakeSpeicher.new()
	a.kern = Kern.new(a.uhr, FakeScheibe.new(), a.speicher, a.befund.regeln, null, einstellungen)
	a.kern.ereignisse_je_sekunde_setzen(EREIGNISSE_JE_SEKUNDE)
	if not a.kern.klasse_b_uebernehmen(Fracht30Lauf.klasse_b_lesen()):
		a.startfehler.append(&"klasse_b")
		return a
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = a.kern
	e.befund = a.befund
	a.ergebnis = e
	var senke: Callable = func(art: StringName) -> void: a.startfehler.append(art)
	HostStart.starten(e, HostSysteme.bauen(a.befund, einstellungen, UnicodeFixture.tabellen()), a.befund.regeln.welt, senke)
	return a


## Die ausgelieferten Regeldaten als Text; [param startladung_teu] ab 0 ersetzt den Wert im Abschnitt `investitionen`.
static func regeldaten_text(startladung_teu: int = -1) -> String:
	var text: String = FileAccess.get_file_as_string(DATEN + "regeldaten/regeldaten.json")
	if startladung_teu < 0:
		return text
	var baum: Dictionary = JSON.parse_string(text) as Dictionary
	var abschnitt: Dictionary = baum["investitionen"] as Dictionary
	abschnitt["startladung_teu"] = str(startladung_teu)
	abschnitt.erase("abdruck")
	abschnitt["abdruck"] = Abdruck.rechnen(abschnitt)
	return JSON.stringify(baum)


## Gründet die Welt mit festem Seed und Heimathafen. [param vorlauf_s] geht in die [Gruendung] (Story 079); 0 ist eine
## Welt ohne Vorlauf. Liefert true bei Erfolg.
func gruenden(vorlauf_s: int = 0) -> bool:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HEIMATHAFEN
	g.welt_seed = WELT_SEED
	g.vorlauf_s = vorlauf_s
	gruendung = g
	return kern.welt_gruenden(g) >= 0


## Legt Linie [constant LINIE] über [constant HAEFEN] und ein Schiff am Heimathafen an, das der Linie zugeteilt wird
## (Teilwirkungen von `linie_kaufen` und `schiff_kaufen`, direkt gerufen, weil es noch kein Kommando zum Kauf von
## Linie oder Schiff gibt). Der Kern reiht die Termine des Schiffs nach dem
## nächsten Ereignis ein (Folgeplan).
func bestuecken() -> void:
	(system(&"liniennetz") as Liniennetz).zustand().setzen(Linie.new(LINIE, BESITZER, HAEFEN, 1))
	(system(&"fracht") as Fracht).api().linie_angelegt(LINIE)
	var schiffe: SchiffeSystem = system(&"schiffe") as SchiffeSystem
	schiffe.api().schiff_anlegen(schiff_quelle(), BESITZER, HEIMATHAFEN, KLASSE_K)
	schiffe.schiffszahl_teilwirkung(BESITZER, LINIE, 1)


## Kennung des Schiffs von [method bestuecken].
static func schiff_quelle() -> int:
	return BESITZER * 8388608 + SCHIFF_NUMMER


## Das Fachsystem mit [param schluessel] aus der Systemordnung des Kerns; null, wenn es fehlt.
func system(schluessel: StringName) -> Fachsystem:
	for s: Fachsystem in kern.module_in_ordnung():
		if s.schluessel() == schluessel:
			return s
	return null


## Rechnet [param sekunden] Spielzeit in Schritten von [param schritt_s] (Live: je Schritt Uhr vor, Zeit prüfen,
## Bilder bis keine Arbeit offen ist).
func live(sekunden: int, schritt_s: int) -> void:
	var rest: int = sekunden
	while rest > 0:
		var s: int = mini(schritt_s, rest)
		uhr.vorwaerts(s)
		kern.zeit_pruefen()
		abarbeiten()
		rest -= s


## Ruft Bilder, bis der Kern keine Arbeit mehr hat (Obergrenze gegen Endlosschleife).
func abarbeiten() -> int:
	var n: int = 0
	while kern.arbeit_offen() and n < 1_000_000:
		kern.bild()
		n += 1
	return n


## Präfix des Werts, den [method summe] liefert, wenn die Summe nicht bildbar ist.
const SUMME_UNGUELTIG: String = "NICHT_BILDBAR"
static var _ungueltig_zaehler: int = 0


## Prüfsumme aller Abschnitte als Text. Ist sie nicht bildbar, liefert die Methode einen Wert mit dem Präfix
## [constant SUMME_UNGUELTIG] und einer laufenden Nummer: Zwei solche Werte sind nie gleich, ein Vergleich zweier
## Summen kann also nicht durch zwei Fehlschläge grün werden.
func summe() -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(kern.abschnitte_schreiben())
	if e.ok and not e.als_text().is_empty():
		return e.als_text()
	_ungueltig_zaehler += 1
	return "%s_%d" % [SUMME_UNGUELTIG, _ungueltig_zaehler]


## Die Werte sind tief kopiert: [method AbschnittSchreiber.werte] teilt Listen mit dem laufenden System, ein Stand
## darf nicht mitlaufen, wenn der Kern danach weiterrechnet.
## Der Stand, den ein Platz nach [method Kern.abschnitte_schreiben] hielte, als [LadeStand] (Schritt 6 bis 11 liest
## ihn): Abschnitte der Fachsysteme, Abschnitt `kern` mit Warteschlange, Besitz, Seed und Zufall. [param eintraege]
## sind die Journal-Einträge nach dem Platz.
## `log_beginn` und `log_ende` sind die Grenzen der letzten echten Sicherung (Abschnitt `kern`, 0 vor jeder). Das Log
## dazwischen entsteht wie in der echten Sicherung (`Kern._log_abschnitt`: [method KommandoLog.ab] als Wertbaum) und
## wird wie beim Laden des Platzes gelesen ([method LogAbschnittLeser.uebernehmen]); die Grenzen aus `kern` gewinnen.
func stand_sichern(eintraege: Array[JournalWiedergabe.Eintrag] = []) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	var log_ende: int = 0
	var log_beginn: int = 0
	for schreiber: AbschnittSchreiber in kern.abschnitte_schreiben(true):
		if schreiber.schluessel == KernAbschnitt.SCHLUESSEL:
			var ka: KernAbschnitt = KernAbschnitt.lesen(schreiber.werte().duplicate(true))
			stand.fehler_wert = ka.fehler_wert
			stand.besitz = ka.besitz
			stand.schlange = ka.schlange
			stand.welt_seed = ka.welt_seed
			stand.zufall = ka.zufall
			if ka.log_ende >= 0:
				log_ende = ka.log_ende
				log_beginn = ka.log_beginn
		else:
			stand.abschnitte[String(schreiber.schluessel)] = LadeStand.Abschnitt.new(schreiber.version,
					schreiber.werte().duplicate(true))
	LogAbschnittLeser.uebernehmen(kern._log.ab(log_beginn, log_ende) if kern._log != null else [], stand)
	stand.log_ende = log_ende
	stand.log_beginn = log_beginn
	stand.kopf.spielzeit_s = kern.spielzeit_s()
	stand.kopf.regeldaten_version = befund.regeln.version()
	stand.kopf.journal_basis = stand.log_ende
	stand.eintraege = eintraege
	return stand
