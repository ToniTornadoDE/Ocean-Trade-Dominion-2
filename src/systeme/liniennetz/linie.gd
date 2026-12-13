## Zustand einer Linie (Liniennetz Story 003, GDD Core Rules 1 bis 5, TR-liniennetz-001).
##
## Feldreihenfolge nach Regel 1: `quelle`, `besitzer`, `haefen`, `takt_stufe`, `takt_seit`, `status`,
## je Richtung `letzte_abfahrt`, `letzte_gefahren`, `abstaende` (in [RichtungZustand]), dann
## `zaehler_abfahrt`. Diese Reihenfolge schreibt Story 004 in den Abschnitt.
## Die Linie hat kein Feld für eine Eingriffs-ID und keines für Tags (ADR-0001 Entscheidung 5).
## `quelle`, `besitzer` und die Hafenfolge ändern sich nach dem Bau nie (Regel 5): kein Setter.
## Die Rückrichtung wird aus `haefen` abgeleitet, nicht gespeichert.
class_name Linie
extends RefCounted

## Wert für "noch nie" bei Zeitfeldern.
const KEINE: int = RichtungZustand.KEINE

## Status der Linie (GDD States and Transitions); Aufgelöst ist Endzustand.
enum Status { AKTIV, AUFGELOEST }
## Richtung der Fahrt: `HIN` in Folge der Häfen, `ZURUECK` in umgekehrter Folge.
enum Richtung { HIN, ZURUECK }

## Stammobjekt-Kennung der Linie.
var quelle: int:
	get:
		return _quelle
## Besitzer der Linie.
var besitzer: int:
	get:
		return _besitzer
## Hafenfolge in Richtung `HIN`. Nur lesen: der Aufrufer ändert die Liste nie (Regel 5).
var haefen: Array[int]:
	get:
		return _haefen
## Stufe aus `takt_stufen_s`.
var takt_stufe: int = 0
## Kommandosekunde des letzten Taktwechsels, sonst [constant KEINE].
var takt_seit: int = KEINE
## Aktiv oder Aufgelöst.
var status: Status = Status.AKTIV
## Zustand der Richtung `HIN`.
var hin: RichtungZustand = RichtungZustand.new()
## Zustand der Richtung `ZURUECK`.
var zurueck: RichtungZustand = RichtungZustand.new()
## Zähler `abfahrt` der Kennungen von Abfahrten.
var zaehler_abfahrt: int = 0

var _quelle: int = 0
var _besitzer: int = 0
var _haefen: Array[int] = []


## Legt eine Linie an; `p_haefen` wird kopiert. Prüfung der Folge ist nicht Sache dieser Klasse.
func _init(p_quelle: int = 0, p_besitzer: int = 0, p_haefen: Array[int] = [], p_takt_stufe: int = 0) -> void:
	_quelle = p_quelle
	_besitzer = p_besitzer
	_haefen = p_haefen.duplicate()
	takt_stufe = p_takt_stufe


## Zustand der Richtung `r`.
func richtung(r: Richtung) -> RichtungZustand:
	return hin if r == Richtung.HIN else zurueck


## Hafenfolge der Richtung `r`; `ZURUECK` ist die umgekehrte Folge (neue Liste).
func haefen_in_richtung(r: Richtung) -> Array[int]:
	var folge: Array[int] = _haefen.duplicate()
	if r == Richtung.ZURUECK:
		folge.reverse()
	return folge


## Erster Wendehafen, sonst [constant KEINE] bei leerer Folge.
func wendehafen_erster() -> int:
	return _haefen[0] if not _haefen.is_empty() else KEINE


## Letzter Wendehafen, sonst [constant KEINE] bei leerer Folge.
func wendehafen_letzter() -> int:
	return _haefen[_haefen.size() - 1] if not _haefen.is_empty() else KEINE


## Liefert eine tiefe, unabhängige Kopie (Fork). Kein flaches `duplicate()`.
func kopieren() -> Linie:
	var kopie: Linie = Linie.new(_quelle, _besitzer, _haefen, takt_stufe)
	kopie.takt_seit = takt_seit
	kopie.status = status
	kopie.hin = hin.kopieren()
	kopie.zurueck = zurueck.kopieren()
	kopie.zaehler_abfahrt = zaehler_abfahrt
	return kopie
