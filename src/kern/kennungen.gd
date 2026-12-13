## Reine Regeln für Besitzer, `quelle` und Eingriffs-ID (GDD Regeln 15 und 16, ADR-0005 Abschnitt 6).
##
## Keine Zustände: nur Grenzen und Funktionen. Die Zähler liegen in [Besitz].
##
## Aufbau der `quelle`: `besitzer · 2^23 + laufnummer`, Besitzer 0 bis 255 (0 ist die Welt),
## Laufnummer 0 bis 2^23−1. Bit 22 der Laufnummer trennt zwei Bereiche: Bereich 0 für
## Stammobjekte aus Spielerkommandos, Bereich 1 für KI-Kommandos, Ereignisse und Startzustand.
## Die letzte Laufnummer 2^23−1 jedes Besitzers ab 1 gehört dem Konto; kein Zähler vergibt sie.
class_name Kennungen
extends RefCounted

## Größter Besitzer.
const BESITZER_MAX: int = 255
## Besitzer der geteilten Welt.
const BESITZER_WELT: int = 0
## Anzahl der Laufnummern je Besitzer, 2^23.
const LAUFNUMMERN: int = 8388608
## Größte Laufnummer, 2^23−1.
const LAUFNUMMER_MAX: int = 8388607
## Bit 22 der Laufnummer: erste Laufnummer von Bereich 1.
const BEREICH_BIT: int = 4194304
## Bereich der Stammobjekte aus Spielerkommandos.
const BEREICH_SPIELER: int = 0
## Bereich der Stammobjekte aus KI-Kommandos, Ereignissen und Startzustand.
const BEREICH_ANDERE: int = 1
## Größte `quelle`, 2^31−1.
const QUELLE_MAX: int = 2147483647
## Rückgabe, wenn keine gültige `quelle` entsteht.
const KEINE_QUELLE: int = -1
## Eingriff-ID „kein Eingriff“.
const KEIN_EINGRIFF: int = 0
## Größte Eingriffs-ID, 2^32−1.
const EINGRIFF_MAX: int = 4294967295
## Größter Zähler je Stammobjekt und Art, 2^32−1.
const ZAEHLER_MAX: int = 4294967295


## Wahr, wenn `besitzer` im Bereich 0 bis 255 liegt.
static func besitzer_gueltig(besitzer: int) -> bool:
	return besitzer >= 0 and besitzer <= BESITZER_MAX


## Wahr, wenn `quelle` im Bereich 0 bis 2^31−1 liegt.
static func quelle_gueltig(quelle: int) -> bool:
	return quelle >= 0 and quelle <= QUELLE_MAX


## Bildet `besitzer · 2^23 + laufnummer`. Liegt ein Wert außerhalb seines Bereichs,
## ist das Ergebnis [constant KEINE_QUELLE]. Die reservierte Laufnummer des Kontos
## ist hier erlaubt: sie ist eine gültige `quelle`, nur kein Zähler vergibt sie.
static func quelle_bilden(besitzer: int, laufnummer: int) -> int:
	if not besitzer_gueltig(besitzer) or laufnummer < 0 or laufnummer > LAUFNUMMER_MAX:
		return KEINE_QUELLE
	return besitzer * LAUFNUMMERN + laufnummer


## Besitzer einer gültigen `quelle`; sonst −1.
static func besitzer_von(quelle: int) -> int:
	if not quelle_gueltig(quelle):
		return -1
	return quelle >> 23


## Laufnummer einer gültigen `quelle`; sonst −1.
static func laufnummer_von(quelle: int) -> int:
	if not quelle_gueltig(quelle):
		return -1
	return quelle & LAUFNUMMER_MAX


## Bereich (0 oder 1) einer Laufnummer nach Bit 22; sonst −1.
static func bereich_von(laufnummer: int) -> int:
	if laufnummer < 0 or laufnummer > LAUFNUMMER_MAX:
		return -1
	return 1 if (laufnummer & BEREICH_BIT) != 0 else 0


## `quelle` des Kontos von `besitzer` (ab 1): letzte Laufnummer. Für Besitzer 0 und
## ungültige Besitzer [constant KEINE_QUELLE], die Welt hat kein Konto.
static func konto_quelle(besitzer: int) -> int:
	if besitzer < 1 or besitzer > BESITZER_MAX:
		return KEINE_QUELLE
	return quelle_bilden(besitzer, LAUFNUMMER_MAX)


## Erste vergebbare Laufnummer von `bereich` für `besitzer`. Bei Besitzer 0 ist Bereich 0
## erst ab 1 frei, weil `quelle` 0 der Welt vorbehalten bleibt. Ungültige Eingaben: −1.
static func erste_laufnummer(besitzer: int, bereich: int) -> int:
	if not besitzer_gueltig(besitzer):
		return -1
	if bereich == BEREICH_SPIELER:
		return 1 if besitzer == BESITZER_WELT else 0
	if bereich == BEREICH_ANDERE:
		return BEREICH_BIT
	return -1


## Letzte vergebbare Laufnummer von `bereich` für `besitzer`. Bereich 1 endet ab Besitzer 1
## eine Nummer früher, weil das Konto die letzte Laufnummer trägt. Ungültige Eingaben: −1.
static func letzte_laufnummer(besitzer: int, bereich: int) -> int:
	if not besitzer_gueltig(besitzer):
		return -1
	if bereich == BEREICH_SPIELER:
		return BEREICH_BIT - 1
	if bereich == BEREICH_ANDERE:
		return LAUFNUMMER_MAX if besitzer == BESITZER_WELT else LAUFNUMMER_MAX - 1
	return -1


## Wahr, wenn `eingriff_id` eine vergebene Eingriffs-ID ist (1 bis 2^32−1).
static func eingriff_id_gueltig(eingriff_id: int) -> bool:
	return eingriff_id >= 1 and eingriff_id <= EINGRIFF_MAX
