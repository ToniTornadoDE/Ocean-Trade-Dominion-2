## Modulhülle von Ereignisse (klein) (Ereignisse Story 002, ADR-0005 §1, §5, §8 und §13,
## TR-ereignisse-002, GDD Regel 2).
##
## Sitzt an letzter Stelle der Systemordnung (`ereignisse`). Die Hülle nennt die drei Ereignisarten
## nur als Namen; IDs und Phasen stehen in der Regeldatei (Abschnitt `ereignisse`, `ereignisarten`).
## Sie besitzt keine Kommandoart. Fehlaufrufe zählt der eigene Zähler F, nie [method Fachsystem.fehler_melden]
## (ADR-0005 §13). Über [method apis_verdrahten] holt sie die [FrachtApi] für `nachfrage_faktor`.
## Abschnitt (Story 006), Weltplan und Planen (007), Beginn, Ende und Aufräumen (008).
class_name Ereignisse
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"ereignisse"
## Version des Abschnitts `ereignisse`.
const VERSION: int = 1
## Ereignisart: eine Planung zieht ein neues Ereignis.
const EREIGNIS_PLANEN: StringName = &"ereignis_planen"
## Ereignisart: ein angekündigtes Ereignis beginnt.
const EREIGNIS_BEGINN: StringName = &"ereignis_beginn"
## Ereignisart: ein aktives Ereignis endet.
const EREIGNIS_ENDE: StringName = &"ereignis_ende"

var _einstellungen: KernEinstellungen
var _regeln: EreignisRegeln
var _api: EreignisseApi
var _fracht: FrachtApi = null
## Eigener Fehlerzähler F (ADR-0005 §13); geht nie in E des Kerns.
var _fehler: int = 0
var _zustand: EreignisseZustand = EreignisseZustand.new()
## Häfen der Weltdaten, aufsteigend nach Kennung; der Host setzt sie vor der Gründung.
var _haefen: Array[int] = []
## Zufallsquelle `(quelle, art, index) -> int` des Verlaufs; der Kern bindet sie, die Kopie trägt keine.
var _zufall: Callable = Callable()
var _zufall_rein: Callable = Callable()


## [param einstellungen] wird nur gelesen, [param regeln] sind die geprüften Regeldaten.
func _init(einstellungen: KernEinstellungen, regeln: EreignisRegeln) -> void:
	_einstellungen = einstellungen
	_regeln = regeln
	_api = Aufrufe.new()


## Holt die [FrachtApi], die die Matrix Ereignisse erlaubt (ADR-0005 §8).
func apis_verdrahten(register: ApiRegister) -> void:
	_fracht = register.api(&"fracht", &"FrachtApi") as FrachtApi


## Setzt die Häfen der Weltdaten, unter denen die Planung wählt (GDD Regel 4).
func haefen_setzen(haefen: Array[int]) -> void:
	_haefen = haefen.duplicate()
	_haefen.sort()


## Setzt die Zufallsquelle des Verlaufs `(quelle, art, index) -> int` (bindet der Kern, je Fork neu).
func zufall_setzen(zufall: Callable) -> void:
	_zufall = zufall


## Setzt die reine Zufallsquelle; Ereignisse zieht nur über [method zufall_setzen], der Kern verlangt beide Setzer.
func zufall_rein_setzen(zufall: Callable) -> void:
	_zufall_rein = zufall


## Legt den Weltplan an (GDD Regeln 1 und 9): ein Stammobjekt mit Besitzer 0, Bereich 1 über
## [method Gruendung.stammobjekt_vergeben], k = 0, leere Liste, F = 0 und die erste Planung zur Zeit des Starts.
## Der Kern reiht sie über [method geplante_ereignisse] ein.
func startzustand_anlegen(gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	_zustand = EreignisseZustand.new()
	_fehler = 0
	var quelle_w: int = gruendung.stammobjekt_vergeben(0, 1) if gruendung != null else Kennungen.KEINE_QUELLE
	var jetzt: int = lesesichten.laufzeit_s() if lesesichten != null else 0
	EreignisPlanung.anlegen(_zustand, quelle_w, jetzt)


## Verwirft den Startzustand einer gescheiterten Gründung: kein Weltplan, keine Planung.
func startzustand_verwerfen() -> void:
	_zustand = EreignisseZustand.new()
	_fehler = 0


## Gründungszeit aus Welt-Seed und Weltplan ([method EreignisPlanung.gruendungszeit]), ohne den Zufall des Verlaufs zu
## ändern; 0 ohne eindeutiges Ergebnis.
func gruendungszeit_zurueckrechnen(spielzeit_s: int) -> int:
	var art_id: int = _regeln.art_id(EREIGNIS_PLANEN) if _regeln != null else -1
	if not _zufall_rein.is_valid() or art_id < 0:
		return 0
	return EreignisPlanung.gruendungszeit(_zustand, _regeln, spielzeit_s, art_id, _zufall_rein)


## Die Termine, die der Kern einreiht (Entscheidung TD 2026-12-14): die nächste Planung, je angekündigtem Ereignis sein
## `ereignis_beginn`, je aktivem sein `ereignis_ende`. Quelle ist W, `nummer` ist k des betroffenen Ereignisses.
## Gelaufene Einträge stehen nicht mehr darin; ohne Weltplan ist die Liste leer. Nach der Planung mit k = 2^29 − 1
## fehlt die Planung ([constant EreignisPlanung.KEINE_PLANUNG]).
func geplante_ereignisse() -> Array[Ereignis]:
	var liste: Array[Ereignis] = []
	if _zustand.quelle <= 0:
		return liste
	if _zustand.naechste_planung != EreignisPlanung.KEINE_PLANUNG:
		liste.append(_termin(EREIGNIS_PLANEN, _zustand.naechste_planung, _zustand.k))
	for e: EreignisEintrag in _zustand.eintraege():
		if e.zustand == EreignisEintrag.ANGEKUENDIGT:
			liste.append(_termin(EREIGNIS_BEGINN, e.beginn, e.kennung))
		elif e.zustand == EreignisEintrag.AKTIV:
			liste.append(_termin(EREIGNIS_ENDE, e.beginn + e.dauer, e.kennung))
	return liste


## Die API dieses Systems; ohne Methoden (siehe [EreignisseApi]).
func api() -> EreignisseApi:
	return _api


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Schreibt den Abschnitt `ereignisse` v1 in dieser festen Reihenfolge: `quelle` des Weltplans, k, nächste
## Planung, Zahl der Ereignisse, je Ereignis (nach Kennung aufsteigend) Kennung, Hafen, Anlass als Text,
## Faktor, Beginn, Dauer, Zustand; zuletzt der Fehlerzähler F. Art und Kennung eines Fehlers gehören nicht
## dazu (Entscheidung Sprint 17 V2). Abgeleitetes steht nicht im Abschnitt.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.ganzzahl(_zustand.quelle)
	schreiber.ganzzahl(_zustand.k)
	schreiber.ganzzahl(_zustand.naechste_planung)
	var eintraege: Array[EreignisEintrag] = _zustand.eintraege()
	schreiber.ganzzahl(eintraege.size())
	for e: EreignisEintrag in eintraege:
		schreiber.ganzzahl(e.kennung)
		schreiber.ganzzahl(e.hafen)
		schreiber.text(String(e.anlass))
		schreiber.ganzzahl(e.faktor)
		schreiber.ganzzahl(e.beginn)
		schreiber.ganzzahl(e.dauer)
		schreiber.ganzzahl(e.zustand)
	schreiber.ganzzahl(_fehler)


## Liest Version 1. Bei jedem Fehler (unbekannte Version, zu wenig oder zu viele Werte, falsche Art, negative
## Zahl, unbekannter Zustand, Kennungen nicht aufsteigend) bleibt der Zustand unverändert und das Ergebnis ist `false`.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var neu: EreignisseZustand = EreignisseZustand.new()
	neu.quelle = leser.ganzzahl()
	neu.k = leser.ganzzahl()
	neu.naechste_planung = leser.ganzzahl()
	var anzahl: int = leser.ganzzahl()
	if not leser.ok() or neu.quelle < 0 or neu.k < 0 or neu.naechste_planung < 0 or anzahl < 0:
		return false
	var liste: Array[EreignisEintrag] = []
	var vorige: int = -1
	for i: int in anzahl:
		var e: EreignisEintrag = EreignisEintrag.new()
		e.kennung = leser.ganzzahl()
		e.hafen = leser.ganzzahl()
		e.anlass = StringName(leser.text())
		e.faktor = leser.ganzzahl()
		e.beginn = leser.ganzzahl()
		e.dauer = leser.ganzzahl()
		e.zustand = leser.ganzzahl()
		if not leser.ok() or e.kennung <= vorige or e.hafen < 0 or e.faktor < 0 \
				or e.beginn < 0 or e.dauer < 0 or not EreignisEintrag.zustand_gueltig(e.zustand):
			return false
		vorige = e.kennung
		liste.append(e)
	var f: int = leser.ganzzahl()
	if not leser.ok() or f < 0 or not leser.am_ende():
		return false
	neu.eintraege_ersetzen(liste)
	_zustand = neu
	_fehler = f
	return true


## Der Zustand des Systems (für Tests und die Stories 007 bis 009).
func zustand() -> EreignisseZustand:
	return _zustand


## Unverdrahtete Kopie mit tiefer Kopie des Zustands und dem Stand von F.
func kopieren() -> Fachsystem:
	var kopie: Ereignisse = Ereignisse.new(_einstellungen, _regeln)
	kopie._zustand = _zustand.kopieren()
	kopie._fehler = _fehler
	kopie._haefen = _haefen.duplicate()
	return kopie


## Genau die drei Namen, ohne IDs und Phasen.
func ereignisarten() -> Array[StringName]:
	return [EREIGNIS_PLANEN, EREIGNIS_BEGINN, EREIGNIS_ENDE]


## Ereignisse besitzt keine Kommandoart.
func kommandoarten() -> Array[StringName]:
	return []


## Wirkungsfrei: lehnt jede Art ab.
func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.angenommen = false
	ergebnis.grund = &"unbekannte_art"
	return ergebnis


## Ein Kommando erreicht Ereignisse nie; der Aufruf ist ein Programmfehler, F steigt, die Wirkung ist leer.
func kommando_anwenden(_kommando: Kommando) -> Wirkung:
	_fehler += 1
	return Wirkung.new()


## `ereignis_planen` plant über [EreignisPlanung] (Story 007), `ereignis_beginn` und `ereignis_ende` laufen über
## [EreignisBeginnEnde] (Story 008, `nummer` ist k). Jede andere Art ist ein Fehlaufruf und zählt in F. Fehlt die
## Zufallsquelle oder die ID der Art, zählt F und nichts wird gezogen. Den Folgetermin (`ereignis_ende`) reiht der Kern
## über [method geplante_ereignisse] ein.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	if not ereignisarten().has(ereignis.art):
		_fehler += 1
		return
	if ereignis.art == EREIGNIS_BEGINN or ereignis.art == EREIGNIS_ENDE:
		var beginn_ende: Fehlerzaehler = Fehlerzaehler.new()
		if ereignis.art == EREIGNIS_BEGINN:
			EreignisBeginnEnde.beginn(_zustand, _fracht, ereignis.nummer, ereignis.zeit, beginn_ende)
		else:
			EreignisBeginnEnde.ende(_zustand, ereignis.nummer, beginn_ende)
		_fehler += beginn_ende.wert
		return
	var art_id: int = _regeln.art_id(EREIGNIS_PLANEN) if _regeln != null else -1
	if not _zufall.is_valid() or art_id < 0:
		_fehler += 1
		return
	var zaehler: Fehlerzaehler = Fehlerzaehler.new()
	EreignisPlanung.planen(_zustand, _regeln, _haefen, ereignis.zeit, art_id, _zufall, zaehler)
	_fehler += zaehler.wert


## Die Lesesicht `ereignisse` zur Zeit [param jetzt] (Story 009, GDD Regel 13). Wirkungsfrei; auch ein Fork liest sie
## über seine Kopie.
func lesesicht_aufbauen(jetzt: int) -> EreignisseLesesicht:
	return EreignisseLesesicht.aufbauen(_zustand, _regeln, jetzt)


## Hook für das [LesesichtRegister] (ADR-0005 §3): die Lesesicht zur Laufzeit des Verlaufs. Der Zeitraffer liest daraus
## die beim Laden schon aktiven Ereignisse (ADR-0007 §3, Nachtrag 2026-12-22).
func lesesicht(register: LesesichtRegister) -> Lesesicht:
	return lesesicht_aufbauen(register.laufzeit_s())


## Eigener Fehlerzähler F.
func fehlerzaehler() -> int:
	return _fehler


# Termin für den Kern: Quelle W, `nummer` k; `werte[0]` ist k, damit der Ereignisstrom die Planungsnummer trägt (GDD Regel 14).
func _termin(art: StringName, zeit: int, k: int) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.art = art
	e.zeit = zeit
	e.quelle = _zustand.quelle
	e.nummer = k
	e.werte = PackedInt64Array([k])
	return e


## Rümpfe der [EreignisseApi]; sie hat keine Methoden.
class Aufrufe:
	extends EreignisseApi
