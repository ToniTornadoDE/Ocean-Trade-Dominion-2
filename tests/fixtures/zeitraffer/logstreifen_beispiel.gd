## Beispieldaten des Logstreifens nach ZR AC-16 (Zeitraffer-Story 011): 14 h, 8 Ankünfte, ein Ereignis, ein Stichtag.
## Weltzeit zählt ab der UTC-Epoche, einem Donnerstag; Tag 4 ist Montag, der 5. Januar 1970. Abfahrt Mo 23:40, damit 50 % des Laufs auf „Di 06:40“ (Mockup 1) fallen.
extends RefCounted

## Montag 00:00 in s Weltzeit.
const MONTAG_S: int = 4 * 86400
## Abfahrt Mo 23:40 in s Weltzeit.
const T0: int = MONTAG_S + 85200
## Abwesenheit 14 h in s.
const ABW_S: int = 50400
## Läufer bei 50 % des Laufs (Di 06:40).
const T_HALB: int = T0 + ABW_S / 2
## Läufer im Zustand Warten (Di 05:40).
const T_WARTEN: int = T0 + 21600
## Gerechnete Zeit der Aufholen-Pille (Di 03:00).
const GERECHNET_S: int = MONTAG_S + 97200
## Zielzeit (Di 13:40).
const ZIEL_S: int = T0 + ABW_S
## Bildhöhe der Referenz.
const HOEHE: int = 844
## Bildbreite der Referenz.
const BREITE: int = 390
## Ankünfte bei 6 h 0 min Abstand nach Abfahrt in s; 6 vor, 2 nach `T_HALB`.
const ANKUNFT_NACH_S: Array[int] = [3240, 5760, 9000, 12240, 16200, 20160, 28800, 39600]
## Ereignis von 2 h bis 6 h 30 nach Abfahrt.
const EREIGNIS_VON_S: int = 7200
const EREIGNIS_BIS_S: int = 23400
## Stichtag Di 06:00.
const STICHTAG: int = MONTAG_S + 108000


## Ankunftszeiten in s Weltzeit.
static func ankuenfte() -> PackedInt64Array:
	var a: PackedInt64Array = PackedInt64Array()
	for d: int in ANKUNFT_NACH_S:
		a.append(T0 + d)
	return a


## Beginne der Ereignisse.
static func beginne() -> PackedInt64Array:
	return PackedInt64Array([T0 + EREIGNIS_VON_S])


## Enden der Ereignisse.
static func enden() -> PackedInt64Array:
	return PackedInt64Array([T0 + EREIGNIS_BIS_S])


## Stichtage.
static func stichtage() -> PackedInt64Array:
	return PackedInt64Array([STICHTAG])


## Echte Regeldatei für `punkt_abstand_dp` (`besuch_pause_s` 300 aus dem Kern, Klasse B).
static func punkt_abstand_dp() -> int:
	var r: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(
			FileAccess.get_file_as_string("res://assets/data/darstellung/zeitraffer_regeln.json"), 300)
	return r.punkt_abstand_dp
