## Formel `stufe` des Nachweises (GDD nachweis.md Formel „stufe“, Regel 8, Story nachweis/011, TR-nachweis-011):
## reine Ganzzahl-Funktion ohne Division. `d = min(|ergebnis|, deckel)`; `ebene` ist die Zahl der erreichten
## Schwellen (`d · 1000 ≥ pm · basis`); `stufe_idx = sign(ergebnis) · ebene` von −3 bis +3. Das größte Produkt
## (9 · 10^18) liegt unter 2^63 − 1. Die Schwellen kommen als Parameter (Klasse B, Eigentümer Prognose, Story 004),
## nie als eigene Daten. Der Nachweis nutzt eine eigene Funktion, weil er keine Klasse eines anderen Systems nutzt.
class_name NachweisStufe
extends RefCounted


## `min(|wert|, deckel)`: Betrag, der auf [constant NachweisBasis.DECKEL] begrenzt ist (auch bei ±2^61).
static func betrag(wert: int) -> int:
	return mini(absi(clampi(wert, -NachweisBasis.DECKEL, NachweisBasis.DECKEL)), NachweisBasis.DECKEL)


## Stufe von [param ergebnis] bezogen auf [param basis] bei den Schwellen in Promille. Vorbedingung: `basis` liegt in
## 1 bis [constant NachweisBasis.DECKEL] (so liefert es [method NachweisBasis.basis]); außerhalb wird es dorthin
## begrenzt, damit kein Produkt überläuft und die Schwellen nie bei 0 enden. Vorzeichen ist die Richtung,
## 0 heißt „kaum Wirkung“, 1 bis 3 ist die Stärke. Vorbedingung der Schwellen: `pm` liegt in 0 bis 1000 (die
## Spannen im GDD reichen bis 400); die Ladeprüfung der Prognose sichert das ab und sorgt für strenges Aufsteigen.
## Mit `basis` ≤ [constant NachweisBasis.DECKEL] bleibt `pm · basis` unter 2^63.
static func stufe_idx(ergebnis: int, basis: int, klein_pm: int, mittel_pm: int, gross_pm: int) -> int:
	var d: int = betrag(ergebnis)
	var b: int = clampi(basis, 1, NachweisBasis.DECKEL)
	var skaliert: int = d * 1000
	var ebene: int = 0
	for pm: int in [klein_pm, mittel_pm, gross_pm]:
		if skaliert >= pm * b:
			ebene += 1
	return signi(ergebnis) * ebene
