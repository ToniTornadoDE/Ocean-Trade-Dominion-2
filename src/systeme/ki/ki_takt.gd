## Zeitpunkt des Zugs der KI-Reederei (Story 004, GDD Formel „Zeitpunkt des Zugs“, Regel 3). Reine Ganzzahlformeln
## ohne Zustand.
class_name KiTakt
extends RefCounted

## Rasterweite des ersten Zugs: die volle Stunde Weltzeit.
const STUNDE_S: int = 3600


## Erster Zug: die erste volle Stunde echt nach dem Ende des Vorlaufs: `(ab_div(t_anlage + vorlauf_s, 3600) + 1) * 3600`
## (Story 019); ohne [param vorlauf_s] zählt die Anlage [param t_anlage]. Fällt dieser Zeitpunkt auf eine volle Stunde,
## liegt der Zug eine Stunde später, nie in derselben Sekunde. Negative Werte zählen als 0.
static func erster_zug(t_anlage: int, vorlauf_s: int = 0) -> int:
	var t: int = maxi(t_anlage, 0) + maxi(vorlauf_s, 0)
	return (Festkomma.ab_div(t, STUNDE_S, Fehlerzaehler.new()) + 1) * STUNDE_S


## Nächster Zug: `t_zug + takt_s`, mit dem beim Zug gültigen [param takt_s].
static func naechster_zug(t_zug: int, takt_s: int) -> int:
	return t_zug + takt_s
