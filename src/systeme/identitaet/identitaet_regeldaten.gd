## Regeldaten des Abschnitts `identitaet` und ihre Prüfung (Reederei-Identität Story 001, AC-5, und Story 003; GDD
## Regel 5 und 6; ADR-0004 Abschnitt 2, 4 und 5). Der Abschnitt trägt `spieler_heimathafen`, die Kennung des
## Heimathafens von Besitzer 1 (Hafenkennung der Weltdaten), und `hausfarben`, die Liste der Hausfarben-Schlüssel
## (nicht leer, ohne Doppelte; die Hex-Werte stehen nur in `hausfarben.json`). Beides ist Klasse A.
## Das Objekt ist nach dem Bau unveränderlich; `pruefen` und `aus_abschnitt` sind reine Funktionen.
class_name IdentitaetRegeldaten
extends RefCounted

## Schlüssel des Abschnitts in den Regeldaten.
const ABSCHNITT: StringName = &"identitaet"
## Name des Werts.
const SPIELER_HEIMATHAFEN: StringName = &"spieler_heimathafen"
## Name der Schlüsselliste der Hausfarben.
const HAUSFARBEN: StringName = &"hausfarben"

## Kennung des Heimathafens von Besitzer 1.
var spieler_heimathafen: int:
	get:
		return _spieler_heimathafen

## Schlüssel der Hausfarben in der Reihenfolge der Regeldaten (Kopie).
var hausfarben: Array[StringName]:
	get:
		return _hausfarben.duplicate()

var _spieler_heimathafen: int = 0
var _hausfarben: Array[StringName] = []


## Ergebnis einer Prüfung: `fehler` nennt die Namen verletzter Werte; `regeldaten` ist bei einem Fehler `null`.
class Pruefung extends RefCounted:
	## Namen der verletzten Werte; leer heißt gültig.
	var fehler: Array[StringName] = []
	## Die geprüften Regeldaten; `null` bei einem Fehler.
	var regeldaten: IdentitaetRegeldaten = null
	## Art des Fehlers: `feld_fehlt`, `nicht_ganzzahlig`, `bereich` oder `verweis`; leer ohne Fehler.
	var art: StringName = &""

	## Wahr, wenn kein Fehler vorliegt.
	func ok() -> bool:
		return fehler.is_empty()


## Prüft [param hafen] gegen die Hafenkennungen [param haefen] der Weltdaten und [param schluessel] als Liste der
## Hausfarben-Schlüssel (nicht leer, jeder Schlüssel ein nicht leerer Text, keine Doppelten).
static func pruefen(hafen: int, haefen: Array[int], schluessel: Array[StringName]) -> Pruefung:
	var p: Pruefung = Pruefung.new()
	if not haefen.has(hafen):
		p.fehler.append(SPIELER_HEIMATHAFEN)
		p.art = &"verweis"
		return p
	if schluessel.is_empty():
		p.fehler.append(HAUSFARBEN)
		p.art = &"bereich"
		return p
	var gesehen: Dictionary = {}
	for k: StringName in schluessel:
		if String(k).is_empty() or gesehen.has(k):
			p.fehler.append(HAUSFARBEN)
			p.art = &"bereich"
			return p
		gesehen[k] = true
	var r: IdentitaetRegeldaten = IdentitaetRegeldaten.new()
	r._spieler_heimathafen = hafen
	r._hausfarben = schluessel.duplicate()
	p.regeldaten = r
	return p


## Liest den Abschnitt (Zahlen als Text, ADR-0004 Abschnitt 2) und prüft ihn gegen [param haefen].
## Ein fehlender oder nicht ganzzahliger Wert ist ein Fehler mit dem Namen des Werts.
static func aus_abschnitt(abschnitt: Dictionary, haefen: Array[int]) -> Pruefung:
	var g: GanzzahlErgebnis = Ganzzahl.lesen(abschnitt.get(String(SPIELER_HEIMATHAFEN)))
	if not g.ok:
		var p: Pruefung = Pruefung.new()
		p.fehler.append(SPIELER_HEIMATHAFEN)
		if not abschnitt.has(String(SPIELER_HEIMATHAFEN)):
			p.art = &"feld_fehlt"
		elif g.art == &"bereich":
			p.art = &"bereich"
		else:
			p.art = &"nicht_ganzzahlig"
		return p
	var roh: Variant = abschnitt.get(String(HAUSFARBEN))
	if roh == null:
		var fehlt: Pruefung = Pruefung.new()
		fehlt.fehler.append(HAUSFARBEN)
		fehlt.art = &"feld_fehlt"
		return fehlt
	var schluessel: Array[StringName] = []
	if roh is Array:
		for k: Variant in roh as Array:
			if not (k is String):
				schluessel = []
				break
			schluessel.append(StringName(k as String))
	if not (roh is Array) or schluessel.size() != (roh as Array).size():
		var typ: Pruefung = Pruefung.new()
		typ.fehler.append(HAUSFARBEN)
		typ.art = &"bereich"
		return typ
	return pruefen(g.wert, haefen, schluessel)
