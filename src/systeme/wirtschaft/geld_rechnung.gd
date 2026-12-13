## Sättigende Geldrechnung der Wirtschaft (Story 002, TR-wirtschaft-002).
##
## Alle Summen in Konto, Hauptbuch und Summe seit Spielbeginn laufen über diese
## Funktionen. GDScript-Ganzzahlen laufen bei Überlauf stillschweigend um; die
## Prüfung vergleicht deshalb gegen die Grenze, bevor sie addiert. Der Bereich
## ist ±GRENZE (2^63−1); −2^63 gehört nicht dazu. Ein Überlauf liefert die
## nächste Grenze und meldet über den `FehlerPort` des Verlaufs (ADR-0005 §8):
## E steigt um 1, der erste Fehler trägt `ART_SAETTIGUNG` und den Schlüssel 0.
## Der Test braucht keinen Kern, ein `FehlerPort.new()` genügt.
class_name GeldRechnung
extends RefCounted

## Größter und (negiert) kleinster gültiger Geldwert, 2^63−1.
const GRENZE: int = Fehlerzaehler.GRENZE

## Art der Fehlermeldung bei Sättigung einer Geldsumme.
const ART_SAETTIGUNG: StringName = &"geld_saettigung"


## Addiert a und b. Beide liegen in ±GRENZE. Übersteigt die Summe den Bereich,
## ist das Ergebnis ±GRENZE (Vorzeichen der Summe) und `senke` meldet einen Fehler.
static func geld_addieren(a: int, b: int, senke: FehlerPort) -> int:
	if b > 0 and a > GRENZE - b:
		senke.melden(ART_SAETTIGUNG, 0)
		return GRENZE
	if b < 0 and a < -GRENZE - b:
		senke.melden(ART_SAETTIGUNG, 0)
		return -GRENZE
	return a + b


## Subtrahiert b von a als Addition des Gegenwerts (−b liegt wieder in ±GRENZE).
static func geld_subtrahieren(a: int, b: int, senke: FehlerPort) -> int:
	return geld_addieren(a, -b, senke)
