## Zeitfolge von `abfahrt_storniert` (Liniennetz Story 017, GDD Core Rule 14, AC-79, AC-80,
## TR-liniennetz-003).
##
## Die Zeiten rechnet [method AbfahrtenNeu.zeiten]; Bezugssekunde ist die des Aufrufs. Unterschied
## zu [AbfahrtenNeu]: Bei `n = 0` wird `letzte_abfahrt` zu `letzte_gefahren` (bei
## [constant RichtungZustand.KEINE] bleibt es KEINE). Der Zähler `abfahrt` und `abstaende` bleiben
## unberührt; die Kennung einer stornierten Abfahrt wird nie wieder vergeben. Reine
## Ganzzahlrechnung ohne Uhr und Zufall.
class_name AbfahrtStorniert
extends RefCounted


## Rechnet [param n] Zeiten für [param richtung] und schreibt `letzte_abfahrt`: die letzte neue
## Zeit, bei `n = 0` `letzte_gefahren`. Gibt die Zeiten in Reservierungsreihenfolge zurück, nur
## Zeiten, nie Tags. [param t_jetzt] ist die Sekunde des Aufrufs. [param n] muss nicht negativ sein;
## das prüft der Aufrufer.
static func anwenden(richtung: RichtungZustand, takt_s: int, t_jetzt: int, n: int) -> Array[int]:
	var ergebnis: Array[int] = AbfahrtenNeu.zeiten(richtung.letzte_gefahren, takt_s, t_jetzt, n)
	if ergebnis.is_empty():
		richtung.letzte_abfahrt = richtung.letzte_gefahren
	else:
		richtung.letzte_abfahrt = ergebnis[ergebnis.size() - 1]
	return ergebnis
