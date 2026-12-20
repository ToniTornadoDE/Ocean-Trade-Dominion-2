## Fixture `KI-Welt` der KI-Reederei (Story ki/002, GDD Acceptance Criteria "Testvoraussetzungen"): 6 Regionen, Häfen 1 bis
## 12 (Region r hat 2r - 1 und 2r), Distanzen als Fixture nach GDD, Regeldaten `KI0`. Nur Konstanten und reine Funktionen:
## keine Datei wird beim Laden gelesen, damit Unit-Tests dieses Skript ohne Dateizugriff einbinden. Das Regeldaten-Bündel
## liegt als Datei `regeldaten_ki0.json` (Basis `IN0` mit `rahmen_pm` 500 und den Weltdaten des GDD, dazu der Abschnitt `ki`).
## Abweichung zu ADR-0005 §14 (Fixture unter `tests/fixtures/ki/`): die Story verlangt `tests/fixtures/ki-reederei/`.
extends RefCounted

## Pfad des Regeldaten-Bündels (Lader-gültig; der Abschnitt `ki` wird vom Lader noch nicht gelesen).
const PFAD_KI0: String = "res://tests/fixtures/ki-reederei/regeldaten_ki0.json"
## Weltsekunde "+0" (00:00 Weltzeit).
const T_W: int = 1_794_096_000
## Besitzer 1 (Spieler, Heimathafen 1) und 2 (KI, Heimathafen 5).
const SPIELER: int = 1
const KI: int = 2
const HEIMATHAFEN_SPIELER: int = 1
const HEIMATHAFEN_KI: int = 5
const REGIONEN: int = 6
const HAEFEN: int = 12
## Distanz aller Paare, die nicht in [constant SONDER] stehen.
const STANDARD_DISTANZ: int = 300
## Sonderdistanzen als "a-b" (a < b) auf Seemeilen (GDD Z.441).
const SONDER: Dictionary = {"5-6": 100, "1-2": 65, "1-5": 150, "2-5": 160, "3-5": 300, "4-5": 320, "5-7": 220,
		"5-8": 399, "5-9": 220, "5-10": 400, "5-11": 600, "5-12": 1000}
## `KI0` (GDD Z.442), Zahlen als Ganzzahlen.
const KI0: Dictionary = {"ki_takt_s": 3600, "ki_reserve_tage": 2, "ki_hochsee_sm": 400, "ki_schwelle_teu": 120,
		"ki_last_pm": 1500, "ki_ruhe_s": 86_400, "ki_heimathafen_ersatz": 1, "ki_name": "Südkreuz"}
## `ki_heimathaefen`: Besitzer 2 auf Hafen 5.
const KI0_HEIMATHAEFEN: Dictionary = {2: 5}
## Zusätzliche Werte aus `IN0`/Weltdaten (GDD Z.443).
const RAHMEN_PM: int = 500
const BETRIEBSKOSTEN_K: int = 800_000
const BETRIEBSKOSTEN_H: int = 2_600_000
const KAUFPREIS_K: int = 7_200_000
const KAUFPREIS_H: int = 24_000_000
const KAPAZITAET_K: int = 120
const KAPAZITAET_H: int = 300
const DECKEL_TEU: int = 600
const STAU_DAUER_S: int = 21_600


## Region des Hafens (1..12); 0 für einen unbekannten Hafen.
static func region_von(hafen: int) -> int:
	if hafen < 1 or hafen > HAEFEN:
		return 0
	return (hafen + 1) / 2


## Die Häfen der Region, aufsteigend; leer für eine unbekannte Region.
static func haefen_in(region: int) -> Array[int]:
	var liste: Array[int] = []
	if region >= 1 and region <= REGIONEN:
		liste.append(2 * region - 1)
		liste.append(2 * region)
	return liste


## Distanz der Häfen [param a] und [param b] in Seemeilen (symmetrisch); 0 für a == b oder einen unbekannten Hafen.
static func distanz(a: int, b: int) -> int:
	if a == b or region_von(a) == 0 or region_von(b) == 0:
		return 0
	var schluessel: String = "%d-%d" % [mini(a, b), maxi(a, b)]
	return SONDER.get(schluessel, STANDARD_DISTANZ) as int
