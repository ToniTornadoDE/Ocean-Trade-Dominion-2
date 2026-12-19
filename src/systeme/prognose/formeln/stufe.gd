## Formel `stufe` der Prognose (GDD prognose.md, Regel 7; TR-prognose-013): reine Ganzzahl-Funktion ohne Division.
## `d = min(|delta|, deckel)`; `ebene` ist die Zahl der erreichten Schwellen (`d·1000 ≥ pm · basis_m`);
## `stufe_idx = sign(delta) · ebene` von −3 bis +3. Das größte Produkt (9·10^18) liegt unter 2^63 − 1.
## Die Schwellen kommen als Parameter (Klasse B, Eigentümer Prognose; sie steigen streng, das prüft das Laden).
class_name PrognoseStufe
extends RefCounted


## Stufe von [param delta] bezogen auf [param basis_m] bei den Schwellen in Promille. Vorbedingung: `basis_m` liegt in
## 1 bis [constant PrognoseMessung.DECKEL] (so liefert es [method PrognoseMessung.basis_m]); außerhalb wird es dorthin
## begrenzt, damit kein Produkt überläuft und die Schwellen nie bei 0 enden.
## Vorzeichen ist die Richtung, 0 heißt „kaum Wirkung“, 1 bis 3 ist die Stärke.
static func stufe_idx(delta: int, basis_m: int, klein_pm: int, mittel_pm: int, gross_pm: int) -> int:
	var d: int = mini(absi(clampi(delta, -PrognoseMessung.DECKEL, PrognoseMessung.DECKEL)), PrognoseMessung.DECKEL)
	var basis: int = clampi(basis_m, 1, PrognoseMessung.DECKEL)
	var skaliert: int = d * 1000
	var ebene: int = 0
	for pm: int in [klein_pm, mittel_pm, gross_pm]:
		if skaliert >= pm * basis:
			ebene += 1
	return signi(delta) * ebene
