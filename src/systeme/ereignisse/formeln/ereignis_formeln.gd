## Reine Formeln von Ereignisse (klein) (Ereignisse Story 004 und 005, GDD Regeln 3 bis 5, Formulas `ereignis_index`,
## `hafen_wahl`, `anlass_wahl`, `faktor_dauer` und `abstand_plan`, TR-ereignisse-003).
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
## Rückgabe von [method anlass_wahl], wenn kein Anlass ein Gewicht über 0 hat.
const KEIN_ANLASS: int = -1
## Größte Planungsnummer k, 2^29−1; mit ihr endet die Kette der Planungen (GDD Edge Case).
const K_MAX: int = 536870911
## Promille-Nenner von `streu_pm`.
const PROMILLE: int = 1000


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


## Stelle des gezogenen Anlasses in Schlüsselreihenfolge (`regeln.anlass(i)`): der erste Anlass mit `kum > r`,
## `r = zufall_bereich(w_a, G)`. Ein Anlass mit Gewicht 0 hat `kum` gleich dem Vorgänger und wird nie getroffen.
## Ist `G` 0 (kein Gewicht), liefert die Funktion [constant KEIN_ANLASS] und `fehler` steigt um 1.
static func anlass_wahl(w_a: int, regeln: EreignisRegeln, fehler: Fehlerzaehler) -> int:
	var g: int = regeln.gewicht_summe()
	var r: int = Zufall.zufall_bereich(w_a, g, fehler)
	if g < 1:
		return KEIN_ANLASS
	var kum: int = 0
	for i: int in regeln.anlass_zahl():
		kum += regeln.anlass(i)[&"gewicht"] as int
		if kum > r:
			return i
	return KEIN_ANLASS


## `faktor_pm = f_min + f_schritt · zufall_bereich(w_f, ab_div(f_max − f_min, f_schritt) + 1)` für den Anlass
## [param anlass] (Felder `f_min`, `f_max`, `f_schritt`). Bei `f_min` gleich `f_max` ist der Wert fest.
static func faktor_pm(w_f: int, anlass: Dictionary, fehler: Fehlerzaehler) -> int:
	return _stufe(w_f, anlass[&"f_min"] as int, anlass[&"f_max"] as int, anlass[&"f_schritt"] as int, fehler)


## `dauer_s = d_min + d_schritt · zufall_bereich(w_d, ab_div(d_max − d_min, d_schritt) + 1)` für den Anlass
## [param anlass] (Felder `d_min`, `d_max`, `d_schritt`).
static func dauer_s(w_d: int, anlass: Dictionary, fehler: Fehlerzaehler) -> int:
	return _stufe(w_d, anlass[&"d_min"] as int, anlass[&"d_max"] as int, anlass[&"d_schritt"] as int, fehler)


## `abstand_s = a_lo + zufall_bereich(w_t, a_hi − a_lo + 1)` mit `a_lo = rund_div(takt · (1000 − streu), 1000)` und
## `a_hi = rund_div(takt · (1000 + streu), 1000)`. [param takt_s] ist `ereignis_takt_s`, [param streu_pm] die Streuung.
static func abstand_s(w_t: int, takt_s: int, streu_pm: int, fehler: Fehlerzaehler) -> int:
	var a_lo: int = Festkomma.rund_div(takt_s * (PROMILLE - streu_pm), PROMILLE, fehler)
	var a_hi: int = Festkomma.rund_div(takt_s * (PROMILLE + streu_pm), PROMILLE, fehler)
	return a_lo + Zufall.zufall_bereich(w_t, a_hi - a_lo + 1, fehler)


# `w_min + schritt · zufall_bereich(w, ab_div(w_max − w_min, schritt) + 1)`.
static func _stufe(w: int, w_min: int, w_max: int, schritt: int, fehler: Fehlerzaehler) -> int:
	var n: int = Festkomma.ab_div(w_max - w_min, schritt, fehler) + 1
	return w_min + schritt * Zufall.zufall_bereich(w, n, fehler)
