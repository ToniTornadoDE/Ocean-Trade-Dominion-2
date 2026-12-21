## Fixture `KI-Voll` der KI-Reederei (Story ki/018, GDD AC-45): `KI-Welt` mit 12 Häfen und 12 Linien von Besitzer 2 (die
## Startlinie und 11 weitere, je ein Küstenfrachter), 8 Tage, Messbau an. Liest Dateien über [KiSzenarien]: nur für
## Integrationstests. Die Uhr der Kostensonde ist frei wählbar (echte Wanduhr für den Hinweislauf, eine Skript-Uhr für den
## verdrahteten Durchfall); ein Wert aus der Uhr ist nur ein Hinweis, nie ein Beleg (ADR-0008 §7).
extends RefCounted

const KiWeltKlasse := preload("res://tests/fixtures/ki-reederei/ki_welt.gd")
const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

## Zahl der Linien von Besitzer 2 und Zahl der Schiffsklasse (Küstenfrachter).
const LINIEN: int = 12
const KLASSE_K: int = 1
## 8 Tage in Sekunden und die Zahl der Züge dabei (`ki_takt_s` 3600).
const DAUER_S: int = 8 * 86_400
const ZUEGE_8_TAGE: int = 192


## Echte Wanduhr als Uhr der Sonde; sie dient nur dem Hinweislauf.
class WanduhrScheibe:
	extends ScheibenPort

	func budget_us() -> int:
		return 8667

	func messen_us() -> int:
		return Time.get_ticks_usec()

	func gedrosselt() -> bool:
		return false


## Skript-Uhr: jede Lesung rückt um [member schritt_us] vor; ein `beginnen`/`beenden`-Paar kostet also genau diesen Schritt.
class SchrittScheibe:
	extends ScheibenPort
	var schritt_us: int = 1
	var _jetzt: int = 0

	func _init(schritt: int) -> void:
		schritt_us = schritt

	func budget_us() -> int:
		return 8667

	func messen_us() -> int:
		_jetzt += schritt_us
		return _jetzt

	func gedrosselt() -> bool:
		return false


## Das Szenario `KI-Voll`: wie `KI-Lauf` (8 Tage, Startwerte von Fracht und Nachfrage), im Messbau mit [param scheibe].
static func szenario(scheibe: ScheibenPort) -> Szenarien.Szenario:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.name = &"KI-Voll"
	s.messbau = true
	s.scheibe = scheibe
	return s


## Baut den Kern und legt die Linien 2 bis 12 an (Teilwirkungen der echten Systeme, wie der Wirtschafts-Messtest): Linie i
## verbindet Hafen i mit dem nächsten Hafen, ein Küstenfrachter fährt sie. Gibt den Lauf zurück; die Zahl der Linien prüft
## [method linien_anzahl].
static func aufbauen(s: Szenarien.Szenario) -> Szenarien.Lauf:
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	if not l.a.startfehler.is_empty():
		return l
	var netz: Liniennetz = l.a.system(&"liniennetz") as Liniennetz
	var fracht: Fracht = l.a.system(&"fracht") as Fracht
	var schiffe: SchiffeSystem = l.a.system(&"schiffe") as SchiffeSystem
	for i: int in range(1, LINIEN):
		var quelle: int = Szenarien.LINIE_KI + i
		var von: int = i % KiWeltKlasse.HAEFEN + 1
		var nach: int = (i + 1) % KiWeltKlasse.HAEFEN + 1
		var haefen: Array[int] = [von, nach]
		netz.zustand().setzen(Linie.new(quelle, KiWeltKlasse.KI, haefen, 1))
		fracht.api().linie_angelegt(quelle)
		schiffe.api().schiff_anlegen(Kennungen.quelle_bilden(KiWeltKlasse.KI, i), KiWeltKlasse.KI, von, KLASSE_K)
		schiffe.schiffszahl_teilwirkung(KiWeltKlasse.KI, quelle, 1)
	l.a.abarbeiten()
	return l


## Zahl der Linien von Besitzer 2 im Liniennetz des Laufs.
static func linien_anzahl(l: Szenarien.Lauf) -> int:
	var n: int = 0
	for linie: Linie in (l.a.system(&"liniennetz") as Liniennetz).zustand().linien():
		if linie.besitzer == KiWeltKlasse.KI:
			n += 1
	return n


## Holt [constant DAUER_S] Sekunden nach: Uhr vor, Zeit prüfen, alle Bilder abarbeiten.
static func nachholen(l: Szenarien.Lauf, sekunden: int = DAUER_S) -> void:
	l.a.uhr.vorwaerts(sekunden)
	l.a.kern.zeit_pruefen()
	l.a.abarbeiten()
