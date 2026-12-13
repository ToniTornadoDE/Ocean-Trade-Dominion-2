## Zeitformeln von Schiffe und Reisen (Story 002, GDD Formulas, ADR-0001). Reine Funktionen ohne
## Zustand: Der Aufrufer liest Regeldaten und Weltdaten und übergibt sie als Parameter. Alle
## Zeiten sind ganze Sekunden; Halbe runden über `Festkomma.rund_div` von null weg.
class_name SchiffeFormeln
extends RefCounted

## Sekunden je Distanzeinheit vor dem Zeitfaktor (GDD Formel `reise_s`).
const SEKUNDEN_FAKTOR: int = 360
## Teiler für Promille-Werte.
const PROMILLE: int = 1000


## Reisedauer in Sekunden: `rund_div(distanz · 360 · zeit_faktor_pm, geschwindigkeit)`.
## `geschwindigkeit` 0 liefert 0 und erhöht `fehler`; Weltdaten lehnen das vorher ab.
static func reise_s(distanz: int, geschwindigkeit: int, zeit_faktor_pm: int,
		fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(distanz * SEKUNDEN_FAKTOR * zeit_faktor_pm, geschwindigkeit, fehler)


## Liegezeit in Sekunden: `grund_s + je_teu_s · (geloescht_teu + geladen_teu)`.
static func liegezeit_s(grund_s: int, je_teu_s: int, geloescht_teu: int, geladen_teu: int) -> int:
	return grund_s + je_teu_s * (geloescht_teu + geladen_teu)


## Planungswert des Halts in Sekunden:
## `grund_s + je_teu_s · rund_div(2 · kapazitaet · fuell_plan_pm, 1000)`.
static func halt_s(kapazitaet: int, fuell_plan_pm: int, grund_s: int, je_teu_s: int,
		fehler: Fehlerzaehler) -> int:
	return grund_s + je_teu_s * Festkomma.rund_div(2 * kapazitaet * fuell_plan_pm, PROMILLE, fehler)
