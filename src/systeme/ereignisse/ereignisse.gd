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


## Vorläufig leer: der Abschnitt entsteht in Story 006.
func abschnitt_schreiben(_schreiber: AbschnittSchreiber) -> void:
	return


## Vorläufig: nimmt nur Version 1 ohne Daten an (Story 006 liest den Abschnitt).
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	return version_ == VERSION and leser.ok() and leser.am_ende()


## Unverdrahtete Kopie mit dem Stand von F.
func kopieren() -> Fachsystem:
	var kopie: Ereignisse = Ereignisse.new(_einstellungen, _regeln)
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
