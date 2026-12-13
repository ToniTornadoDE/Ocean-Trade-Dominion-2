## Referenzwert für den Abdruck einer festen Eingabe (Weltdaten Story 004).
## Der Wert wurde headless mit Godot 4.7.2 gerechnet; Story 005 vergleicht ihn im Browser.
class_name AbdruckReferenz
extends RefCounted

## Erwarteter Abdruck von `eingabe()`, 64 Hex-Zeichen klein.
const ABDRUCK: String = "add818d2dc6ebd1c2748ab388277481550604b01ba360fbbebb597f8deafeb1b"


## Feste Eingabe: Zahlen als Strings, eine Liste aus Tabellen, eine Liste mit Reihenfolge.
static func eingabe() -> Dictionary:
	return {
		"regeldaten_version": "1",
		"distanzen": [
			{"von": "a", "nach": "b", "distanz": "65"},
			{"von": "b", "nach": "c", "distanz": "120"},
		],
		"takt_stufen_s": ["1", "2", "5"],
		"name": "Küste",
	}
