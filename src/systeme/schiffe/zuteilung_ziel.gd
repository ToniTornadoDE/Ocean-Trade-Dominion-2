## Ziel und Reisezeit einer Überführung zum Wendehafen (Schiffe und Reisen Story 015, GDD Regeln 4 und 5).
##
## Die eine Regel für [SchiffeZuteilung] (Wirkung) und [ZuteilungVorschau] (Vorschau), damit beide dasselbe
## Schiff zum selben Hafen und mit derselben Reisezeit schicken. Reine Funktionen: sie schreiben nichts.
class_name ZuteilungZiel
extends RefCounted

## Marke: kein Ziel, weil die Distanz zu einem Wendehafen fehlt.
const KEIN_ZIEL: int = 0
## Marke: keine Reisezeit, weil Distanz oder Geschwindigkeit fehlen.
const FEHLER: int = -1


## Der Wendehafen aus [param haefen] (nicht leer), den ein Schiff in [param von] ansteuert: der eigene, wenn es
## schon an einem liegt, sonst der nähere (bei Gleichstand der erste). [constant KEIN_ZIEL], wenn die Distanz zu
## einem der beiden fehlt.
static func ziel(welt: WeltLeser, von: int, haefen: Array[int]) -> int:
	var erster: int = haefen[0]
	var letzter: int = haefen[haefen.size() - 1]
	if von == erster or von == letzter:
		return von
	if not welt.hat_distanz(von, erster) or not welt.hat_distanz(von, letzter):
		return KEIN_ZIEL
	if welt.distanz(von, letzter) < welt.distanz(von, erster):
		return letzter
	return erster


## Reisezeit in Sekunden von [param s] zum [param ziel_hafen]: 0, wenn es schon dort liegt, sonst
## [method SchiffeFormeln.reise_s]; [constant FEHLER] ohne Geschwindigkeit der Klasse.
static func reise_s(welt: WeltLeser, regeldaten: SchiffeRegeldaten, s: Schiff, ziel_hafen: int,
		zaehler: Fehlerzaehler) -> int:
	if s.hafen == ziel_hafen:
		return 0
	var geschw: int = welt.feld(WeltLeser.ART_KLASSE, int(String(s.klasse)), &"geschwindigkeit")
	if geschw <= 0:
		return FEHLER
	return SchiffeFormeln.reise_s(welt.distanz(s.hafen, ziel_hafen), geschw, regeldaten.zeit_faktor_pm, zaehler)
