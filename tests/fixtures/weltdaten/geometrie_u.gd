## Fixture `U` der Weltdaten: Band 170 bis 229 auf Paar 1-2, Umwegsumme 140 (Weltdaten GDD,
## Acceptance Criteria, Fixtures; Story 022). Häfen 1 (100,100), 2 (100,240), 3 (100,170); Bogen
## 1-2 mit Kontrollpunkt (230,170); `distanz` 70 auf den Paaren 1-3 und 2-3 (gerade Bögen).
## Konstante Daten, kein Dateizugriff, jeder Aufruf baut neu. `quelle(d12)` liefert die drei
## Quelldateien des Bauwerkzeugs als Texte.
class_name GeometrieU
extends RefCounted

const HAFEN_1: Vector2i = Vector2i(100, 100)
const HAFEN_2: Vector2i = Vector2i(100, 240)
const HAFEN_3: Vector2i = Vector2i(100, 170)
const KONTROLLPUNKT_12: Vector2i = Vector2i(230, 170)


static func _p(p: Vector2i) -> Dictionary:
	return {"x": str(p.x), "y": str(p.y)}


static func _bogen(a: Vector2i, k: Vector2i, b: Vector2i) -> Dictionary:
	return {"a": _p(a), "k": _p(k), "b": _p(b)}


## Quelldateien (Dateiname -> Text) mit `distanz` = `d12` auf Paar 1-2. Ohne Küsten.
static func quelle(d12: int) -> Dictionary:
	var welt: Dictionary = {
		"regionen": [{"id": "1", "name_key": "region.u"}],
		"haefen": [
			{"id": "1", "name_key": "hafen.u_1", "region_id": "1", "start_kais": "1"},
			{"id": "2", "name_key": "hafen.u_2", "region_id": "1", "start_kais": "1"},
			{"id": "3", "name_key": "hafen.u_3", "region_id": "1", "start_kais": "1"},
		],
		"distanzen": [
			{"hafen_a": "1", "hafen_b": "2", "distanz": str(d12)},
			{"hafen_a": "1", "hafen_b": "3", "distanz": "70"},
			{"hafen_a": "2", "hafen_b": "3", "distanz": "70"},
		],
		"schiffsklassen": [{
			"id": "1", "name_key": "klasse.u", "kapazitaet": "100", "geschwindigkeit": "1200",
			"kaufpreis": "1", "betriebskosten_tag": "1",
		}],
	}
	var karte: Dictionary = {
		"haefen": [
			{"id": "1", "karte_x": "100", "karte_y": "100", "namen_seite": "see"},
			{"id": "2", "karte_x": "100", "karte_y": "240", "namen_seite": "see"},
			{"id": "3", "karte_x": "100", "karte_y": "170", "namen_seite": "see"},
		],
		"distanzen": [
			{"hafen_a": "1", "hafen_b": "2", "boegen": [_bogen(HAFEN_1, KONTROLLPUNKT_12, HAFEN_2)]},
			{"hafen_a": "1", "hafen_b": "3", "boegen": [_bogen(HAFEN_1, HAFEN_1, HAFEN_3)]},
			{"hafen_a": "2", "hafen_b": "3", "boegen": [_bogen(HAFEN_2, HAFEN_2, HAFEN_3)]},
		],
	}
	return {
		"regeldaten_quelle.json": JSON.stringify({"regeldaten_version": "1", "welt": welt}),
		"weltkarte.json": JSON.stringify(karte),
		"kuesten.json": JSON.stringify({"umrisse": []}),
	}
