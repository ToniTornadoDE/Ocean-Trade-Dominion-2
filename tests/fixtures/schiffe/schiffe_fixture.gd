## Fixtures für Schiffe und Reisen (Schiffe Story 006, GDD Testvoraussetzungen): Häfen 1 bis 6,
## Kennung 99 unbekannt, Klassen K (Kennung 1) und H (Kennung 2), Distanzen `W1`, Regeldaten `S1`.
## Konstanten und Fabrikfunktionen ohne Dateizugriff und ohne geteilten Zustand: jeder Aufruf baut neu.
class_name SchiffeFixture
extends RefCounted

## Kennung, die in keinem Katalog steht.
const UNBEKANNT: int = 99
## Klasse K (Küstenfrachter) und Klasse H (Hochseefrachter) als Weltdaten-Kennungen.
const KLASSE_K: int = 1
const KLASSE_H: int = 2
## Besitzer 1 ist der Spieler, Besitzer 2 die KI.
const BESITZER_SPIELER: int = 1
const BESITZER_KI: int = 2
## Häfen 1 bis 6.
const HAEFEN: Array[int] = [1, 2, 3, 4, 5, 6]
## Distanzen `W1` in sm als [a, b, sm].
const W1: Array[Array] = [
	[1, 2, 100], [1, 3, 300], [1, 4, 180], [1, 5, 150], [1, 6, 60],
	[2, 3, 200], [2, 4, 120], [2, 5, 100], [2, 6, 60],
	[3, 4, 150], [3, 5, 150], [3, 6, 240],
	[4, 5, 100], [4, 6, 120],
	[5, 6, 120],
]
## Klassenwerte: [Kennung, kapazitaet, geschwindigkeit].
const KLASSEN: Array[Array] = [[1, 120, 1200], [2, 300, 1800]]
## Regeldaten `S1` in der Reihenfolge von [constant SchiffeRegeldaten.NAMEN].
const S1: Array[int] = [500, 1200, 6, 500, 150, 700]


## Abschnitt `welt` mit den Häfen 1 bis 6, den Klassen K und H und den Distanzen `W1` (Zahlen als Text).
static func welt() -> Dictionary:
	var m: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for h: int in HAEFEN:
		haefen.append({"id": str(h), "name_key": "hafen.schiffe_%d" % h, "region_id": "1", "start_kais": "1"})
	m["haefen"] = haefen
	var distanzen: Array = []
	for d: Array in W1:
		distanzen.append({"hafen_a": str(d[0]), "hafen_b": str(d[1]), "distanz": str(d[2])})
	m["distanzen"] = distanzen
	var klassen: Array = []
	for k: Array in KLASSEN:
		klassen.append({"id": str(k[0]), "name_key": "klasse.schiffe_%d" % k[0], "kapazitaet": str(k[1]),
				"geschwindigkeit": str(k[2]), "kaufpreis": WeltMini.GELD_PLATZHALTER,
				"betriebskosten_tag": WeltMini.GELD_PLATZHALTER})
	m["schiffsklassen"] = klassen
	return AbdruckHelfer.mit_abdruck(m)


## Lesesicht auf [method welt].
static func welt_leser() -> WeltLeser:
	return WeltLeser.aus_abschnitt(welt())


## Regeldaten `S1` als geprüftes Objekt.
static func regeldaten() -> SchiffeRegeldaten:
	return SchiffeRegeldaten.pruefen(S1[0], S1[1], S1[2], S1[3], S1[4], S1[5]).regeldaten
