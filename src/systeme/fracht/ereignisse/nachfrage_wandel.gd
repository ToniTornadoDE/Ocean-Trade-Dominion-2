## Behandlung des Ereignisses `nachfrage_wandel` (Fracht Story 011, GDD Regeln 6 und 14, Formulas
## `wachstum`, AC-19, AC-20, AC-73; ADR-0005 §5, Phase 5).
##
## Einmal je Spieltag um 00:00 Weltzeit, je Tag einzeln. Reihenfolge (Regel 14): Tageszähler der
## abgelieferten TEU auf 0, dann Wachstum aller `aufkommen`, dann die Anziehung des neuen Tags.
## Nur Ganzzahlen; Rundung und Spieltag über [Festkomma].
class_name NachfrageWandel
extends RefCounted

## Sekunden je Spieltag, Abstand zwischen zwei Ereignissen.
const SEKUNDEN_JE_TAG: int = AnziehungRechnung.SEKUNDEN_JE_TAG
## Stellschraube des Wachstums in den Regeldaten (Promille je Tag).
const WACHSTUM_PM: StringName = &"wachstum_pm"


## Behandelt ein `nachfrage_wandel` zur Weltzeit [param zeit_s] und gibt die Zeit des nächsten
## Ereignisses zurück (00:00 des folgenden Spieltags). [param phasen] führt die Phase je Paar in der
## Reihenfolge von [method FrachtRegeln.paare]. Rechenfehler zählen in [param fehler].
static func behandeln(zustand: FrachtZustand, regeln: FrachtRegeln, phasen: Array[int], zeit_s: int,
		fehler: Fehlerzaehler) -> int:
	var spieltag: int = AnziehungRechnung.spieltag_aus(zeit_s, fehler)
	_tageszaehler_nullen(zustand)
	_wachstum(zustand, regeln, fehler)
	for h: int in regeln.haefen():
		zustand.anziehung_setzen(h, AnziehungRechnung.anziehung(regeln, phasen, h, spieltag, fehler))
	return (spieltag + 1) * SEKUNDEN_JE_TAG


## `aufkommen' = min(aufkommen_max, aufkommen + rund_div(aufkommen * wachstum_pm, 1000))`.
## Ein Hafen ohne Eintrag in den Regeldaten bleibt unverändert.
static func wachstum_von(aufkommen: int, maximum: int, wachstum_pm: int, fehler: Fehlerzaehler) -> int:
	return mini(maximum, aufkommen + Festkomma.rund_div(aufkommen * wachstum_pm, 1000, fehler))


# Der Zustand kennt kein Leeren; die Zähler gehen auf 0, der Gesamtzähler bleibt (AC-73).
static func _tageszaehler_nullen(zustand: FrachtZustand) -> void:
	for b: int in zustand.abgeliefert_heute_besitzer():
		for ziel: int in zustand.abgeliefert_heute_ziele(b):
			zustand.abgeliefert_heute_setzen(b, ziel, 0)


static func _wachstum(zustand: FrachtZustand, regeln: FrachtRegeln, fehler: Fehlerzaehler) -> void:
	var pm: int = regeln.wert(WACHSTUM_PM)
	for h: int in regeln.haefen():
		zustand.aufkommen_setzen(h, wachstum_von(zustand.aufkommen(h), regeln.aufkommen_max(h), pm, fehler))
