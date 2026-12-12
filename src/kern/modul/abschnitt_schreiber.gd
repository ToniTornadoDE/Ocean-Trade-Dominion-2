## Schreibt einen Zustandsabschnitt in fester Feldreihenfolge (ADR-0005 §2).
##
## Das System ruft die Methoden in einer im Code dokumentierten Reihenfolge; der Schreiber hält
## die Werte in dieser Reihenfolge. Aus ihnen entsteht der Wertbaum des Spielstands
## ([method kodieren], Kodierer aus Story 001). Die zweite Senke (Prüfsumme, Story 014) liest
## dieselben [method werte]. Zugelassen sind nur Ganzzahl, Text, Bytes, Liste und Tabelle
## (Tabellen-Schlüssel sortiert der Kodierer).
class_name AbschnittSchreiber
extends RefCounted

## Zustandsschlüssel des Systems; setzt der Kern.
var schluessel: StringName = &""
## Version des Abschnitts; setzt der Kern.
var version: int = 0

var _werte: Array = []


## Hängt eine Ganzzahl an.
func ganzzahl(wert: int) -> void:
	_werte.append(wert)


## Hängt einen Text an.
func text(wert: String) -> void:
	_werte.append(wert)


## Hängt Bytes an.
func bytes(wert: PackedByteArray) -> void:
	_werte.append(wert)


## Hängt eine Liste an; die Länge schreibt der Kodierer.
func liste(wert: Array) -> void:
	_werte.append(wert)


## Hängt eine Tabelle an.
func tabelle(wert: Dictionary) -> void:
	_werte.append(wert)


## Die geschriebenen Werte in Schreibreihenfolge.
func werte() -> Array:
	return _werte


## Kodiert die Werte als Liste in das Wertbaum-Format; bei Fehler trägt das Ergebnis den Pfad.
func kodieren() -> WertbaumKodierer.Ergebnis:
	return WertbaumKodierer.kodieren(_werte)
