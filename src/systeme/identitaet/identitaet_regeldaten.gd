## Regeldaten des Abschnitts `identitaet` und ihre Prüfung (Reederei-Identität Story 001, AC-5; GDD Regel 6;
## ADR-0004 Abschnitt 2 und 5). Der Abschnitt trägt einen Wert: `spieler_heimathafen`, die Kennung des
## Heimathafens von Besitzer 1. Der Wert ist Klasse A und muss eine Hafenkennung der Weltdaten sein.
## Das Objekt ist nach dem Bau unveränderlich; `pruefen` und `aus_abschnitt` sind reine Funktionen.
class_name IdentitaetRegeldaten
extends RefCounted

## Schlüssel des Abschnitts in den Regeldaten.
const ABSCHNITT: StringName = &"identitaet"
## Name des Werts.
const SPIELER_HEIMATHAFEN: StringName = &"spieler_heimathafen"

## Kennung des Heimathafens von Besitzer 1.
var spieler_heimathafen: int:
	get:
		return _spieler_heimathafen

var _spieler_heimathafen: int = 0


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


## Prüft [param hafen] gegen die Hafenkennungen [param haefen] der Weltdaten.
static func pruefen(hafen: int, haefen: Array[int]) -> Pruefung:
	var p: Pruefung = Pruefung.new()
	if not haefen.has(hafen):
		p.fehler.append(SPIELER_HEIMATHAFEN)
		p.art = &"verweis"
		return p
	var r: IdentitaetRegeldaten = IdentitaetRegeldaten.new()
	r._spieler_heimathafen = hafen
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
	return pruefen(g.wert, haefen)
