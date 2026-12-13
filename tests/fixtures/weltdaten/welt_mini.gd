## Fixture `M` der Weltdaten: kleiner Katalog als konstante Daten (Weltdaten GDD, Acceptance
## Criteria, Fixtures; ADR-0004 Abschnitt 1). Liefert den Abschnitt `welt` der Regeldaten als
## JSON-Text im Aufbau von `regeldaten.json`, alle Zahlen als Strings (ADR-0004 Abschnitt 2).
## Kein Dateizugriff. Jeder Aufruf baut den Inhalt neu, es gibt keinen geteilten Zustand.
## Der Abdruck ist leer: den Helfer `mit_abdruck(roh)` liefert Story 003.
class_name WeltMini
extends RefCounted

## Platzhalter für Geldwerte; Wirtschaft und Abrechnung legen die echten Zahlen fest.
const GELD_PLATZHALTER: String = "1"

## Inhalt von `M` in der Reihenfolge der Kennungen. Nie direkt herausgeben: `daten()` kopiert tief.
const _M: Dictionary = {
	"regeldaten_version": "1",
	"abdruck": "",
	"regionen": [
		{"id": "1", "name_key": "region.mini_a"},
		{"id": "2", "name_key": "region.mini_b"},
	],
	"haefen": [
		{"id": "1", "name_key": "hafen.mini_1", "region_id": "1", "start_kais": "1"},
		{"id": "2", "name_key": "hafen.mini_2", "region_id": "1", "start_kais": "1"},
		{"id": "3", "name_key": "hafen.mini_3", "region_id": "2", "start_kais": "1"},
		{"id": "4", "name_key": "hafen.mini_4", "region_id": "2", "start_kais": "1"},
	],
	"distanzen": [
		{"hafen_a": "1", "hafen_b": "2", "distanz": "60"},
		{"hafen_a": "1", "hafen_b": "3", "distanz": "80"},
		{"hafen_a": "1", "hafen_b": "4", "distanz": "100"},
		{"hafen_a": "2", "hafen_b": "3", "distanz": "100"},
		{"hafen_a": "2", "hafen_b": "4", "distanz": "80"},
		{"hafen_a": "3", "hafen_b": "4", "distanz": "60"},
	],
	"schiffsklassen": [
		{
			"id": "1", "name_key": "klasse.mini_klein", "kapazitaet": "100", "geschwindigkeit": "1200",
			"kaufpreis": GELD_PLATZHALTER, "betriebskosten_tag": GELD_PLATZHALTER,
		},
		{
			"id": "2", "name_key": "klasse.mini_gross", "kapazitaet": "400", "geschwindigkeit": "1800",
			"kaufpreis": GELD_PLATZHALTER, "betriebskosten_tag": GELD_PLATZHALTER,
		},
	],
}

## Reihenfolge der Listen in der verwürfelten Variante: Indizes je Liste (Region, Hafen,
## Distanz, Klasse). Fest, damit der Test deterministisch bleibt; jede Liste weicht von der
## aufsteigenden Reihenfolge ab.
const _VERWUERFELT: Dictionary = {
	"regionen": [1, 0],
	"haefen": [2, 0, 3, 1],
	"distanzen": [4, 1, 5, 0, 3, 2],
	"schiffsklassen": [1, 0],
}


## Abschnitt `welt` von `M` als frische, tiefe Kopie (Einträge aufsteigend nach Kennung).
static func daten() -> Dictionary:
	return _M.duplicate(true)


## Abschnitt `welt` von `M` mit denselben Einträgen in verwürfelter Reihenfolge, als frische Kopie.
static func daten_verwuerfelt() -> Dictionary:
	var ergebnis: Dictionary = daten()
	for liste: String in _VERWUERFELT.keys():
		var quelle: Array = _M[liste]
		var order: Array = _VERWUERFELT[liste]
		var neu: Array = []
		for i: int in order:
			neu.append((quelle[i] as Dictionary).duplicate(true))
		ergebnis[liste] = neu
	return ergebnis


## `M` als JSON-Text (Abschnitt `welt`, Einträge aufsteigend), frisch gebaut.
static func roh() -> String:
	return JSON.stringify(daten())


## `M` als JSON-Text mit denselben Einträgen in verwürfelter Reihenfolge, frisch gebaut.
static func roh_verwuerfelt() -> String:
	return JSON.stringify(daten_verwuerfelt())
