## Fixture-Fabrik der Weltdaten: erzeugt Regeldaten-Kataloge beliebigen Umfangs für die Messung
## des Startbudgets (Weltdaten Story 011, ADR-0004 Abschnitt 8). Jeder Aufruf baut neu, kein geteilter Zustand.
class_name WeltKatalogFabrik
extends RefCounted


## Katalog als Abschnitt `welt` mit gültigem Abdruck: `regionen` Regionen, `haefen` Häfen (reihum
## auf die Regionen verteilt, jede Region bekommt mindestens einen), alle `haefen*(haefen-1)/2`
## Distanzzeilen mit `hafen_a < hafen_b` und `klassen` Schiffsklassen. Alle Zahlen als Text.
## Voraussetzung: `haefen >= regionen >= 1`, `klassen >= 1`.
static func welt(regionen: int, haefen: int, klassen: int) -> Dictionary:
	var m: Dictionary = {"abdruck": "", "regionen": [], "haefen": [], "distanzen": [], "schiffsklassen": []}
	for r: int in range(1, regionen + 1):
		(m["regionen"] as Array).append({"id": str(r), "name_key": "region.fab_%d" % r})
	for h: int in range(1, haefen + 1):
		(m["haefen"] as Array).append({
			"id": str(h), "name_key": "hafen.fab_%d" % h,
			"region_id": str((h - 1) % regionen + 1), "start_kais": str((h - 1) % 4 + 1),
		})
	for a: int in range(1, haefen + 1):
		for b: int in range(a + 1, haefen + 1):
			(m["distanzen"] as Array).append({"hafen_a": str(a), "hafen_b": str(b), "distanz": str(30 + (a * 7 + b * 13) % 900)})
	for k: int in range(1, klassen + 1):
		(m["schiffsklassen"] as Array).append({
			"id": str(k), "name_key": "klasse.fab_%d" % k, "kapazitaet": str(100 * k),
			"geschwindigkeit": str(1000 + 200 * k), "kaufpreis": WeltMini.GELD_PLATZHALTER,
			"betriebskosten_tag": WeltMini.GELD_PLATZHALTER,
		})
	return AbdruckHelfer.mit_abdruck(m)


## JSON-Text von `regeldaten.json` mit dem Katalog aus `welt(...)`.
static func regeldaten_roh(regionen: int, haefen: int, klassen: int) -> String:
	return JSON.stringify({"regeldaten_version": "1", "welt": welt(regionen, haefen, klassen)})
