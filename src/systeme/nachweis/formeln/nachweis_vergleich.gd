## Formel `vergleich` des Nachweises und Wahl des Messpunkts für `sp` (GDD nachweis.md Formel „vergleich“,
## Regeln 6 und 10, Story nachweis/011, TR-nachweis-015). Reine Ganzzahl-Funktionen ohne Zustand. `sp` rechnet der
## Nachweis selbst aus `delta` und `erl(Basis)` des gewählten Messpunkts, nie aus einer gespeicherten Stufe.
## Das Lesen der Ablage beim Fertigstellen gehört zu Story 012; hier kommen nur die Werte als Parameter an.
## Die Wörter der Stufen und Vergleiche stehen in der String-Tabelle (Story 016), nicht hier.
class_name NachweisVergleich
extends RefCounted

## Code „ohne Prognose“ (keine Prognose-Stufe vorhanden).
const OHNE_PROGNOSE: int = 9
## Code „anders“ (Richtung abweicht).
const ANDERS: int = 2


## `vergleich`: [constant OHNE_PROGNOSE], wenn [param hat_prognose] falsch ist; sonst [constant ANDERS], wenn
## `sp · se < 0`; sonst `sign(|se| − |sp|)` (−1 schwächer, 0 wie, +1 stärker). Ist eine Stufe 0, entsteht nie „anders“.
static func vergleich(sp: int, se: int, hat_prognose: bool) -> int:
	if not hat_prognose:
		return OHNE_PROGNOSE
	if sp * se < 0:
		return ANDERS
	return signi(absi(se) - absi(sp))


## `abstand = se − sp` für die Test-Messung. Bei „ohne Prognose“ entfällt er; der Aufrufer ruft dies dann nicht auf.
static func abstand(sp: int, se: int) -> int:
	return se - sp


## Index des Messpunkts in [param messpunkte_s] für die Fensterlänge [param laenge_s]: der letzte, der höchstens
## `laenge_s` liegt, bei kürzerer Länge der erste. [param messpunkte_s] sind die Messpunkte der Prognose in Sekunden
## seit der Annahme, aufsteigend; sie kommen vom Aufrufer aus den Regeldaten (Verdrahtung über den Host: Story 015),
## nie als Konstante hier. [param erreicht] ist die Anzahl erreichter Messpunkte in der Ablage, von 0 bis zur Zahl
## der Messpunkte; die erreichten sind die ersten `erreicht` Plätze. Ein leeres Array ergibt −1. Ist dieser Messpunkt nicht unter den [param erreicht] erreichten
## (Abschluss vorzeitig beendet, nach Pause oder Neuladen; GDD Regel 6, AC-44), gilt „ohne Prognose“ und das Ergebnis
## ist −1. Ein späterer, nur weiter zurückliegender Messpunkt ersetzt den benötigten nicht.
static func messpunkt_index(laenge_s: int, erreicht: int, messpunkte_s: Array[int]) -> int:
	if messpunkte_s.is_empty():
		return -1
	var benoetigt: int = 0
	for i: int in range(messpunkte_s.size()):
		if messpunkte_s[i] <= laenge_s:
			benoetigt = i
	if erreicht <= benoetigt:
		return -1
	return benoetigt


## `sp`: Stufe aus [param delta] und `erl(Basis)` am gewählten Messpunkt. `basis` rechnet mit der Länge dieses
## Messpunkts ([param messpunkt_laenge_s], Formel `basis`; `messpunkte_s[messpunkt_index(...)]`); die Schwellen
## kommen als Parameter. Vorbedingung der Schwellen: siehe [method NachweisStufe.stufe_idx].
static func sp(delta: int, erl_basis: int, messpunkt_laenge_s: int, bk_min: int,
		klein_pm: int, mittel_pm: int, gross_pm: int, fehler: FehlerPort) -> int:
	var basis: int = NachweisBasis.basis(messpunkt_laenge_s, erl_basis, bk_min, fehler)
	return NachweisStufe.stufe_idx(delta, basis, klein_pm, mittel_pm, gross_pm)
