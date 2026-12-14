## Modulhülle von Ereignisse (klein) (Ereignisse Story 002, ADR-0005 §1, §5, §8 und §13,
## TR-ereignisse-002, GDD Regel 2).
##
## Sitzt an letzter Stelle der Systemordnung (`ereignisse`). Die Hülle nennt die drei Ereignisarten
## nur als Namen; IDs und Phasen stehen in der Regeldatei (Abschnitt `ereignisse`, `ereignisarten`).
## Sie besitzt keine Kommandoart. Fehlaufrufe zählt der eigene Zähler F, nie [method Fachsystem.fehler_melden]
## (ADR-0005 §13). Über [method apis_verdrahten] holt sie die [FrachtApi] für `nachfrage_faktor`.
## Rümpfe: Abschnitt (Story 006), Weltplan und Planen (007), Beginn und Ende (008).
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


## [param einstellungen] wird nur gelesen, [param regeln] sind die geprüften Regeldaten.
func _init(einstellungen: KernEinstellungen, regeln: EreignisRegeln) -> void:
	_einstellungen = einstellungen
	_regeln = regeln
	_api = Aufrufe.new()


## Holt die [FrachtApi], die die Matrix Ereignisse erlaubt (ADR-0005 §8).
func apis_verdrahten(register: ApiRegister) -> void:
	_fracht = register.api(&"fracht", &"FrachtApi") as FrachtApi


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


## Die drei Arten sind Rümpfe (Stories 007 und 008); jede andere Art ist ein Fehlaufruf und zählt in F.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	if not ereignisarten().has(ereignis.art):
		_fehler += 1


## Eigener Fehlerzähler F.
func fehlerzaehler() -> int:
	return _fehler


## Rümpfe der [EreignisseApi]; sie hat keine Methoden.
class Aufrufe:
	extends EreignisseApi
