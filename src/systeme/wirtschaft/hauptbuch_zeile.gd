## Eine Zeile des Hauptbuchs (Story 006, GDD Wirtschaft Regel 11).
##
## Bewegungsobjekt mit dem Konto als Stammobjekt. Je Periode und Art gibt es
## höchstens eine Zeile. Der Betrag ist immer positiv, die Art bestimmt die
## Richtung. Die Klasse trägt bewusst keine Markierungsfelder (ADR-0005 §10).
class_name HauptbuchZeile
extends RefCounted

## Die sechs Arten einer Zeile. Die Werte sind die Indizes der Summe seit Beginn.
enum Art { ERLOES, BETRIEB, ZINS, KAUF, KREDIT, TILGUNG }

## Anzahl der Arten.
const ART_ANZAHL: int = 6

## `quelle` des Kontos, dem die Zeile gehört.
var konto_quelle: int = -1
## Besitzer des Kontos.
var besitzer: int = 0
## Nummer der Periode, in der gebucht wurde.
var periodennummer: int = 0
## Art der Zeile, ein Wert aus [enum Art].
var art: int = Art.ERLOES
## Summe der Beträge, immer größer als 0.
var betrag: int = 0
## Abgelieferte TEU, nur bei `erloes`; sonst 0.
var teu: int = 0


## Wahr, wenn `wert` eine der sechs Arten ist.
static func art_gueltig(wert: int) -> bool:
	return wert >= 0 and wert < ART_ANZAHL


## Wahr, wenn die Art die Kasse erhöht (`erloes`, `kredit`); sonst senkt sie sie.
static func erhoeht_kasse(wert: int) -> bool:
	return wert == Art.ERLOES or wert == Art.KREDIT


## Tiefe Kopie der Zeile.
func kopie() -> HauptbuchZeile:
	var z: HauptbuchZeile = HauptbuchZeile.new()
	z.konto_quelle = konto_quelle
	z.besitzer = besitzer
	z.periodennummer = periodennummer
	z.art = art
	z.betrag = betrag
	z.teu = teu
	return z
