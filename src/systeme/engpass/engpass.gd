## Modulhülle von Engpass und Grundsätze (Engpass Story 003, ADR-0005 §1, §4, §8, TR-engpass-002,
## TR-engpass-005, TR-engpass-007).
##
## Sitzt an der Stelle `engpass` der Systemordnung (vierte Stelle) und tritt beim Kern nur als
## [Fachsystem] auf. Einzige Kommandoart ist `grundsatz_setzen`, nur als Name; `kais_setzen` ist
## Teil von `kai_kaufen`, kein Kommando. Keine eigenen Ereignisarten. Fehlaufrufe gehen über
## [method Fachsystem.fehler_melden] an E des Kerns, ohne eigenen Zähler.
##
## [SchiffeApi] holt die Hülle im Hook `apis_verdrahten` über das [ApiRegister] (ADR-0005 §1,
## Nachtrag 2026-12-12), nicht im Konstruktor. Die Methoden der [EngpassApi] halten eine kleine
## Fassade ([Aufrufe]); sie sind Rümpfe, die Fachlogik folgt in den Stories 005 bis 023. Der
## Zustand ist vorläufig leer (Story 006 legt Feldreihenfolge und Lesen fest).
class_name Engpass
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"engpass"
## Version des Abschnitts `engpass`.
const VERSION: int = 1
## Kommandoart: Grundsatz setzen.
const ART_GRUNDSATZ_SETZEN: StringName = &"grundsatz_setzen"
## Ablehnungsgrund, solange die Prüfkette der Art fehlt (Story 015).
const GRUND_NICHT_UMGESETZT: StringName = &"nicht_umgesetzt"
## Ablehnungsgrund für eine fremde Kommandoart.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"
## Fehlerart: ein Kommando wird ohne Annahme angewendet.
const FEHLER_ANWENDEN: StringName = &"engpass_anwenden_ohne_pruefung"
## Fehlerart: ein Ereignis erreicht Engpass, das keine eigenen Ereignisarten hat.
const FEHLER_EREIGNIS: StringName = &"engpass_ereignis_unerwartet"

var _einstellungen: KernEinstellungen
var _regeldaten: EngpassRegeldaten
var _welt: WeltLeser
var _api: EngpassApi
var _schiffe: SchiffeApi = null


## [param einstellungen] wird nur gelesen; [param regeldaten] und [param welt] (für `start_kais`)
## sind unveränderliche Lesesichten.
func _init(einstellungen: KernEinstellungen, regeldaten: EngpassRegeldaten, welt: WeltLeser) -> void:
	_einstellungen = einstellungen
	_regeldaten = regeldaten
	_welt = welt
	_api = Aufrufe.new(self)


## Holt [SchiffeApi] für `kai_zugewiesen` (ADR-0005 §1, Nachtrag 2026-12-12). Der Kern ruft den
## Hook auch an Fork-Kopien auf.
func apis_verdrahten(register: ApiRegister) -> void:
	_schiffe = register.api(&"schiffe", &"SchiffeApi") as SchiffeApi


## Wahr, sobald [SchiffeApi] verdrahtet ist.
func schiffe_verdrahtet() -> bool:
	return _schiffe != null


## Die API, die der Host unter `engpass` und der Rolle `EngpassApi` beim Kern anmeldet.
func api() -> EngpassApi:
	return _api


## Zustandsschlüssel `engpass`.
func schluessel() -> StringName:
	return SCHLUESSEL


## Version des Abschnitts.
func version() -> int:
	return VERSION


## Vorläufig leer: der Abschnitt entsteht in Story 006.
func abschnitt_schreiben(_schreiber: AbschnittSchreiber) -> void:
	return


## Vorläufig: nimmt nur Version 1 ohne Daten an (Story 006 liest den Abschnitt).
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	return version_ == VERSION and leser.ok() and leser.am_ende()


## Unverdrahtete Kopie; der Zustand folgt mit Story 005.
func kopieren() -> Fachsystem:
	return Engpass.new(_einstellungen, _regeldaten, _welt)


## Keine eigenen Ereignisse.
func ereignisarten() -> Array[StringName]:
	return []


## Genau `grundsatz_setzen`; `kais_setzen` ist Teil von `kai_kaufen`.
func kommandoarten() -> Array[StringName]:
	return [ART_GRUNDSATZ_SETZEN]


## Lehnt jede Art ab, bis die Prüfkette steht (Story 015). Wirkungsfrei, ohne Fehlermeldung.
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.angenommen = false
	if kommando.art == ART_GRUNDSATZ_SETZEN:
		ergebnis.grund = GRUND_NICHT_UMGESETZT
	else:
		ergebnis.grund = GRUND_UNBEKANNTE_ART
	return ergebnis


## Ohne Prüfkette gibt es nichts anzuwenden: Programmfehler, E steigt, die Wirkung ist leer.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_ANWENDEN, kommando.besitzer)
	return Wirkung.new()


## Engpass hat keine Ereignisarten; jedes Ereignis ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)


## Rümpfe der [EngpassApi]; die Fachlogik folgt in den Stories 008 bis 023.
class Aufrufe:
	extends EngpassApi

	var _haus: Engpass


	func _init(haus: Engpass) -> void:
		_haus = haus


	func kai_anfragen(_schiff: int, _hafen: int) -> Antwort:
		return Antwort.WARTEN


	func kai_freigeben(_schiff: int, _hafen: int) -> void:
		return


	func kai_verlassen(_schiff: int, _hafen: int) -> void:
		return


	func kais_setzen_pruefen(_hafen: int, _zahl: int) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.angenommen = false
		ergebnis.grund = Engpass.GRUND_NICHT_UMGESETZT
		return ergebnis


	func kais_setzen(_hafen: int, _zahl: int) -> void:
		return


	func lade_regeln(_besitzer: int, _hafen: int) -> LadeRegeln:
		var regeln: LadeRegeln = LadeRegeln.new()
		regeln.umstieg_grenze_teu = _haus._regeldaten.umstieg_grenze_teu
		return regeln
