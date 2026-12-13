## Meldestelle für Fehlaufrufe eines Verlaufs (GDD Regel 7, ADR-0005 §8 und §13, Story 046).
##
## Ein Port gehört genau einem Verlauf und umhüllt dessen [Fehlerzaehler] E. Der Kern hält einen
## Port für den Hauptverlauf, jeder Fork einen eigenen für seinen Zähler. Ein Fachsystem erhält den
## Port seines Verlaufs ([method Fachsystem.fehler_port_setzen]) und ruft [method melden]
## über [method Fachsystem.fehler_melden]. Der Zustand des Aufrufers bleibt unberührt.
##
## Den ersten Fehler (Art, Schlüssel) merkt der Port als Verwaltungsdatum: Er liegt weder im Zustand
## noch in der Prüfsumme. Der Host protokolliert ihn lokal. Es gibt keine Signale.
class_name FehlerPort
extends RefCounted

var _zaehler: Fehlerzaehler
var _hat_erste: bool = false
var _erste_art: StringName = &""
var _erster_schluessel: int = 0


## Der Port meldet in [param zaehler]; ohne Angabe legt er einen neuen Zähler an.
func _init(zaehler: Fehlerzaehler = null) -> void:
	_zaehler = zaehler if zaehler != null else Fehlerzaehler.new()


## Meldet einen Fehlaufruf: E steigt um 1 (sättigt bei [constant Fehlerzaehler.GRENZE]). Die erste
## Meldung merkt Art und Schlüssel; spätere überschreiben sie nicht.
func melden(art: StringName, schluessel: int) -> void:
	_zaehler.erhoehen()
	if not _hat_erste:
		_hat_erste = true
		_erste_art = art
		_erster_schluessel = schluessel


## Setzt E und die erste Meldung zurück (Gründung einer neuen Welt, Story 051). Der Zähler bleibt
## dasselbe Objekt, damit Lauf, Dienst und Fachsysteme ihn weiter halten.
func zuruecksetzen() -> void:
	_zaehler.wert = 0
	_hat_erste = false
	_erste_art = &""
	_erster_schluessel = 0


## E dieses Verlaufs.
func wert() -> int:
	return _zaehler.wert


## Der Zähler E, den der Port umhüllt.
func zaehler() -> Fehlerzaehler:
	return _zaehler


## true, sobald eine Meldung einging.
func hat_ersten_fehler() -> bool:
	return _hat_erste


## Art der ersten Meldung; leer, solange keine einging.
func erste_art() -> StringName:
	return _erste_art


## Schlüssel der ersten Meldung; 0, solange keine einging.
func erster_schluessel() -> int:
	return _erster_schluessel
