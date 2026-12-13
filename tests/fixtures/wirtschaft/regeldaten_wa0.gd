## Fixture `WA0`: die Startwerte der Regeldaten von Wirtschaft und Abrechnung (Story 007, GDD
## "Testvoraussetzungen"). Fabrikfunktionen, kein geteilter Zustand: jeder Aufruf baut neu.
## Zahlen stehen als Text im Abschnitt (ADR-0004 §2). Die Klassenwerte `kaufpreis` und
## `betriebskosten_tag` gehören den Weltdaten, nicht dem Abschnitt `wirtschaft`.
class_name RegeldatenWa0
extends RefCounted

## Klasse K (Kennung 1) und Klasse H (Kennung 2) der Weltdaten-Fixture.
const KLASSE_K: StringName = &"K"
const KLASSE_H: StringName = &"H"
## Kaufpreis je Klasse (Rohzahl).
const KAUFPREIS_K: int = 7_200_000
const KAUFPREIS_H: int = 24_000_000
## Betriebskosten je Tag und Klasse (Rohzahl).
const BETRIEBSKOSTEN_TAG_K: int = 800_000
const BETRIEBSKOSTEN_TAG_H: int = 2_600_000

## Werte in der Reihenfolge von [constant WirtschaftRegeldaten.NAMEN].
const WERTE: Array[int] = [100, 2000, 50, 10_000_000, 100, 150, 300, 500, 14]


## Der Abschnitt `wirtschaft` als Wertbaum mit Zahlen als Text.
static func abschnitt() -> Dictionary:
	var d: Dictionary = {}
	for i: int in WirtschaftRegeldaten.NAMEN.size():
		d[String(WirtschaftRegeldaten.NAMEN[i])] = str(WERTE[i])
	return d


## Geprüfte Regeldaten (Ergebnis von Story 001).
static func pruefung() -> WirtschaftRegeldaten.Pruefung:
	return WirtschaftRegeldaten.aus_abschnitt(abschnitt())


## Die Regeldaten selbst; `null`, wenn die Prüfung fehlschlägt.
static func regeldaten() -> WirtschaftRegeldaten:
	return pruefung().regeldaten


## Betriebskosten je Tag der Klasse; 0 für eine unbekannte Klasse.
static func betriebskosten_tag(klasse: StringName) -> int:
	if klasse == KLASSE_K:
		return BETRIEBSKOSTEN_TAG_K
	if klasse == KLASSE_H:
		return BETRIEBSKOSTEN_TAG_H
	return 0


## Kaufpreis der Klasse; 0 für eine unbekannte Klasse.
static func kaufpreis(klasse: StringName) -> int:
	if klasse == KLASSE_K:
		return KAUFPREIS_K
	if klasse == KLASSE_H:
		return KAUFPREIS_H
	return 0
