## Formel `abstand_s` von Fracht und Nachfrage (Fracht Story 008, GDD Regel 3 und Formulas,
## ADR-0001, TR-fracht-003, TR-fracht-004).
##
## Reine Funktionen auf Ganzzahlen: der mittlere Abstand `T` zwischen zwei `fracht_entsteht` eines
## Hafens aus dem wirksamen Aufkommen `auf_eff`, geklemmt auf `T_min_s` bis `T_max_s`, und die
## gleichverteilte Streuung um `T` mit `w2`. Jede Division läuft über `Festkomma.rund_div`, der
## Zufall nur über `Zufall.zufall_bereich`. Die Stellschrauben kommen aus `FrachtRegeln`.
## Bei `auf_eff` 0 plant Story 013 kein Ereignis und ruft nichts auf; trotzdem teilt `t_mittel`
## dann nicht durch 0, sondern zählt über `rund_div` einen Fehler und liefert `T_min_s`.
class_name AbstandRechnung
extends RefCounted

## Sekunden je Spieltag.
const TAG_S: int = 86400
## Nenner der Streuung in Promille.
const PROMILLE: int = 1000


## Mittlere Menge je Ladung: `rund_div(menge_min + menge_max, 2)`.
static func m_mittel(regeln: FrachtRegeln, fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(regeln.wert(&"menge_min") + regeln.wert(&"menge_max"), 2, fehler)


## Mittlerer Abstand `T = clamp(rund_div(86400 * m_mittel, auf_eff), T_min_s, T_max_s)` in Sekunden.
static func t_mittel(auf_eff: int, regeln: FrachtRegeln, fehler: Fehlerzaehler) -> int:
	var roh: int = Festkomma.rund_div(TAG_S * m_mittel(regeln, fehler), auf_eff, fehler)
	return clampi(roh, regeln.wert(&"T_min_s"), regeln.wert(&"T_max_s"))


## Untere Grenze der Spanne: `rund_div(T * (1000 - streu_pm), 1000)`.
static func t_lo(t: int, regeln: FrachtRegeln, fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(t * (PROMILLE - regeln.wert(&"streu_pm")), PROMILLE, fehler)


## Obere Grenze der Spanne: `rund_div(T * (1000 + streu_pm), 1000)`.
static func t_hi(t: int, regeln: FrachtRegeln, fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(t * (PROMILLE + regeln.wert(&"streu_pm")), PROMILLE, fehler)


## Abstand zum nächsten `fracht_entsteht` in Sekunden: `T_lo + zufall_bereich(w2, T_hi - T_lo + 1)`.
## `w2` ist der dritte Zufallswert des Ereignisses (0 bis 2^32 - 1).
static func abstand_s(auf_eff: int, w2: int, regeln: FrachtRegeln, fehler: Fehlerzaehler) -> int:
	var t: int = t_mittel(auf_eff, regeln, fehler)
	var lo: int = t_lo(t, regeln, fehler)
	var hi: int = t_hi(t, regeln, fehler)
	return lo + Zufall.zufall_bereich(w2, hi - lo + 1, fehler)
