## Modulhülle von Schiffe und Reisen (Schiffe Story 007, ADR-0005 §1, §4, §5, §8 und §13,
## TR-schiffe-003 und 004).
##
## Sitzt an der Stelle `schiffe` der Systemordnung (dritte Stelle) und tritt beim Kern nur als
## [Fachsystem] auf. Die Hülle nennt Ereignisarten und die Kommandoart nur als Namen; IDs, Phasen
## und Nummern stehen in den Regeldaten. Fehlaufrufe gehen über [method Fachsystem.fehler_melden]
## an E des Kerns; es gibt keinen eigenen Fehlerzähler (ADR-0005 §13).
##
## Die APIs anderer Systeme holt die Hülle im Hook `apis_verdrahten` über das [ApiRegister]
## (ADR-0005 §1, Nachtrag 2026-12-12), nicht per Konstruktor. [EngpassApi] kommt in Story 016,
## der ersten Story, die Engpass aufruft. Rümpfe ohne Fachlogik tragen ein explizites `return`.
## Anlegen (010) steht in [SchiffAnlegen], die Prüfkette von `schiffszahl_setzen` (011) in
## [SchiffszahlPruefung]. Fachlogik folgt: Anwenden und Ereignisse und Rückrufe (015 bis 026).
class_name SchiffeSystem
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"schiffe"
## Version des Abschnitts `schiffe`.
const VERSION: int = 1
## Ereignisart: die Liegezeit am Kai endet.
const EREIGNIS_LIEGEZEIT_ENDE: StringName = &"liegezeit_ende"
## Ereignisart: ein Schiff legt ab.
const EREIGNIS_ABFAHRT: StringName = &"abfahrt"
## Ereignisart: ein Schiff erreicht den Hafen.
const EREIGNIS_ANKUNFT: StringName = &"ankunft"
## Kommandoart: Zahl der Schiffe einer Linie setzen (Spieler und KI, derselbe Eintrag).
const ART_SCHIFFSZAHL_SETZEN: StringName = &"schiffszahl_setzen"
## Ablehnungsgrund für eine fremde Kommandoart.
const GRUND_NICHT_UMGESETZT: StringName = &"nicht_umgesetzt"
## Fehlerart: ein Kommando wird ohne Annahme angewendet.
const FEHLER_ANWENDEN: StringName = &"schiffe_anwenden_ohne_pruefung"
## Fehlerart: `schiff_anlegen` wird mit unbekanntem Hafen oder unbekannter Klasse, fremder oder belegter `quelle` gerufen.
const FEHLER_ANLEGEN: StringName = &"schiffe_anlegen_fehlaufruf"
## Schlüssel der Nutzdaten von `schiffszahl_setzen`: die Linie (`quelle`).
const NUTZ_LINIE: String = "linie"
## Schlüssel der Nutzdaten von `schiffszahl_setzen`: die Zielzahl zugeteilter Schiffe.
const NUTZ_SOLL: String = "soll"
## Fehlerart: ein Ereignis erreicht die Hülle, bevor die Behandlung steht (Stories 015 bis 026).
const FEHLER_EREIGNIS: StringName = &"schiffe_ereignis_nicht_behandelt"

var _einstellungen: KernEinstellungen
var _regeldaten: SchiffeRegeldaten
var _welt: WeltLeser
var _api: SchiffeApi
var _umlauf_quelle: SchiffeUmlaufQuelle
var _liniennetz: LiniennetzApi = null
var _fracht: FrachtApi = null
var _lesesichten: LesesichtRegister = null
var _abschnitt: SchiffeAbschnitt = SchiffeAbschnitt.new()


## [param einstellungen] wird nur gelesen; [param regeldaten] und [param welt] sind
## unveränderliche Lesesichten.
func _init(einstellungen: KernEinstellungen, regeldaten: SchiffeRegeldaten, welt: WeltLeser) -> void:
	_einstellungen = einstellungen
	_regeldaten = regeldaten
	_welt = welt
	_api = Aufrufe.new(self)
	_umlauf_quelle = SchiffeUmlaufQuelle.new(welt, regeldaten)


## Holt [LiniennetzApi] und [FrachtApi] (ADR-0005 §1, Nachtrag 2026-12-12). Der Kern ruft den
## Hook auch an Fork-Kopien auf.
func apis_verdrahten(register: ApiRegister) -> void:
	_liniennetz = register.api(&"liniennetz", &"LiniennetzApi") as LiniennetzApi
	_fracht = register.api(&"fracht", &"FrachtApi") as FrachtApi


## Die API, die der Host unter `schiffe` und der Rolle `SchiffeApi` beim Kern anmeldet.
func api() -> SchiffeApi:
	return _api


## Der Port [UmlaufQuelle], den der Host unter `schiffe` und der Rolle `UmlaufQuelle` anmeldet.
func umlauf_quelle() -> UmlaufQuelle:
	return _umlauf_quelle


## Merkt das Register für die Lesesicht des Liniennetzes.
func startzustand_anlegen(_gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten


## Merkt das Register (nach Laden, Gründung und Fork).
func nach_laden_ableiten(lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten


## Zustandsschlüssel `schiffe`.
func schluessel() -> StringName:
	return SCHLUESSEL


## Version des Abschnitts.
func version() -> int:
	return VERSION


## Der Zustand des Systems (Schiffe und Wartezeit-Zähler), Quelle für Lesesicht und Folgestories.
func zustand() -> SchiffeAbschnitt:
	return _abschnitt


## Schreibt den Abschnitt `schiffe`, Version 1; Feldreihenfolge in [SchiffeAbschnitt].
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	_abschnitt.schreiben(schreiber)


## Liest den Abschnitt; bei false bleibt der Zustand unverändert.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	return _abschnitt.lesen(leser, version_)


## Unverdrahtete Kopie mit tiefer Kopie des Zustands.
func kopieren() -> Fachsystem:
	var kopie: SchiffeSystem = SchiffeSystem.new(_einstellungen, _regeldaten, _welt)
	kopie._abschnitt = _abschnitt.kopieren()
	return kopie


## Genau die drei Namen, ohne IDs und Phasen.
func ereignisarten() -> Array[StringName]:
	return [EREIGNIS_LIEGEZEIT_ENDE, EREIGNIS_ABFAHRT, EREIGNIS_ANKUNFT]


## Genau `schiffszahl_setzen`; `schiff_anlegen` ist Teil von `schiff_kaufen`.
func kommandoarten() -> Array[StringName]:
	return [ART_SCHIFFSZAHL_SETZEN]


## Prüft `schiffszahl_setzen` mit der Kette der [SchiffszahlPruefung] (Nutzdaten `linie` und `soll`,
## beide Ganzzahlen; fehlt eine oder hat sie einen anderen Typ, gilt 0 für `linie` und −1 für `soll`).
## Eine fremde Art lehnt es mit [constant GRUND_NICHT_UMGESETZT] ab. Wirkungsfrei, ohne Fehlermeldung.
## Die Lesesicht des Liniennetzes kommt aus dem [LesesichtRegister] (Schlüssel `liniennetz`); fehlt sie,
## ist die Linie unbekannt.
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	if kommando.art != ART_SCHIFFSZAHL_SETZEN:
		ergebnis.grund = GRUND_NICHT_UMGESETZT
		return ergebnis
	var sicht: LiniennetzLesesicht = null
	if _lesesichten != null:
		sicht = _lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht
	ergebnis.grund = SchiffszahlPruefung.pruefen(_abschnitt, _regeldaten, sicht, kommando.besitzer,
			_nutz_ganzzahl(kommando, NUTZ_LINIE, 0), _nutz_ganzzahl(kommando, NUTZ_SOLL, -1))
	ergebnis.angenommen = ergebnis.grund == &""
	return ergebnis


## Ohne Prüfkette gibt es nichts anzuwenden: Programmfehler, E steigt, die Wirkung ist leer.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_ANWENDEN, kommando.besitzer)
	return Wirkung.new()


## Bis die Behandlung steht, ist jedes Ereignis ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	fehler_melden(FEHLER_EREIGNIS, ereignis.quelle)


# Liest eine Ganzzahl aus den Nutzdaten; sonst [param vorgabe] (die Kette lehnt das dann ab).
func _nutz_ganzzahl(kommando: Kommando, schluessel: String, vorgabe: int) -> int:
	var wert: Variant = kommando.nutzdaten.get(schluessel, vorgabe)
	if typeof(wert) == TYPE_INT:
		return wert as int
	return vorgabe


## Rümpfe der [SchiffeApi]; die Fachlogik folgt in den Stories 010 bis 026.
class Aufrufe:
	extends SchiffeApi

	var _haus: SchiffeSystem


	func _init(haus: SchiffeSystem) -> void:
		_haus = haus


	func kai_zugewiesen(_schiff: int) -> void:
		return


	func takt_geaendert(_linie: int) -> void:
		return


	func linie_aufgeloest(_linie: int) -> void:
		return


	func schiff_anlegen_pruefen(besitzer: int, hafen: int, klasse: int) -> PruefErgebnis:
		return SchiffAnlegen.pruefen(_haus._abschnitt, _haus._welt, _haus._regeldaten, besitzer, hafen, klasse)


	func schiff_anlegen(quelle: int, besitzer: int, hafen: int, klasse: int) -> void:
		if not SchiffAnlegen.anlegen(_haus._abschnitt, _haus._welt, quelle, besitzer, hafen, klasse):
			_haus.fehler_melden(SchiffeSystem.FEHLER_ANLEGEN, quelle)
