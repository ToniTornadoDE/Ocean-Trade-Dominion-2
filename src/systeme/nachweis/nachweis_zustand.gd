## Zustandsreihe eines Nachweis-Eintrags (Nachweis Story 018, GDD nachweis.md „States and Transitions“): Offen, Wartet,
## Wird gerechnet, Bereit, Gesehen, Im Logbuch, Verworfen. Die Reihe läuft nur vorwärts und lässt keinen Zustand aus.
## „Nicht ermittelt“ ist ein Ergebnis und durchläuft dieselben Zustände. Reine Zahlenfunktionen, kein Zustand.
class_name NachweisZustand
extends RefCounted

## Der Zustand eines Eintrags; die Zahlenwerte stehen in Reihenfolge der Übergänge.
enum Wert { OFFEN, WARTET, WIRD_GERECHNET, BEREIT, GESEHEN, IM_LOGBUCH, VERWORFEN }

## Der letzte Zustand der Reihe.
const LETZTER: int = Wert.VERWORFEN


## Der Zustand nach [param zustand]; der letzte bleibt der letzte.
static func naechster(zustand: int) -> int:
	return mini(zustand + 1, LETZTER)


## Der Zustand, der entsteht, wenn [param aktuell] zu [param ziel] vorrückt: nie zurück, nie über den letzten hinaus. Liegt
## [param ziel] nicht hinter [param aktuell], bleibt [param aktuell]. Das Durchlaufen jedes Zwischenzustands übernimmt
## [method NachweisFenster.zustand_anheben].
static func vorruecken_bis(aktuell: int, ziel: int) -> int:
	return maxi(aktuell, mini(ziel, LETZTER))
