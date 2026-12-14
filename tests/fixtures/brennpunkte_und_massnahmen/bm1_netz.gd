## Netz BM-1 für Brennpunkte und Maßnahmen (Brennpunkte Story 002, GDD Testvoraussetzungen):
## Häfen 1 bis 6 mit den Distanzen `W1` (aus [SchiffeFixture]), Kennung 99 unbekannt, Klassen K (120)
## und H (300). Besitzer 1 (Spieler) hat die Linien A bis D, Besitzer 2 (KI) die Linie N. Fabrikfunktionen
## ohne Dateizugriff und ohne geteilten Zustand: jeder Aufruf baut neu.
class_name BmNetz
extends RefCounted

const UNBEKANNT: int = SchiffeFixture.UNBEKANNT
const KLASSE_K: int = SchiffeFixture.KLASSE_K
const KLASSE_H: int = SchiffeFixture.KLASSE_H
const KAPAZITAET_K: int = 120
const KAPAZITAET_H: int = 300
const BESITZER_SPIELER: int = 1
const BESITZER_KI: int = 2
const HAEFEN: Array[int] = [1, 2, 3, 4, 5, 6]
## Quellen der Linien A, B, C, D (Besitzer 1) und N (Besitzer 2).
const LINIE_A: int = 11
const LINIE_B: int = 12
const LINIE_C: int = 13
const LINIE_D: int = 14
const LINIE_N: int = 21
## Je Linie: [quelle, besitzer, hafen_a, hafen_b].
const LINIEN: Array[Array] = [
	[11, 1, 1, 2], [12, 1, 2, 3], [13, 1, 3, 4], [14, 1, 2, 5], [21, 2, 5, 6],
]
## Standard je Linie, soweit der Test nichts anderes sagt.
const TAKT_STUFE: int = 3
const TAKT_S: int = 21600
const ZUGETEILT: int = 2
const BEDARF: int = 3
const FREI_JE_LINIE: int = 1
const LAGE: StringName = &"im_takt"
const GRUNDSATZ_STANDARD: StringName = &"standard"


## Lesesicht auf die Welt von BM-1 (Häfen 1 bis 6, `W1`, Klassen K und H).
static func welt_leser() -> WeltLeser:
	return SchiffeFixture.welt_leser()


## `LT-Double` mit den fünf Linien und den Standardwerten.
static func lt_double() -> BmLtDouble:
	var lt: BmLtDouble = BmLtDouble.new()
	for l: Array in LINIEN:
		var haefen: Array[int] = [l[2], l[3]]
		lt.linie_anlegen(l[0], l[1], haefen, TAKT_STUFE, TAKT_S, BEDARF, LAGE, KLASSE_K)
	return lt


## `SR-Double`: je Linie 2 zugeteilte K; je Besitzer so viele freie K, wie er Linien hat (1 je Linie).
static func sr_double() -> BmSrDouble:
	var sr: BmSrDouble = BmSrDouble.new()
	for l: Array in LINIEN:
		sr.zugeteilt_setzen(l[0], ZUGETEILT)
		sr.frei_setzen(l[1], KLASSE_K, sr.frei(l[1], KLASSE_K) + FREI_JE_LINIE)
	return sr


## `EG-Double` ohne Engpässe, Standard-Grundsätze an jeder Linie.
static func eg_double() -> BmEgDouble:
	var eg: BmEgDouble = BmEgDouble.new()
	for l: Array in LINIEN:
		eg.grundsatz_setzen(l[0], GRUNDSATZ_STANDARD)
	return eg
