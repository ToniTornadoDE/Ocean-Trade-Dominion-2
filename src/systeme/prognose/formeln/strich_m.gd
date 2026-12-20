## Formel `strich_m` der Prognose (GDD prognose.md, Regel 14; TR-prognose-013): der Messpunkt, dessen Stufe die stehende
## Strichelung der Karte zeigt. `strich_m = max{ m in messpunkte_s : m erreicht, m <= min(t, t_ende) - t_i }`; gibt es keinen
## solchen Messpunkt, gilt nach dem Fensterende (t >= t_ende) der erste Messpunkt, sobald er in der Ablage liegt (wie `sp` im
## Nachweis); sonst steht kein Strich. Reine Ganzzahl-Funktion ohne Wirkung auf Zustand, Zähler oder Fehlerzähler.
class_name PrognoseStrichM
extends RefCounted

## Wert von `t_ende_s`, solange das Nachweis-Fenster nicht beendet ist (Spielzeiten sind nie negativ).
const FENSTER_OFFEN: int = -1
## Rückgabe, wenn kein Strich steht.
const KEIN_STRICH: int = -1


## 0-basierter Index des Messpunkts `strich_m` in [param messpunkte_s]; [constant KEIN_STRICH] ohne Strich.
## [param erreicht] ist die Zahl der Messpunkte in der Ablage (höchstens `messpunkte_s.size()`), [param t_s] die aktuelle
## Spielzeit, [param t_i_s] die Annahmezeit, [param t_ende_s] das Fensterende oder [constant FENSTER_OFFEN].
static func messpunkt_idx(messpunkte_s: Array[int], erreicht: int, t_s: int, t_i_s: int, t_ende_s: int) -> int:
	var anzahl: int = mini(erreicht, messpunkte_s.size())
	if anzahl <= 0:
		return KEIN_STRICH
	var ende_erreicht: bool = t_ende_s != FENSTER_OFFEN and t_s >= t_ende_s
	var bis_s: int = mini(t_s, t_ende_s) if t_ende_s != FENSTER_OFFEN else t_s
	var vergangen_s: int = bis_s - t_i_s
	var beste: int = KEIN_STRICH
	for j: int in anzahl:
		if messpunkte_s[j] <= vergangen_s:
			beste = j
	if beste == KEIN_STRICH and ende_erreicht:
		return 0
	return beste
