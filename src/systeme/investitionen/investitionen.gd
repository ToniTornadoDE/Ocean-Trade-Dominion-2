## Modulhülle von Investitionen und Netzstile (Story 001, GDD Regeln 15 und 18; ADR-0005 §1, §2, §6).
##
## Sitzt in der Systemordnung an der Stelle `investitionen`. Der Zustand ist je Besitzer die aufsteigend
## sortierte Liste der erschlossenen Regionen (GDD Regel 18); die Hülle legt sie leer an. Kaufkommandos,
## Startbesitz (Heimatregion, Linie, Schiff) und Lesesicht sind spätere Stories; die Hülle meldet darum
## weder Kommando- noch Ereignisarten an.
## Format v1, Feldreihenfolge: Anzahl der Besitzer, dann je Besitzer (aufsteigend): Besitzer, Anzahl der
## Regionen, die Regionskennungen (aufsteigend, ohne Doppelte).
## Fehlaufrufe gehen über [method Fachsystem.fehler_melden]; die Hülle hat keinen eigenen Zähler.
class_name Investitionen
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"investitionen"
## Version des Abschnitts (endgültiges Format v1).
const VERSION: int = 1
## Fehlaufruf: Kommando an Investitionen; die Hülle besitzt noch keines.
const FEHLER_KOMMANDOART: StringName = &"investitionen_unbekannte_kommandoart"
## Fehlaufruf: Ereignis an Investitionen; die Hülle besitzt noch keines.
const FEHLER_EREIGNISART: StringName = &"investitionen_unbekannte_ereignisart"
## Grund der Ablehnung jedes Kommandos.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"

# Besitzer der Gründung, wie übergeben (Besitzer 0 und Doppelte ergeben keine Liste).
var _besitzer_der_gruendung: Array[int]
# Geprüfte Regeldaten (Story 002); null, wenn der Host keine übergibt (Tests der Hülle).
var _regeldaten: InvestitionenRegeldaten = null
# Besitzer (aufsteigend) auf seine aufsteigend sortierte Regionsliste (Array[int]).
var _regionen: Dictionary = {}


## [param besitzer] sind die Besitzer der Gründung (ab 1); Besitzer 0 und doppelte Einträge ergeben keine Liste.
## [param regeldaten] sind die geprüften Regeldaten des Abschnitts `investitionen` (ADR-0005 §1, Konstruktor-Abhängigkeit).
func _init(besitzer: Array[int], regeldaten: InvestitionenRegeldaten = null) -> void:
	_besitzer_der_gruendung = besitzer.duplicate()
	_regeldaten = regeldaten


## Die Regeldaten des Systems; `null`, wenn keine übergeben wurden.
func regeldaten() -> InvestitionenRegeldaten:
	return _regeldaten


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Die Besitzer mit Regionsliste, aufsteigend; leer vor Startzustand oder Laden.
func besitzer() -> Array[int]:
	var ergebnis: Array[int] = []
	for b: int in _regionen:
		ergebnis.append(b)
	ergebnis.sort()
	return ergebnis


## Kopie der erschlossenen Regionen von [param besitzer], aufsteigend; leer, wenn er keine Liste hat.
func regionen(besitzer_: int) -> Array[int]:
	var ergebnis: Array[int] = []
	ergebnis.assign(_regionen.get(besitzer_, []))
	return ergebnis


## Format v1: siehe Kopf der Datei.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	var geordnet: Array[int] = besitzer()
	schreiber.ganzzahl(geordnet.size())
	for b: int in geordnet:
		var liste: Array[int] = regionen(b)
		schreiber.ganzzahl(b)
		schreiber.ganzzahl(liste.size())
		for region: int in liste:
			schreiber.ganzzahl(region)


## Liest v1 auf einer Kopie. Eine unbekannte Version, ein fehlendes oder überzähliges Feld, ein Besitzer
## unter 1 oder nicht aufsteigend, eine negative Anzahl oder eine nicht aufsteigende Regionsliste liefert false
## und lässt den Zustand unverändert.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var anzahl: int = leser.ganzzahl()
	var gelesen: Dictionary = {}
	var letzter: int = 0
	for i: int in maxi(anzahl, 0):
		var b: int = leser.ganzzahl()
		var laenge: int = leser.ganzzahl()
		if not leser.ok() or b <= letzter or laenge < 0:
			return false
		letzter = b
		var liste: Array[int] = []
		for j: int in laenge:
			var region: int = leser.ganzzahl()
			if not leser.ok() or (not liste.is_empty() and region <= liste[-1]):
				return false
			liste.append(region)
		gelesen[b] = liste
	if anzahl < 0 or not leser.ok() or not leser.am_ende():
		return false
	_regionen = gelesen
	return true


func kopieren() -> Fachsystem:
	var kopie: Investitionen = Investitionen.new(_besitzer_der_gruendung, _regeldaten)
	for b: int in _regionen:
		kopie._regionen[b] = (_regionen[b] as Array).duplicate()
	return kopie


func ereignisarten() -> Array[StringName]:
	return []


func kommandoarten() -> Array[StringName]:
	return []


## Lehnt jedes Kommando ab; die Hülle besitzt noch keines.
func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.grund = GRUND_UNBEKANNTE_ART
	ergebnis.angenommen = false
	return ergebnis


## Wirkt nie; ein Aufruf ist ein Fehlaufruf. [member Wirkung.alter_wert] bleibt 0: Käufe tragen laut Nachweis (UI
## Requirements) keinen Platzhalter {alt}; die Kaufkommandos selbst folgen mit ihren Stories und lassen ihn ebenfalls 0.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_KOMMANDOART, kommando.besitzer)
	return Wirkung.new()


## Wirkt nie; ein Aufruf ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	fehler_melden(FEHLER_EREIGNISART, ereignis.nummer)


## Legt je Besitzer der Gründung eine leere Regionsliste an. Die Heimatregion (GDD Regel 15) folgt mit der Story
## zum Startbesitz.
func startzustand_anlegen(_gruendung: Gruendung, _lesesichten: LesesichtRegister) -> void:
	_regionen.clear()
	for b: int in _besitzer_der_gruendung:
		if b >= 1 and not _regionen.has(b):
			var leer: Array[int] = []
			_regionen[b] = leer
