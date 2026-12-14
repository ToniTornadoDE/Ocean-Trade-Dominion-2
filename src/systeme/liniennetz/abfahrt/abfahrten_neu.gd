## Zeitfolge von `abfahrten_neu` nach einem Taktwechsel (Liniennetz Story 015, GDD Edge Case
## "Takt ändern", AC-41 bis AC-44, TR-liniennetz-003).
##
## Die erste Zeit ist `max(t_jetzt + 1, letzte_gefahren + takt_s)`, bei `letzte_gefahren`
## [constant RichtungZustand.KEINE] `t_jetzt + 1`; jede weitere liegt `takt_s` dahinter. Reine
## Ganzzahlrechnung ohne Uhr und Zufall; Kosten O(n). Die Rückgabe enthält nur Zeiten, nie Tags.
## [method zeiten] ist ohne Zustand, damit Story 025 und AC-48 sie wiederverwenden.
class_name AbfahrtenNeu
extends RefCounted


## Liefert [param n] Zeiten in Reservierungsreihenfolge, ohne Zustandsänderung. Bei [param n]
## kleiner oder gleich 0 ist die Liste leer. [param t_jetzt] ist die Kommandosekunde.
static func zeiten(letzte_gefahren: int, takt_s: int, t_jetzt: int, n: int) -> Array[int]:
	var ergebnis: Array[int] = []
	if n <= 0:
		return ergebnis
	var t: int = t_jetzt + 1
	if letzte_gefahren != RichtungZustand.KEINE:
		t = maxi(t, letzte_gefahren + takt_s)
	for i: int in n:
		ergebnis.append(t)
		t += takt_s
	return ergebnis


## Rechnet die Zeiten für [param richtung] und schreibt die letzte davon als `letzte_abfahrt`.
## Bei [param n] gleich 0 bleibt `letzte_abfahrt`. `letzte_gefahren` und `abstaende` bleiben
## unberührt. Gibt eine eigene Kopie zurück.
static func anwenden(richtung: RichtungZustand, takt_s: int, t_jetzt: int, n: int) -> Array[int]:
	var ergebnis: Array[int] = zeiten(richtung.letzte_gefahren, takt_s, t_jetzt, n)
	if not ergebnis.is_empty():
		richtung.letzte_abfahrt = ergebnis[ergebnis.size() - 1]
	return ergebnis
