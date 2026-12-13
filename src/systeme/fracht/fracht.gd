## Modulhülle von Fracht und Nachfrage (Fracht Story 002, ADR-0005 §1, §5, §8 und §13,
## TR-fracht-001, TR-fracht-007).
##
## Sitzt an der Stelle `fracht` der Systemordnung. Die Hülle hält den [FrachtZustand], nennt die
## vier Ereignisarten nur als Namen (IDs und Phasen stehen in den Regeldaten) und besitzt keine
## Kommandoart. Fehlaufrufe gehen über [method Fachsystem.fehler_melden] an E des Kerns; Fracht
## führt keinen eigenen Fehlerzähler F (ADR-0005 §13, Fracht Story 030). Das GDD nennt noch F.
##
## Die APIs anderer Systeme holt die Hülle später im Hook `apis_verdrahten` (ADR-0005 §1,
## Nachtrag 2026-12-12), nicht per Konstruktor. Rümpfe: Abschnitt (Story 003), Ereignisse
## (Stories 011 und 012), Einplanung (013), Wegplan (015, 017), API-Methoden (018 bis 021).
class_name Fracht
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"fracht"
## Version des Abschnitts (vorläufig, bis Story 003 das Format festlegt).
const VERSION: int = 1
## Ereignisart: Nachfrage wächst und wandert, einmal je Spieltag.
const EREIGNIS_NACHFRAGE_WANDEL: StringName = &"nachfrage_wandel"
## Ereignisart: an einem Hafen entsteht Fracht.
const EREIGNIS_FRACHT_ENTSTEHT: StringName = &"fracht_entsteht"
## Ereignisart: erste Einplanung von `fracht_entsteht` (Quelle der Zufallsziehung beim Start).
const EREIGNIS_FRACHT_START: StringName = &"fracht_start"
## Ereignisart: Phase der Nachfragewellen (Quelle der Zufallsziehung).
const EREIGNIS_NACHFRAGE_PHASE: StringName = &"nachfrage_phase"
## Grund der Ablehnung: Fracht besitzt keine Kommandoart.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"
## Fehlerart: ein Kommando wird angewendet, obwohl Fracht keines besitzt.
const FEHLER_KOMMANDO: StringName = &"fracht_kommando_ohne_besitz"
## Fehlerart: ein Ereignis erreicht die Hülle, bevor die Behandlung steht (Stories 011, 012).
const FEHLER_EREIGNIS: StringName = &"fracht_ereignis_nicht_behandelt"

var _einstellungen: KernEinstellungen
var _regeln: FrachtRegeln
var _zustand: FrachtZustand = FrachtZustand.new()
var _api: FrachtApi


## [param einstellungen] wird nur gelesen, [param regeln] sind die geprüften Regeldaten.
func _init(einstellungen: KernEinstellungen, regeln: FrachtRegeln) -> void:
	_einstellungen = einstellungen
	_regeln = regeln
	_api = Aufrufe.new(self)


## Der Zustand, zum Lesen für Tests und Lesesichten.
func zustand() -> FrachtZustand:
	return _zustand


## Die API, die der Host unter `fracht` und der Rolle `FrachtApi` beim Kern anmeldet.
func api() -> FrachtApi:
	return _api


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Vorläufig leer; Format und Feldreihenfolge legt Story 003 fest.
func abschnitt_schreiben(_schreiber: AbschnittSchreiber) -> void:
	return


## Vorläufig: nimmt nur einen leeren Abschnitt bekannter Version an (Story 003 füllt ihn).
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	return version_ >= 1 and version_ <= VERSION and leser.ok() and leser.am_ende()


## Unverdrahtete Kopie mit tiefer Kopie des Zustands; den Fehler-Port setzt der Fork.
func kopieren() -> Fachsystem:
	var kopie: Fracht = Fracht.new(_einstellungen, _regeln)
	kopie._zustand = _zustand.kopieren()
	return kopie


## Genau die vier Namen, ohne IDs und Phasen.
func ereignisarten() -> Array[StringName]:
	return [EREIGNIS_NACHFRAGE_WANDEL, EREIGNIS_FRACHT_ENTSTEHT, EREIGNIS_FRACHT_START,
			EREIGNIS_NACHFRAGE_PHASE]


## Fracht besitzt keine Kommandoart.
func kommandoarten() -> Array[StringName]:
	return []


## Wirkungsfrei: lehnt jede Art ab, der Kern ordnet Kommandos über `kommandoarten()` zu.
func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.angenommen = false
	ergebnis.grund = GRUND_UNBEKANNTE_ART
	return ergebnis


## Ein Kommando erreicht Fracht nie; der Aufruf ist ein Programmfehler, der Zustand bleibt.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_KOMMANDO, kommando.besitzer)
	return Wirkung.new()


## Bis die Stories 011 und 012 die Behandlung bauen, ist jedes Ereignis ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)


## Setzt den Port am System und am Zustand, damit beide an E des Verlaufs melden.
func fehler_port_setzen(port: FehlerPort) -> void:
	super.fehler_port_setzen(port)
	_zustand.fehler_port_setzen(port)


## Rümpfe der [FrachtApi]; die Fachlogik folgt in den Stories 018 bis 021.
class Aufrufe:
	extends FrachtApi

	var _haus: Fracht


	func _init(haus: Fracht) -> void:
		_haus = haus


	func ladung_holen(_hafen: int, _linie: int, _richtung: Linie.Richtung, _frei: int) -> Array[Posten]:
		var leer: Array[Posten] = []
		return leer


	func ladung_abgeben(_hafen: int, _posten: Array[Posten]) -> void:
		return


	func ladung_zurueck(_hafen: int, _posten: Array[Posten]) -> void:
		return


	func linie_bedient(_linie: int, _bedient: bool) -> void:
		return


	func linie_angelegt(_linie: int) -> void:
		return


	func linie_aufgeloest(_linie: int) -> void:
		return


	func nachfrage_faktor(_hafen: int, _faktor_pm: int, _dauer_s: int) -> bool:
		return false
