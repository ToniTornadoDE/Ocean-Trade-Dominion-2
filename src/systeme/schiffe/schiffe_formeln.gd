## Zeitformeln von Schiffe und Reisen (Story 002, GDD Formulas, ADR-0001). Reine Funktionen ohne
## Zustand: Der Aufrufer liest Regeldaten und Weltdaten und übergibt sie als Parameter. Alle
## Zeiten sind ganze Sekunden; Halbe runden über `Festkomma.rund_div` von null weg.
class_name SchiffeFormeln
extends RefCounted

## Sekunden je Distanzeinheit vor dem Zeitfaktor (GDD Formel `reise_s`).
const SEKUNDEN_FAKTOR: int = 360
## Teiler für Promille-Werte.
const PROMILLE: int = 1000
## Zahl der Ereignisse je Etappe (`ankunft`, `liegezeit_ende`, `abfahrt`). Ersetzt die vorläufige 4
## aus Liniennetz und Takt.
const E_ETAPPE: int = 3
## Sekunden je Tag.
const TAG_S: int = 86400


## Reisedauer in Sekunden: `rund_div(distanz · 360 · zeit_faktor_pm, geschwindigkeit)`.
## `geschwindigkeit` 0 liefert 0 und erhöht `fehler`; Weltdaten lehnen das vorher ab.
static func reise_s(distanz: int, geschwindigkeit: int, zeit_faktor_pm: int,
		fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(distanz * SEKUNDEN_FAKTOR * zeit_faktor_pm, geschwindigkeit, fehler)


## [method reise_s] mit dem Zeitfaktor aus [param regeldaten] als [code]func(distanz: int, geschwindigkeit: int) ->
## int[/code]. Der Host reicht sie an [method Investitionen.vorlauf_s] weiter: Investitionen nennt keine Klasse von
## Schiffe und Reisen. Ohne Regeldaten ist die Quelle ungültig (leeres Callable).
static func reise_quelle(regeldaten: SchiffeRegeldaten) -> Callable:
	if regeldaten == null:
		return Callable()
	var zeit_faktor_pm: int = regeldaten.zeit_faktor_pm
	return func(distanz: int, geschwindigkeit: int) -> int:
		return reise_s(distanz, geschwindigkeit, zeit_faktor_pm, Fehlerzaehler.new())


## Liegezeit in Sekunden: `grund_s + je_teu_s · (geloescht_teu + geladen_teu)`.
static func liegezeit_s(grund_s: int, je_teu_s: int, geloescht_teu: int, geladen_teu: int) -> int:
	return grund_s + je_teu_s * (geloescht_teu + geladen_teu)


## Planungswert des Halts in Sekunden:
## `grund_s + je_teu_s · rund_div(2 · kapazitaet · fuell_plan_pm, 1000)`.
static func halt_s(kapazitaet: int, fuell_plan_pm: int, grund_s: int, je_teu_s: int,
		fehler: Fehlerzaehler) -> int:
	return grund_s + je_teu_s * Festkomma.rund_div(2 * kapazitaet * fuell_plan_pm, PROMILLE, fehler)


## Kürzeste Etappe in Sekunden: `reise_s + grund_s`.
static func etappe_min_s(reise: int, grund_s: int) -> int:
	return reise + grund_s


## Höchstzahl Ereignisse eines Schiffes je Tag mit abschneidender Ganzzahldivision:
## `(E_ETAPPE · 86400 + etappe_min_s − 1) / etappe_min_s`. `etappe_min_s` 0 liefert 0 und
## erhöht `fehler`. Die Division läuft über `Festkomma.ab_div`; für positive Werte schneidet sie ab.
static func e_schiff_max(etappe_min: int, fehler: Fehlerzaehler) -> int:
	return Festkomma.ab_div(E_ETAPPE * TAG_S + etappe_min - 1, etappe_min, fehler)


## Entwurfsgrenze für `flotte_max` (keine Laufzeitformel, nicht im Zustand), abschneidende
## Ganzzahldivision: `ereignisse_pro_tag · anteil_schiffe_pm / (1000 · besitzer_anz · e_schiff_max)`.
## Ein Nenner 0 liefert 0; ein Überlauf des Zählers sättigt (`Festkomma.fest_mul`); beides
## erhöht `fehler`. Alle Eingaben sind nicht negativ.
static func flotte_grenze(ereignisse_pro_tag: int, anteil_schiffe_pm: int, besitzer_anz: int,
		e_schiff: int, fehler: Fehlerzaehler) -> int:
	var zaehler: int = Festkomma.fest_mul(ereignisse_pro_tag, anteil_schiffe_pm, 1, fehler)
	return Festkomma.ab_div(zaehler, PROMILLE * besitzer_anz * e_schiff, fehler)
