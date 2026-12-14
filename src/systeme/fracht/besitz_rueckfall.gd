## Besitz-Rückfall bei Linienänderung (Fracht Story 016, GDD Regel 7 und 15, TR-fracht-007).
##
## Wartende Ladung eines Besitzers, der von ihrem Hafen keinen Weg zum Ziel mehr hat, wird Welt-Ladung:
## `besitzer` 0, `herkunft` = aktueller Hafen. Menge, Kennung, Hafen und `warten_seit` bleiben. Ladung
## auf Schiffen (`hafen` 0) bleibt unberührt, ebenso Welt-Ladung: ein Weg, der zurückkehrt, macht sie nicht
## wieder eigen. Die Ladungen laufen in Kennungsreihenfolge; kein Zufall, kein Schreiben außer an der Ladung.
class_name BesitzRueckfall
extends RefCounted


## Wendet den Rückfall für [param besitzer] mit seinem aktuellen [param plan] an. Gibt die Zahl der
## Ladungen zurück, die Welt-Ladung wurden.
static func anwenden(zustand: FrachtZustand, besitzer: int, plan: Wegplan) -> int:
	if besitzer == 0:
		return 0
	var anzahl: int = 0
	for l: Ladung in zustand.wartende():
		if l.besitzer != besitzer or l.hafen == l.ziel:
			continue
		if plan.erste_linie(l.hafen, l.ziel) == null:
			l.besitzer = 0
			l.herkunft = l.hafen
			anzahl += 1
	return anzahl
