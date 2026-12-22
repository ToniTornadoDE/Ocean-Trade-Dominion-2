## Startstelle der Fachsysteme (host/024, ADR-0003, ADR-0005): meldet eine fertige Liste von Systemen beim Kern an,
## ruft `Kern.starten` und danach den [Startweg]. Die Stelle baut keine Systeme und hält keinen Zustand; wer die
## Systeme baut (und aus welchen Regeldaten), entscheidet der Aufrufer.
## Reihenfolge: [method Startweg.vor_start], Anmeldung (dazu die [WirtschaftApi] der Wirtschaft, host/025),
## `Kern.starten`, Brennpunkte-Adapter ([HostBrennpunkte], einstieg/006), Prognose (Anmeldung am Kern und am Planer),
## [method Startweg.nach_start].
## Engpass holt die [WirtschaftApi] selbst in `apis_verdrahten`.
## Scheitert ein Schritt, setzt die Stelle [member Host.Ergebnis.fehler] und ruft die späteren Schritte nicht.
class_name HostStart
extends RefCounted

## Fehlerart: `Kern.starten` lehnte den Start ab (zum Beispiel doppelte Arten oder eine unbesetzte Stelle).
const FEHLER_KERN_START: StringName = &"kern_start"
## Fehlerart: Der Startweg nach dem Kernstart konnte nicht laufen (Weltdaten fehlen).
const FEHLER_STARTWEG: StringName = &"startweg"
## Fehlerart: Die Adapter von Brennpunkte konnten nicht gebaut werden (Weltdaten oder Liniennetz-Regeldaten fehlen).
const FEHLER_BRENNPUNKTE: StringName = &"brennpunkte"
## Fehlerart: Ein System meldet eine Kommandoart an, die in der Tabelle `kommandoarten` der Regeldaten fehlt (ADR-0005 §4).
const FEHLER_KOMMANDOART: StringName = &"kommandoart_ohne_nummer"
## Fehlerart: Den Regeldaten fehlt der Abschnitt `kern` mit `ereignisse_je_sekunde_max` (GDD simulationskern, Klasse A).
const FEHLER_KERN_REGELDATEN: StringName = &"kern_regeldaten"


## Startet den Kern von [param e] mit [param systeme] und übergibt [param welt] über den Startweg.
## Liefert `true`, wenn alles lief. Trägt [param e] schon einen Fehler oder hat keinen Kern, geschieht nichts
## (`false`, ohne neue Fehlerart). [param fehler_senke] (`func(art: StringName) -> void`) erhält jede neue
## Fehlerart genau einmal; ungültig heißt `push_error`. Die Fehlerart geht nie an den FehlerPort (E bleibt).
static func starten(e: Host.Ergebnis, systeme: Array[Fachsystem], welt: WeltLeser, fehler_senke: Callable) -> bool:
	if e == null or e.kern == null or e.fehler != &"":
		return false
	Startweg.vor_start(e.kern)
	e.startweg_vor_aufrufe += 1
	# ADR-0005 §4: Eine angemeldete Kommandoart ohne Nummer in den Regeldaten ist ein Ladefehler; der Kern startet nicht.
	if e.befund != null and e.befund.regeln != null:
		var fehlend: Array[StringName] = fehlende_kommandoarten(systeme, e.befund.regeln.kommandoart_nummern())
		if not fehlend.is_empty():
			e.fehler_grund = "Kommandoart ohne Nummer in den Regeldaten: %s" % ", ".join(PackedStringArray(fehlend))
			_fehler_setzen(e, FEHLER_KOMMANDOART, fehler_senke)
			return false
		# Ohne den Wert ließe der Kern nur ein Ereignis je Spielsekunde laufen, schöbe die übrigen auf und zählte Fehler.
		if e.kern.ereignisse_je_sekunde_max() < 1:
			e.fehler_grund = "Regeldaten ohne kern.%s" % WeltSchema.KERN_EREIGNISSE_JE_SEKUNDE_MAX
			_fehler_setzen(e, FEHLER_KERN_REGELDATEN, fehler_senke)
			return false
	for system: Fachsystem in systeme:
		e.kern.modul_registrieren(system)
	_wirtschaft_anmelden(e.kern, systeme)
	_apis_anmelden(e.kern, systeme)
	if not e.kern.starten():
		_fehler_setzen(e, FEHLER_KERN_START, fehler_senke)
		return false
	# Ohne Befund im Ergebnis gibt es keine Regeldaten für die Adapter: host_start_test und host_start_wirtschaft_test
	# bauen ihr Ergebnis ohne Befund. Der Host setzt ihn immer; ein Fehler wäre dort ein Rückschritt der Tests.
	if e.befund != null and not HostBrennpunkte.am_ergebnis_verdrahten(e):
		_fehler_setzen(e, FEHLER_BRENNPUNKTE, fehler_senke)
		return false
	# Ohne Befund keine Regeldaten für die Fork-Adapter (wie bei den Brennpunkte-Adaptern oben: Tests bauen ihr Ergebnis
	# ohne Befund); dann entsteht keine Prognose.
	if e.befund != null:
		_prognose_anmelden(e, welt)
	e.startweg_nach_aufrufe += 1
	if not Startweg.nach_start(e.kern, welt):
		_fehler_setzen(e, FEHLER_STARTWEG, fehler_senke)
		return false
	return true


# Baut die Prognose (Prognose Story 001), meldet sie am Kern an und setzt ihren Rechner am Planer. Der Kern ruft den Host
# nie: Die Fabrik für die Brennpunkte-Adapter eines Forks reicht der Host der Prognose ein (AC-4).
static func _prognose_anmelden(e: Host.Ergebnis, welt: WeltLeser) -> void:
	var befund: LadeBefund = e.befund
	var fabrik: Callable = func(fork: KernFork) -> RefCounted: return HostBrennpunkte.fuer_fork(fork, befund)
	var prognose: Prognose = Prognose.new(fabrik)
	e.kern.prognose = prognose
	e.kern.rechen_planer().prognose_setzen(prognose.rechner() as RechenPlaner.PrognoseRechner)
	_prognose_verdrahten(e, prognose, welt)


# Verdrahtet die Messung (Prognose Story 020, AC-3): Einstellungen der Klasse B, `bk_min` (kleinstes `betriebskosten_tag`
# der Weltdaten) und die Quelle über die Lesesicht der Wirtschaft im Fork; als Uhr dient der Messer der Scheiben, sofern
# der Host sie hat (der Produktionsstart legt `HostScheiben` immer an). Ein Eintrag mit `betriebskosten_tag` unter 1 zählt für
# `bk_min` nicht: `Prognose.bk_min_setzen` verlangt mindestens 1 (der Bezug `basis_m` rechnet nie mit 0); die Lader der
# Weltdaten lassen solche Kosten ohnehin nicht zu. Ohne Einstellungen im Befund bleibt die Prognose unverdrahtet und startet keinen Lauf.
static func _prognose_verdrahten(e: Host.Ergebnis, prognose: Prognose, welt: WeltLeser) -> void:
	if e.befund.prognose_einstellungen == null:
		return
	prognose.einstellungen_setzen(e.befund.prognose_einstellungen)
	var bk_min: int = 0
	if welt != null:
		for klasse: int in welt.klassen():
			var kosten: int = welt.betriebskosten_tag(klasse)
			if kosten >= 1 and (bk_min == 0 or kosten < bk_min):
				bk_min = kosten
	if bk_min >= 1:
		prognose.bk_min_setzen(bk_min)
	var fabrik: Callable = func(fork: KernFork) -> PrognoseWertQuelle: return PrognoseWirtschaftQuelle.new(fork)
	var uhr: Callable = e.scheiben.messen_us if e.scheiben != null else Callable()
	prognose.messung_verdrahten(fabrik, uhr)


# Meldet die WirtschaftApi der Wirtschaft in der Liste an, damit Fracht und Engpass sie in `apis_verdrahten` holen (host/025 AC-1, engpass/037).
# Ohne Wirtschaft in der Liste meldet die Stelle nichts an; `Kern.starten` lehnt die fehlende Stelle dann ab.
static func _wirtschaft_anmelden(kern: Kern, systeme: Array[Fachsystem]) -> void:
	var wirtschaft: Wirtschaft = _wirtschaft_suchen(systeme)
	if wirtschaft != null:
		kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", wirtschaft.api())


# Meldet die APIs der Fachsysteme an, die andere in `apis_verdrahten` holen (ADR-0005 §8, Matrix): Liniennetz,
# Schiffe, Engpass, Fracht und Reederei-Identität (Nachtrag 2026-12-20). Stubs und andere Klassen melden nichts an.
static func _apis_anmelden(kern: Kern, systeme: Array[Fachsystem]) -> void:
	for system: Fachsystem in systeme:
		if system is Liniennetz:
			kern.api_anmelden(&"liniennetz", &"LiniennetzApi", (system as Liniennetz).api())
		elif system is SchiffeSystem:
			kern.api_anmelden(&"schiffe", &"SchiffeApi", (system as SchiffeSystem).api())
			kern.api_anmelden(&"schiffe", &"UmlaufQuelle", (system as SchiffeSystem).umlauf_quelle())
		elif system is Engpass:
			kern.api_anmelden(&"engpass", &"EngpassApi", (system as Engpass).api())
		elif system is Fracht:
			kern.api_anmelden(&"fracht", &"FrachtApi", (system as Fracht).api())
		elif system is Identitaet:
			kern.api_anmelden(&"identitaet", &"IdentitaetApi", (system as Identitaet).api())


static func _wirtschaft_suchen(systeme: Array[Fachsystem]) -> Wirtschaft:
	for system: Fachsystem in systeme:
		if system is Wirtschaft:
			return system as Wirtschaft
	return null


static func _fehler_setzen(e: Host.Ergebnis, art: StringName, senke: Callable) -> void:
	e.fehler = art
	if senke.is_valid():
		senke.call(art)
	else:
		push_error("Host-Startfehler: %s" % art)


## Kommandoarten der [param systeme], die in [param nummern] (Kommandoart auf Nummer, [method Regeldaten.kommandoart_nummern])
## fehlen, in Reihenfolge der Liste und je System in Anmeldereihenfolge. Leer bei leerer Tabelle: Ohne Tabelle prüft die
## Stelle nichts (Tests ohne Regeldaten).
static func fehlende_kommandoarten(systeme: Array[Fachsystem], nummern: Dictionary) -> Array[StringName]:
	var fehlend: Array[StringName] = []
	if nummern.is_empty():
		return fehlend
	for system: Fachsystem in systeme:
		for art: StringName in system.kommandoarten():
			if not nummern.has(art) and not fehlend.has(art):
				fehlend.append(art)
	return fehlend
