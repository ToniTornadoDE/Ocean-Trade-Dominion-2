## Modulhülle der KI-Reederei (Story 001, GDD Regel 11; ADR-0005 §1, §2, §6; ADR-0002 §8).
##
## Sitzt in der Systemordnung an der Stelle `ki`. Der Zustand ist je KI-Besitzer der Zeitpunkt der letzten
## Änderung der Fächer Beim Laden und Bei Stau (`grundsatz_seit`), Start 0. Das Ereignis `ki_zug`, die
## Zuglogik und die Lesezugriffe sind spätere Stories; die Hülle meldet darum weder Kommando- noch
## Ereignisarten an.
## Format v1, Feldreihenfolge: Anzahl der Besitzer, dann je Besitzer (aufsteigend): Besitzer,
## `grundsatz_seit` Beim Laden, `grundsatz_seit` Bei Stau (beide Weltsekunden, mindestens 0).
## Fehlaufrufe gehen über [method Fachsystem.fehler_melden]; die Hülle hat keinen eigenen Zähler.
class_name KiReederei
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"ki"
## Version des Abschnitts (endgültiges Format v1).
const VERSION: int = 1
## Fach Beim Laden von `grundsatz_seit`.
const FACH_BEIM_LADEN: int = 0
## Fach Bei Stau von `grundsatz_seit`.
const FACH_BEI_STAU: int = 1
## Fehlaufruf: Kommando an die KI; die Hülle besitzt noch keines.
const FEHLER_KOMMANDOART: StringName = &"ki_unbekannte_kommandoart"
## Fehlaufruf: Ereignis an die KI; die Hülle besitzt noch keines.
const FEHLER_EREIGNISART: StringName = &"ki_unbekannte_ereignisart"
## Grund der Ablehnung jedes Kommandos.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"

# KI-Besitzer der Gründung, wie übergeben (Besitzer 0 und Doppelte ergeben keinen Eintrag).
var _ki_besitzer: Array[int]
# Besitzer auf [Beim Laden, Bei Stau] (Array[int] der Länge 2).
var _seit: Dictionary = {}


## [param ki_besitzer] sind die KI-Besitzer der Gründung (MVP: [2]); Besitzer 0 und Doppelte ergeben keinen
## Eintrag.
func _init(ki_besitzer: Array[int]) -> void:
	_ki_besitzer = ki_besitzer.duplicate()


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Die Besitzer mit Eintrag, aufsteigend; leer vor Startzustand oder Laden.
func besitzer() -> Array[int]:
	var ergebnis: Array[int] = []
	for b: int in _seit:
		ergebnis.append(b)
	ergebnis.sort()
	return ergebnis


## Zeitpunkt der letzten Änderung des [param fach] ([constant FACH_BEIM_LADEN] oder [constant FACH_BEI_STAU])
## von [param besitzer_]; 0, wenn er keinen Eintrag hat oder das Fach unbekannt ist.
func grundsatz_seit(besitzer_: int, fach: int) -> int:
	if not _seit.has(besitzer_) or fach < 0 or fach > FACH_BEI_STAU:
		return 0
	return (_seit[besitzer_] as Array)[fach]


## Format v1: siehe Kopf der Datei.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	var geordnet: Array[int] = besitzer()
	schreiber.ganzzahl(geordnet.size())
	for b: int in geordnet:
		schreiber.ganzzahl(b)
		schreiber.ganzzahl(grundsatz_seit(b, FACH_BEIM_LADEN))
		schreiber.ganzzahl(grundsatz_seit(b, FACH_BEI_STAU))


## Liest v1 auf einer Kopie. Eine unbekannte Version, ein fehlendes oder überzähliges Feld, ein Besitzer unter 1
## oder nicht aufsteigend, eine negative Anzahl oder ein negativer Zeitpunkt liefert false und lässt den Zustand
## unverändert.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var anzahl: int = leser.ganzzahl()
	var gelesen: Dictionary = {}
	var letzter: int = 0
	for i: int in maxi(anzahl, 0):
		var b: int = leser.ganzzahl()
		var beim_laden: int = leser.ganzzahl()
		var bei_stau: int = leser.ganzzahl()
		if not leser.ok() or b <= letzter or beim_laden < 0 or bei_stau < 0:
			return false
		letzter = b
		gelesen[b] = [beim_laden, bei_stau]
	if anzahl < 0 or not leser.ok() or not leser.am_ende():
		return false
	_seit = gelesen
	return true


func kopieren() -> Fachsystem:
	var kopie: KiReederei = KiReederei.new(_ki_besitzer)
	for b: int in _seit:
		kopie._seit[b] = (_seit[b] as Array).duplicate()
	return kopie


func ereignisarten() -> Array[StringName]:
	return []


func kommandoarten() -> Array[StringName]:
	return []


## Lehnt jedes Kommando ab; die Hülle besitzt keines.
func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.grund = GRUND_UNBEKANNTE_ART
	ergebnis.angenommen = false
	return ergebnis


## Wirkt nie; ein Aufruf ist ein Fehlaufruf.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_KOMMANDOART, kommando.besitzer)
	return Wirkung.new()


## Wirkt nie; ein Aufruf ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	fehler_melden(FEHLER_EREIGNISART, ereignis.nummer)


## Legt je KI-Besitzer `grundsatz_seit` mit 0 für beide Fächer an (GDD Regel 11).
func startzustand_anlegen(_gruendung: Gruendung, _lesesichten: LesesichtRegister) -> void:
	_seit.clear()
	for b: int in _ki_besitzer:
		if b >= 1 and not _seit.has(b):
			_seit[b] = [0, 0]
