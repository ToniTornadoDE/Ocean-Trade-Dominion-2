## Zeitpunkt des Zugs der KI-Reederei (Story 004, GDD Formel „Zeitpunkt des Zugs“, Regel 3). Reine Ganzzahlformeln
## ohne Zustand.
class_name KiTakt
extends RefCounted

## Rasterweite des ersten Zugs: die volle Stunde Weltzeit.
const STUNDE_S: int = 3600


## Erster Zug: die erste volle Stunde echt nach [param t_anlage]: `(ab_div(t_anlage, 3600) + 1) * 3600`. Fällt die
## Anlage auf eine volle Stunde, liegt er eine Stunde später, nie in derselben Sekunde. Ein negatives
## [param t_anlage] zählt als 0.
static func erster_zug(t_anlage: int) -> int:
	var t: int = maxi(t_anlage, 0)
	return (Festkomma.ab_div(t, STUNDE_S, Fehlerzaehler.new()) + 1) * STUNDE_S


## Nächster Zug: `t_zug + takt_s`, mit dem beim Zug gültigen [param takt_s].
static func naechster_zug(t_zug: int, takt_s: int) -> int:
	return t_zug + takt_s
