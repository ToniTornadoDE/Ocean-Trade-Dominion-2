## Kennung eines Bewegungsobjekts Abfahrt (Liniennetz Story 012, GDD Core Rule 9, ADR-0001
## Entscheidung 1, TR-liniennetz-003 und 007).
##
## Wertobjekt aus der `quelle` der Linie und dem Zähler `abfahrt`. Der Zähler läuft je Linie von 0
## bis [constant LETZTER_ZAEHLER] (2^32−1) und fällt nie; eine vergebene Kennung wird nie
## wiederverwendet, auch nicht nach einer Stornierung. [member Linie.zaehler_abfahrt] hält den
## nächsten Wert, der vergeben wird; er ist nach der letzten Vergabe [constant ZAEHLER_ERSCHOEPFT].
class_name AbfahrtKennung
extends RefCounted

## Letzter vergebbarer Zähler, 2^32−1.
const LETZTER_ZAEHLER: int = Kennungen.ZAEHLER_MAX
## Wert von `zaehler_abfahrt`, wenn alle Zähler vergeben sind, 2^32.
const ZAEHLER_ERSCHOEPFT: int = Kennungen.ZAEHLER_MAX + 1

## `quelle` der Linie.
var quelle: int = 0
## Zähler `abfahrt` der Linie.
var zaehler: int = 0


## Baut eine Kennung.
static func neu(p_quelle: int, p_zaehler: int) -> AbfahrtKennung:
	var k: AbfahrtKennung = AbfahrtKennung.new()
	k.quelle = p_quelle
	k.zaehler = p_zaehler
	return k


## Wahr, wenn [param linie] keine Kennung mehr vergeben kann.
static func erschoepft(linie: Linie) -> bool:
	return linie.zaehler_abfahrt > LETZTER_ZAEHLER


## Vergibt die nächste Kennung der Linie und erhöht ihren Zähler um 1. Ist der Zähler erschöpft,
## ist das Ergebnis null und die Linie bleibt unverändert.
static func vergeben(linie: Linie) -> AbfahrtKennung:
	if erschoepft(linie):
		return null
	var kennung: AbfahrtKennung = neu(linie.quelle, linie.zaehler_abfahrt)
	linie.zaehler_abfahrt += 1
	return kennung


## Wahr, wenn beide Kennungen dieselbe Abfahrt nennen.
func gleich(andere: AbfahrtKennung) -> bool:
	return quelle == andere.quelle and zaehler == andere.zaehler
