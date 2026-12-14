## Reine Formeln von Ereignisse (klein) (Ereignisse Story 004, GDD Regeln 3 und 4, Formulas `ereignis_index` und
## `hafen_wahl`, TR-ereignisse-003).
##
## Ohne Zustand, nur Ganzzahlen. Der Zufall bleibt Sache des Kerns: Die Formeln liefern den Index für
## `zufall_wert` und bilden den Wert w_h auf die freie Hafenliste ab.
class_name EreignisFormeln
extends RefCounted

## Zahl der Ziehungen je Planung: 0 Hafen, 1 Anlass, 2 Faktor, 3 Dauer, 4 Abstand.
const ZIEHUNGEN: int = 5
## Zahl der Indizes je Planung; 5 bis 7 bleiben für Stufe 1 frei.
const INDIZES_JE_PLANUNG: int = 8
## Rückgabe von [method hafen_wahl], wenn kein Hafen frei ist.
const KEIN_HAFEN: int = -1


## `ereignis_index = 8 · k + i` für Planungsnummer [param k] (0 bis 2^29−1) und Ziehung [param i] (0 bis 4).
static func index(k: int, i: int) -> int:
	return INDIZES_JE_PLANUNG * k + i


## Stelle in der freien Liste: `(w_h · n_f) >> 32` mit [param w_h] aus 0 bis 2^32−1 und [param n_f] ab 1.
static func hafen_index(w_h: int, n_f: int, fehler: Fehlerzaehler = null) -> int:
	var f: Fehlerzaehler = fehler if fehler != null else Fehlerzaehler.new()
	return Zufall.zufall_bereich(w_h, n_f, f)


## `hafen = F[zufall_bereich(w_h, n_f)]`. [param frei] sind die freien Häfen; die Funktion ordnet eine Kopie nach
## Hafenkennung aufsteigend. Bei leerer Liste ruft sie `zufall_bereich` nicht und liefert [constant KEIN_HAFEN].
static func hafen_wahl(w_h: int, frei: Array[int], fehler: Fehlerzaehler) -> int:
	if frei.is_empty():
		return KEIN_HAFEN
	var geordnet: Array[int] = frei.duplicate()
	geordnet.sort()
	return geordnet[Zufall.zufall_bereich(w_h, geordnet.size(), fehler)]
