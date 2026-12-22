## Fixtures `KN_M` und `KN_S1` der Karte (KN Acceptance Criteria „Fixtures“; Stories karte/017, 023).
##
## `KN_M`: Beispielkarte mit 12 Häfen im Referenzraum 390 × 844, Hamburg (192, 102) und Rotterdam (175, 160) wie im GDD;
## die übrigen Lagen sind feste Werte dieser Fixture. `KN_S1`: wie `KN_M` mit 25 Häfen und 12 eigenen Linien
## (Stufe-1-Netzdichte des Spikes `netz-web-spike-2026-11-08`: dieselben Namen und Linien-Muster, aber feste Lagen statt
## Zufall) und 3 Engpässen des Spielers. Keine Zufallswerte (Determinismus-Regel). Spieler 1.
extends RefCounted

const SPIELER: int = 1
const HAMBURG: int = 1
const ROTTERDAM: int = 2

## `KN_M`: 12 Häfen.
const LAGEN_M: Dictionary = {1: Vector2(192, 102), 2: Vector2(175, 160), 3: Vector2(115, 215), 4: Vector2(70, 290),
		5: Vector2(140, 365), 6: Vector2(60, 450), 7: Vector2(130, 530), 8: Vector2(270, 290), 9: Vector2(215, 420),
		10: Vector2(320, 450), 11: Vector2(70, 640), 12: Vector2(250, 760)}
## Weitere 13 Häfen von `KN_S1`.
const LAGEN_S1_DAZU: Dictionary = {13: Vector2(340, 350), 14: Vector2(335, 545), 15: Vector2(275, 610),
		16: Vector2(345, 680), 17: Vector2(210, 640), 18: Vector2(150, 700), 19: Vector2(340, 790), 20: Vector2(55, 780),
		21: Vector2(165, 600), 22: Vector2(205, 515), 23: Vector2(300, 175), 24: Vector2(345, 255), 25: Vector2(50, 120)}
const NAMEN: Dictionary = {1: "Hamburg", 2: "Rotterdam", 3: "Antwerpen", 4: "Le Havre", 5: "Bilbao", 6: "Lissabon",
		7: "Algeciras", 8: "Genua", 9: "Marseille", 10: "Piräus", 11: "Dakar", 12: "Santos", 13: "Istanbul",
		14: "Alexandria", 15: "Port Said", 16: "Dschidda", 17: "Dubai", 18: "Mumbai", 19: "Colombo", 20: "Singapur",
		21: "Hongkong", 22: "Shanghai", 23: "Busan", 24: "Yokohama", 25: "New York"}
## Eigene Linien von `KN_S1`: Kennung → [Hafenfolge, Abfahrten je Tag, Schiffsbedarf].
const LINIEN_S1: Dictionary = {
	101: [[1, 2, 3, 4, 5], 4, 10], 102: [[5, 6, 7, 11], 2, 6], 103: [[2, 8, 10, 13], 3, 8],
	104: [[3, 9, 22, 21, 11], 1, 6], 105: [[1, 23, 24], 2, 4], 106: [[8, 9, 6], 2, 4],
	107: [[10, 14, 15, 16], 3, 8], 108: [[22, 17, 15], 1, 3], 109: [[21, 18, 12], 2, 5],
	110: [[12, 19, 16], 1, 4], 111: [[25, 4, 9, 10], 4, 12], 112: [[18, 20, 11], 1, 3]}
## Eigene Linien von `KN_M`: Hamburg–Rotterdam–Lissabon und Rotterdam–Dakar (beide wenden in Rotterdam bzw. Hamburg).
const LINIEN_M: Dictionary = {101: [[1, 2, 4, 6], 3, 8], 102: [[2, 11], 2, 6]}
## Engpässe des Spielers in `KN_S1`: Rotterdam, Marseille, Port Said.
const ENGPAESSE_S1: Array[int] = [2, 9, 15]


## Lagen von `KN_S1` (25 Häfen).
static func lagen_s1() -> Dictionary:
	var d: Dictionary = LAGEN_M.duplicate()
	d.merge(LAGEN_S1_DAZU)
	return d


## Lesesicht von Liniennetz und Takt mit den eigenen Linien [param linien] (`LINIEN_M` oder `LINIEN_S1`).
static func netz(linien: Dictionary) -> KarteFakes.FakeLinien:
	var n: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	var ks: Array = linien.keys()
	ks.sort()
	for k: int in ks:
		var d: Array = linien[k]
		var folge: Array[int] = []
		folge.assign(d[0])
		n.linie_dazu(k, SPIELER, folge, int(d[1]), int(d[2]))
	return n


## Weltdaten zu [param lagen] mit den Namen der Fixture, ohne Bögen (gerade Linien), Namen seewärts.
static func weltdaten(lagen: Dictionary) -> KarteWeltdaten:
	var haefen: PackedInt64Array = PackedInt64Array()
	var ks: Array = lagen.keys()
	ks.sort()
	for h: int in ks:
		haefen.append(h)
	return KarteWeltdaten.neu(haefen, func(h: int) -> Variant: return lagen.get(h),
			func(_a: int, _b: int) -> Array: return [], func(_h: int) -> StringName: return &"see",
			func(h: int) -> String: return NAMEN.get(h, ""), SPIELER)


## Engpass-Lesesicht mit [constant ENGPAESSE_S1] für den Spieler.
static func engpass() -> KarteFakes.FakeEngpass:
	var e: KarteFakes.FakeEngpass = KarteFakes.FakeEngpass.new()
	e.je_besitzer = {SPIELER: ENGPAESSE_S1.duplicate()}
	return e
