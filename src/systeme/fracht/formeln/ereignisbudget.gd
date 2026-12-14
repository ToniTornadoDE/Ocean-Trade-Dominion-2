## Ereignisbudget von Fracht und Nachfrage (Fracht Story 013, GDD Formulas `fracht_ereignisse_tag`,
## AC-55, AC-56; ADR-0005 §12).
##
## `E_fracht = Σ rund_div(86400, T_i) + 1` über Häfen mit `aufkommen` > 0; `T_i` ist der mittlere
## Abstand des Hafens ([method AbstandRechnung.t_mittel]), das `+ 1` ist der `nachfrage_wandel` des
## Tages. Nur Ganzzahlen; Divisionen über [Festkomma].
class_name Ereignisbudget
extends RefCounted

## Gemeinsames Budget aller Systeme in Ereignissen je Spieltag (ADR-0005 §12).
const GEMEINSAM_JE_TAG: int = 7800
## Obergrenze des Fracht-Anteils je Tag: alle Häfen an `T_min_s` (AC-55, 12 Häfen, T_min_s 1800).
const ANTEIL_MAX_JE_TAG: int = 577


## `E_fracht` für [param aufkommen] (Hafen -> wirksames `aufkommen`); Häfen mit 0 zählen nicht.
## Rechenfehler zählen in [param fehler].
static func e_fracht(regeln: FrachtRegeln, aufkommen: Dictionary[int, int], fehler: Fehlerzaehler) -> int:
	var summe: int = 1
	var haefen: Array = aufkommen.keys()
	haefen.sort()
	for h: int in haefen:
		var auf: int = aufkommen[h]
		if auf > 0:
			var t: int = AbstandRechnung.t_mittel(auf, regeln, fehler)
			summe += Festkomma.rund_div(AbstandRechnung.TAG_S, t, fehler)
	return summe


## Wirksames `aufkommen` je Hafen des Zustands (Hafen -> Wert), ohne Nachfrage-Faktor.
static func aufkommen_aus(zustand: FrachtZustand) -> Dictionary[int, int]:
	var r: Dictionary[int, int] = {}
	for h: int in zustand.gewichts_haefen():
		r[h] = zustand.aufkommen(h)
	return r
