## Wächter der Generation auf Seiten des Kerns (GDD Regel 26, ADR-0002 §4 und §6).
##
## Jeder Tab beansprucht beim Laden eine höhere Generation und gewinnt damit. Den Vergleich mit der
## gespeicherten Generation macht der Speicher in derselben Transaktion wie das Schreiben; meldet er
## bei irgendeinem Schreibauftrag (Platz, Journal-Eintrag, Kürzen, Store klein) [code]woanders_geoeffnet[/code],
## hat ein anderer Tab eine höhere Generation. Diese Klasse hält das fest: einmal gemeldet, bleibt es bis
## zum Neuladen (neuer Kern) gemeldet, und [signal woanders_gemeldet] kommt genau einmal.
## Auch die Antwort auf [method SpeicherPort.welt_anlegen] zählt: Eine Gründung, die mit „woanders“ endet,
## erreicht den Wächter über [signal SpeicherPort.welt_angelegt] (Story 054, AC-B9).
## Sie schreibt selbst nichts; der Kern geht darauf nach Pausiert und schreibt nicht mehr.
class_name Generation
extends RefCounted

## Der Speicher hat „woanders geöffnet“ gemeldet (einmal je Wächter).
signal woanders_gemeldet

## Ergebnis eines Schreibauftrags, das eine höhere Generation anzeigt.
const ERGEBNIS_WOANDERS: StringName = &"woanders_geoeffnet"

var _speicher: SpeicherPort
var _woanders: bool = false


## Bindet den Wächter an [param speicher] und hört dessen Schreibergebnisse ab.
func _init(speicher: SpeicherPort) -> void:
	_speicher = speicher
	_speicher.geschrieben.connect(_auf_geschrieben)
	_speicher.welt_angelegt.connect(_auf_geschrieben)


## true, nachdem ein Schreibauftrag „woanders geöffnet“ ergab.
func woanders() -> bool:
	return _woanders


## Die Generation, die dieser Tab beansprucht hat (0 vor dem Laden).
func eigene() -> int:
	return _speicher.generation()


## Löst den Wächter vom Speicher; spätere Antworten zählen nicht mehr.
func loesen() -> void:
	if _speicher.geschrieben.is_connected(_auf_geschrieben):
		_speicher.geschrieben.disconnect(_auf_geschrieben)
	if _speicher.welt_angelegt.is_connected(_auf_geschrieben):
		_speicher.welt_angelegt.disconnect(_auf_geschrieben)


func _auf_geschrieben(_auftrag_id: int, ergebnis: StringName) -> void:
	if ergebnis != ERGEBNIS_WOANDERS or _woanders:
		return
	_woanders = true
	woanders_gemeldet.emit()
