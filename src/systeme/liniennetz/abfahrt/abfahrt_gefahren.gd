## Wirkung von `abfahrt_erfolgt` auf eine Richtung (Liniennetz Story 013, GDD Core Rule 8).
##
## Trägt den Abstand zur vorigen gefahrenen Abfahrt in `abstaende` ein, sofern es eine gibt und sie
## nicht vor `takt_seit` liegt, und setzt `letzte_gefahren` auf die Spielzeit. `letzte_abfahrt`
## und die andere Richtung bleiben unberührt. Die Sonderfälle um die Kommandosekunde prüft
## Story 014.
class_name AbfahrtGefahren
extends RefCounted


## Wendet die gefahrene Abfahrt zur Spielzeit [param t_jetzt] auf [param richtung] an.
## [param takt_seit] ist `takt_seit` der Linie, [param laenge] die Fensterlänge N.
static func anwenden(richtung: RichtungZustand, takt_seit: int, t_jetzt: int, laenge: int) -> void:
	var vorher: int = richtung.letzte_gefahren
	if vorher != RichtungZustand.KEINE and vorher >= takt_seit:
		AbstandsFenster.eintragen(richtung.abstaende, t_jetzt - vorher, laenge)
	richtung.letzte_gefahren = t_jetzt
