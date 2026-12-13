## Sättigende Geldrechnung der Wirtschaft (Story 002, TR-wirtschaft-002).
##
## Alle Summen in Konto, Hauptbuch und Summe seit Spielbeginn laufen über diese
## Funktionen. GDScript-Ganzzahlen laufen bei Überlauf stillschweigend um; die
## Prüfung vergleicht deshalb gegen die Grenze, bevor sie addiert. Der Bereich
## ist ±GRENZE (2^63−1); −2^63 gehört nicht dazu. Ein Überlauf liefert die
## nächste Grenze und erhöht die Senke um 1. Als Senke dient der `Fehlerzaehler`
## des Kerns (derselbe Weg wie `Festkomma`); der Test braucht keinen Kern.
class_name GeldRechnung
extends RefCounted

## Größter und (negiert) kleinster gültiger Geldwert, 2^63−1.
const GRENZE: int = Fehlerzaehler.GRENZE


## Addiert a und b. Beide liegen in ±GRENZE. Übersteigt die Summe den Bereich,
## ist das Ergebnis ±GRENZE (Vorzeichen der Summe) und `senke` steigt um 1.
static func geld_addieren(a: int, b: int, senke: Fehlerzaehler) -> int:
	if b > 0 and a > GRENZE - b:
		senke.erhoehen()
		return GRENZE
	if b < 0 and a < -GRENZE - b:
		senke.erhoehen()
		return -GRENZE
	return a + b


## Subtrahiert b von a als Addition des Gegenwerts (−b liegt wieder in ±GRENZE).
static func geld_subtrahieren(a: int, b: int, senke: Fehlerzaehler) -> int:
	return geld_addieren(a, -b, senke)
