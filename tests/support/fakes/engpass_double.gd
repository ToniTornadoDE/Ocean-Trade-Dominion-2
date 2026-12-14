## `EG-Double` (Engpass und Grundsätze) für die Integrationstests von Schiffe und Reisen
## (Schiffe Story 006, ADR-0008 §3). Konkrete Unterklasse von [EngpassApi]: eine Kaizahl je Hafen
## (Standard 1), Antworten in Anfragereihenfolge, ein Protokoll der drei Schiffe-Aufrufe.
##
## Keine echte Uhr, keine Zufallsquelle. Der Besitzer im Protokoll ist [method Kennungen.besitzer_von]
## der `quelle` des Schiffs. Wird ein Kai frei, ruft das Double für das nächste wartende Schiff
## `kai_zugewiesen` bei der mit [method schiffe_setzen] gesetzten [SchiffeApi], Schiff für Schiff.
class_name EngpassDouble
extends EngpassApi

## Kaizahl an Häfen ohne eigenen Eintrag.
const STANDARD_KAIS: int = 1

## Protokoll: je Aufruf ein Eintrag mit `aufruf` (StringName), `besitzer`, `hafen`, `schiff`.
var protokoll: Array[Dictionary] = []
## Schiffe in der Reihenfolge, in der `kai_zugewiesen` gerufen wurde.
var zuweisungen: Array[int] = []

var _kais: Dictionary[int, int] = {}
var _belegt: Dictionary[int, Array] = {}
var _warteschlange: Dictionary[int, Array] = {}
var _schiffe: SchiffeApi = null


## Baut das Double. [param kais_je_hafen] bildet Hafen auf Kaizahl ab; fehlende Häfen haben
## [constant STANDARD_KAIS].
func _init(kais_je_hafen: Dictionary[int, int] = {}) -> void:
	_kais = kais_je_hafen.duplicate()


## Setzt die [SchiffeApi], die `kai_zugewiesen` empfängt.
func schiffe_setzen(api: SchiffeApi) -> void:
	_schiffe = api


## Kaizahl am Hafen [param hafen].
func kais(hafen: int) -> int:
	return _kais.get(hafen, STANDARD_KAIS)


## Zahl der belegten Kais am Hafen [param hafen].
func belegt(hafen: int) -> int:
	return _liste(_belegt, hafen).size()


## Wartende Schiffe am Hafen [param hafen] in Anfragereihenfolge.
func wartende(hafen: int) -> Array[int]:
	var ergebnis: Array[int] = []
	for s: int in _liste(_warteschlange, hafen):
		ergebnis.append(s)
	return ergebnis


## Anzahl der Protokolleinträge des Aufrufs [param aufruf].
func anzahl(aufruf: StringName) -> int:
	var n: int = 0
	for e: Dictionary in protokoll:
		if e["aufruf"] == aufruf:
			n += 1
	return n


func kai_anfragen(schiff: int, hafen: int) -> Antwort:
	_protokollieren(&"kai_anfragen", schiff, hafen)
	if belegt(hafen) < kais(hafen):
		_liste(_belegt, hafen).append(schiff)
		return Antwort.AM_KAI
	_liste(_warteschlange, hafen).append(schiff)
	return Antwort.WARTEN


func kai_freigeben(schiff: int, hafen: int) -> void:
	_protokollieren(&"kai_freigeben", schiff, hafen)
	var belegte: Array = _liste(_belegt, hafen)
	belegte.erase(schiff)
	var schlange: Array = _liste(_warteschlange, hafen)
	while belegte.size() < kais(hafen) and not schlange.is_empty():
		var naechstes: int = schlange.pop_front()
		belegte.append(naechstes)
		zuweisungen.append(naechstes)
		if _schiffe != null:
			_schiffe.kai_zugewiesen(naechstes)


func kai_verlassen(schiff: int, hafen: int) -> void:
	_protokollieren(&"kai_verlassen", schiff, hafen)
	_liste(_warteschlange, hafen).erase(schiff)


func kais_setzen_pruefen(_besitzer: int, _hafen: int, _zahl: int) -> PruefErgebnis:
	return PruefErgebnis.new()


func kais_setzen(_besitzer: int, hafen: int, zahl: int) -> void:
	_kais[hafen] = zahl


func lade_regeln(_besitzer: int, _hafen: int) -> LadeRegeln:
	return LadeRegeln.new()


func wert_ersatz(_herkunft: int, _ziel: int) -> int:
	return 0


func _liste(speicher: Dictionary[int, Array], hafen: int) -> Array:
	if not speicher.has(hafen):
		speicher[hafen] = []
	return speicher[hafen]


func _protokollieren(aufruf: StringName, schiff: int, hafen: int) -> void:
	protokoll.append({"aufruf": aufruf, "besitzer": Kennungen.besitzer_von(schiff), "hafen": hafen, "schiff": schiff})
