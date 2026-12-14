## Zeitrechnung von `abfahrt_reservieren` (Liniennetz Story 011, GDD Core Rules 7 bis 9, Formel
## `t_abfahrt`, TR-liniennetz-003 und 009).
##
## `t_abfahrt = t_bereit`, solange `letzte_abfahrt` [constant RichtungZustand.KEINE] ist, sonst
## `max(t_bereit, letzte_abfahrt + takt_s)`. Reine Ganzzahlrechnung, ohne Uhr, Zufall und
## Division. Es gibt keinen Deckel für die Wartezeit; `letzte_abfahrt` darf in der Zukunft liegen.
## Kennung und Fehlaufrufe folgen in Story 012, `letzte_gefahren` und `abstaende` in Story 013.
class_name AbfahrtReservierung
extends RefCounted


## Abfahrtszeit nach der Formel, ohne Zustandsänderung.
## [param letzte_abfahrt] ist die letzte Reservierung der Richtung oder
## [constant RichtungZustand.KEINE]; [param takt_s] der Takt in Sekunden; [param t_bereit] die
## Spielzeit beim Aufruf.
static func abfahrtszeit(letzte_abfahrt: int, takt_s: int, t_bereit: int) -> int:
	if letzte_abfahrt == RichtungZustand.KEINE:
		return t_bereit
	return maxi(t_bereit, letzte_abfahrt + takt_s)


## Rechnet die Abfahrtszeit und schreibt sie als `letzte_abfahrt` in [param richtung]; ändert
## sonst nichts ([param richtung] ist genau eine der beiden Richtungen einer Linie). Gibt die
## Abfahrtszeit zurück.
static func reservieren(richtung: RichtungZustand, takt_s: int, t_bereit: int) -> int:
	var t_abfahrt: int = abfahrtszeit(richtung.letzte_abfahrt, takt_s, t_bereit)
	richtung.letzte_abfahrt = t_abfahrt
	return t_abfahrt
