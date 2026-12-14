## Gleitfenster `abstaende` und Anzeigewert `ist_abstand_s` (Liniennetz Story 013, GDD Formel
## `ist_abstand`, Core Rule 8, TR-liniennetz-003).
##
## Zustandslose Hilfsfunktionen auf dem Fenster einer Richtung. Der Wert dient nur der Anzeige und
## nie als Eingabe der Zeitrechnung. Die Rundung läuft über [method Festkomma.rund_div].
class_name AbstandsFenster
extends RefCounted

## Ergebnis von [method ist_abstand_s] bei leerem Fenster.
const KEINE: int = RichtungZustand.KEINE


## Trägt [param abstand] hinten ein; über [param laenge] hinaus fallen die ältesten Werte heraus.
## Berührt höchstens [param laenge] plus einen Eintrag.
static func eintragen(fenster: Array[int], abstand: int, laenge: int) -> void:
	fenster.push_back(abstand)
	while fenster.size() > laenge:
		fenster.pop_front()


## Mittlerer Abstand in Sekunden: `rund_div(summe, anzahl)`, bei leerem Fenster [constant KEINE].
## [param fehler] bleibt unberührt, weil die Anzahl hier mindestens 1 ist.
static func ist_abstand_s(fenster: Array[int], fehler: Fehlerzaehler) -> int:
	if fenster.is_empty():
		return KEINE
	var summe: int = 0
	for wert: int in fenster:
		summe += wert
	return Festkomma.rund_div(summe, fenster.size(), fehler)
