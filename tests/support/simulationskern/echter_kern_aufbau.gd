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
## Fehlerarten, die der Start meldete (leer bei gutem Start).
var startfehler: Array[StringName] = []


## Baut Kern und Systeme wie der Spielstart und startet sie. [param uhr_start_s] ist die Startzeit der Fake-Uhr.
## Liefert den Aufbau; bei Fehlern steht der Grund in [member startfehler] und [member kern] bleibt ungestartet.
static func bauen(uhr_start_s: int = UHR_START_S) -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.new()
	a.befund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string(DATEN + "regeldaten/regeldaten.json"),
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
	var senke: Callable = func(art: StringName) -> void: a.startfehler.append(art)
	HostStart.starten(e, HostSysteme.bauen(a.befund, einstellungen), a.befund.regeln.welt, senke)
	return a


## Gründet die Welt mit festem Seed und Heimathafen. Liefert true bei Erfolg.
func gruenden() -> bool:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HEIMATHAFEN
	g.welt_seed = WELT_SEED
	return kern.welt_gruenden(g) >= 0


## Legt Linie [constant LINIE] über [constant HAEFEN] und ein Schiff am Heimathafen an, das der Linie zugeteilt wird
## (Teilwirkungen von `linie_kaufen` und `schiff_kaufen`). Der Kern reiht die Termine des Schiffs nach dem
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


## Prüfsumme aller Abschnitte als Text; leer, wenn die Summe nicht bildbar ist.
func summe() -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(kern.abschnitte_schreiben())
	return e.als_text() if e.ok else ""


## Der Stand, den ein Platz nach [method Kern.abschnitte_schreiben] hielte, als [LadeStand] (Schritt 6 bis 11 liest
## ihn): Abschnitte der Fachsysteme, Abschnitt `kern` mit Warteschlange, Besitz, Seed und Zufall. [param eintraege]
## sind die Journal-Einträge nach dem Platz.
func stand_sichern(eintraege: Array[JournalWiedergabe.Eintrag] = []) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for schreiber: AbschnittSchreiber in kern.abschnitte_schreiben():
		if schreiber.schluessel == KernAbschnitt.SCHLUESSEL:
			var ka: KernAbschnitt = KernAbschnitt.lesen(schreiber.werte())
			stand.fehler_wert = ka.fehler_wert
			stand.besitz = ka.besitz
			stand.schlange = ka.schlange
			stand.welt_seed = ka.welt_seed
			stand.zufall = ka.zufall
			if ka.log_ende >= 0:
				stand.log_ende = ka.log_ende
				stand.log_beginn = ka.log_beginn
		else:
			stand.abschnitte[String(schreiber.schluessel)] = LadeStand.Abschnitt.new(schreiber.version,
					schreiber.werte())
	stand.kopf.spielzeit_s = kern.spielzeit_s()
	stand.kopf.regeldaten_version = befund.regeln.version()
	stand.kopf.journal_basis = stand.log_ende
	stand.eintraege = eintraege
	return stand
