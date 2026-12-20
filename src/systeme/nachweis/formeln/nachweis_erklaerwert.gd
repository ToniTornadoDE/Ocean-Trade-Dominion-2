## Formel `erklaerwert_rang` des Nachweises (GDD nachweis.md Formel „erklaerwert_rang“, Regel 9, Story nachweis/013,
## TR-nachweis-011). Reine Ganzzahl-Funktionen ohne Zustand; Divisionen nur über [method Festkomma.rund_div].
## Der Nachweis liest `n_c`, `betriebskosten_tag`, `erloes_grund`, Gewichte und `ursache_min_pm` selbst und reicht
## sie als Parameter herein (Verdrahtung mit den Stellschrauben: offen, Story 015). Die Betriebskosten sind keine
## Ursache. Ungültige Erklärwerte setzt [method beitraege_gueltig] (Story 014) auf `c_v` = 0, nicht [method beitraege].
class_name NachweisErklaerwert
extends RefCounted

## Reihenfolge der Erklärwerte; bei Gleichstand gewinnt der kleinere Index (Rückgabe von [method ursache] 1 bis 3).
const URSACHE_KEINE: int = 0
const URSACHE_TEU: int = 1
const URSACHE_WARTEZEIT: int = 2
const URSACHE_WARTEND: int = 3


## `m = rund_div(erl_H + erl_X, teu_H + teu_X)`, bei Nenner 0 `erloes_grund`.
static func mittlerer_erloes_je_teu(erl_h: int, erl_x: int, teu_h: int, teu_x: int, erloes_grund: int,
		fehler: FehlerPort) -> int:
	var nenner: int = teu_h + teu_x
	if nenner == 0:
		return erloes_grund
	return Festkomma.rund_div(erl_h + erl_x, nenner, fehler.zaehler())


## `bk = rund_div(Σ n_c · betriebskosten_tag_c, Σ n_c)`, bei Σ n_c = 0 gleich 0. Beide Felder haben je Klasse
## dieselbe Position; bei ungleicher Größe zählt die kürzere.
static func mittlere_betriebskosten(n_je_klasse: Array[int], kosten_tag_je_klasse: Array[int],
		fehler: FehlerPort) -> int:
	var summe_n: int = 0
	var summe_kosten: int = 0
	for i: int in range(mini(n_je_klasse.size(), kosten_tag_je_klasse.size())):
		summe_n += n_je_klasse[i]
		summe_kosten += n_je_klasse[i] * kosten_tag_je_klasse[i]
	if summe_n == 0:
		return 0
	return Festkomma.rund_div(summe_kosten, summe_n, fehler.zaehler())


## `[c_teu, c_wz, c_wt]` in der Reihenfolge der Rangfolge. `c_teu = Δteu · m`;
## `c_wz = −sign(Δws) · rund_div(rund_div(|Δws| · bk, 86 400) · gew_wz_pm, 1000)` (geteilt vor der Gewichtung);
## `c_wt = −sign(Δw) · rund_div(|Δw| · m · gew_wt_pm, 1000)`. Bei `bk` = 0 oder Gewicht 0 ist `c_wz` = 0.
static func beitraege(m: int, bk: int, delta_teu: int, delta_ws: int, delta_w: int, gew_wz_pm: int,
		gew_wt_pm: int, fehler: FehlerPort) -> Array[int]:
	var z: Fehlerzaehler = fehler.zaehler()
	var c_teu: int = delta_teu * m
	var tage: int = Festkomma.rund_div(absi(delta_ws) * bk, NachweisBasis.SEKUNDEN_JE_TAG, z)
	var c_wz: int = -signi(delta_ws) * Festkomma.rund_div(tage * gew_wz_pm, 1000, z)
	var c_wt: int = -signi(delta_w) * Festkomma.rund_div(absi(delta_w) * m * gew_wt_pm, 1000, z)
	return [c_teu, c_wz, c_wt]


## `ursache`: 1 bis 3 für den Erklärwert mit dem größten |c_v| unter allen mit `sign(c_v) = sign(ergebnis)` und
## `|c_v| · 1000 ≥ ursache_min_pm · |ergebnis|`; bei Gleichstand der kleinere Index. 0 ohne Kandidat, bei
## [param stufe_idx] 0 (Ebene 0, „kaum Wirkung“) und bei `ergebnis` 0. `|ergebnis|` und `|c_v|` sind auf
## [constant NachweisBasis.DECKEL] begrenzt, damit kein Produkt überläuft (500 · 9 · 10^15 < 2^63).
static func ursache(beitraege_cv: Array[int], ergebnis: int, stufe_idx: int, ursache_min_pm: int) -> int:
	if stufe_idx == 0 or ergebnis == 0:
		return URSACHE_KEINE
	var vorzeichen: int = signi(ergebnis)
	var schwelle: int = ursache_min_pm * NachweisStufe.betrag(ergebnis)
	var bester: int = URSACHE_KEINE
	var bester_betrag: int = 0
	for i: int in range(beitraege_cv.size()):
		var c: int = beitraege_cv[i]
		if signi(c) != vorzeichen:
			continue
		var betrag: int = NachweisStufe.betrag(c)
		if betrag * 1000 >= schwelle and betrag > bester_betrag:
			bester = i + 1
			bester_betrag = betrag
	return bester


## Gültigkeit je Erklärwert in der Reihenfolge von [method beitraege] (Story 014): nur `teu` kann ungültig sein
## ([param teu_gueltig], aus [member Messwerte.teu_gueltig] von Haupt- und Kontrollwert); Wartezeit und wartende TEU sättigen
## nach GDD nicht.
static func gueltig_je_erklaerwert(teu_gueltig: bool) -> Array[bool]:
	return [teu_gueltig, true, true]


## Setzt `c_v` jedes ungültigen Erklärwerts auf 0 (Story 014, GDD Formel `wert_gueltig`); die übrigen bleiben unverändert.
## [param gueltig_je_wert] hat dieselbe Reihenfolge wie [param beitraege_cv]; fehlt ein Eintrag, gilt der Erklärwert als gültig.
static func beitraege_gueltig(beitraege_cv: Array[int], gueltig_je_wert: Array[bool]) -> Array[int]:
	var ergebnis: Array[int] = []
	for i: int in range(beitraege_cv.size()):
		var gueltig: bool = gueltig_je_wert[i] if i < gueltig_je_wert.size() else true
		ergebnis.append(beitraege_cv[i] if gueltig else 0)
	return ergebnis
