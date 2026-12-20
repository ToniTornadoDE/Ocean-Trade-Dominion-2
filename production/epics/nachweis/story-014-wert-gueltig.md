# Story 014: `wert_gueltig` und Grund „Wert ungültig“

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 12; Formel `wert_gueltig`; Edge Case „Summe in Wirtschaft gesättigt“; AC-27, AC-28)
**Requirement**: `TR-nachweis-009` (Grund „Wert ungültig“; nie geschätzt)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Steht ein Summand von `erloes` oder `betrieb` in irgendeinem Verlauf des Fensters an `t_z` oder `t_ende` auf 2^63 − 1, lauten alle Eingriffe und der Rest des Fensters „nicht ermittelt (Wert ungültig)“. Ein ungültiger Erklärwert setzt nur dessen c_v auf 0. Die Gültigkeit kommt aus `Messwerte.gueltig` bzw. der getrennt lesbaren Gültigkeit von `teu` (Story 005).

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3: gesättigte Summanden setzen `gueltig` auf falsch; Implementation Guidelines: nie schätzen)
**ADR Decision Summary**: Gesättigte Summanden setzen `gueltig` auf falsch. Der Nachweis schätzt nie; ohne gültigen Wert lautet das Ergebnis „nicht ermittelt“.
**ADR Version**: 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Feature)**:
- Required: Gesättigte Summanden setzen `gueltig` auf falsch (ADR-0006 §3).
- Forbidden: Der Nachweis schätzt nie einen Wert.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-27, AC-28), auf diese Story zugeschnitten:*

- [x] **AC-1 Hauptwert ungültig (GDD AC-27).** GIVEN `S_erloes` im Hauptverlauf steht auf 2^63 − 1, WHEN das Fenster fertig wird, THEN lauten alle Eingriffe des Fensters und der Rest „nicht ermittelt“ mit Grund „Wert ungültig“, ohne Stufe und Betrag. Dasselbe gilt für einen gesättigten Summanden von `betrieb` in einer Kontrolle an `t_z`.
- [~] **AC-2 Erklärwert ungültig (GDD AC-28). Teilweise, Verdrahtung in 015.** GIVEN nur `S_teu` in Kontrolle_1 ist gesättigt, WHEN gerechnet wird, THEN hat E1 Stufe und Betrag, c_teu von E1 ist 0, und die übrigen Erklärwerte bleiben unverändert.

---

## Implementation Notes

- Geprüft werden nur `erloes` und `betrieb` (Formel `wert_gueltig`, Output Range). `wartezeit_kai_s` und `fracht_wartend_teu` sättigen nach GDD nicht; ob ihre Lesesichten eine Sättigung melden, klärt Story 005.
- Die Messwerte an `t_z` sind für alle Verläufe gleich (ADR-0006 §3); ein ungültiger Wert dort trifft also jeden Verlauf.

---

## Out of Scope

- Story 009: die übrigen vier Gründe.

---

## Files

- `src/systeme/nachweis/nachweis_fenster.gd`, `src/systeme/nachweis/formeln/nachweis_erklaerwert.gd`
- `src/systeme/nachweis/nachweis.gd` (Freigabe setzt den Grund, `fenster_wert_gueltig`)
- `tests/unit/nachweis/nachweis_wert_gueltig_test.gd` (neu)
- `tests/unit/nachweis/nachweis_freigabe_test.gd` (`before_test` liest den Zwischenstand gültig)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_wert_gueltig_test.gd` — must exist and pass

**Status**: [x] Created, 10 Fälle grün (AC-1: Haupt, Betrieb in Kontrolle, Zwischenstand; AC-2: `gueltig_je_erklaerwert`/`beitraege_gueltig`, gesättigtes teu)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/nachweis/story-013-formel-erklaerwert-rang.md`
- Unlocks: `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`

---

## Completion Notes

- `NachweisFenster.wert_gueltig()` prüft `zwischen` (t_z), `haupt` und alle `kontrollwerte` (t_ende) auf `Messwerte.gueltig`; `teu_gueltig` zählt nicht.
- `Nachweis._freigabe_pruefen` setzt bei ungültigem Fenster `GRUND_WERT_UNGUELTIG` und leert die Werte aller Einträge des Fensters, die noch keinen Grund haben (Grenze erreicht und Kerngründe bleiben, der erste Grund gilt). `Nachweis.fenster_wert_gueltig(t_z)` ist die Abfrage für Rest und „zusammen“ (Story 015).
- `NachweisErklaerwert.gueltig_je_erklaerwert` und `beitraege_gueltig` setzen ein ungültiges `c_teu` auf 0; die Verdrahtung in die Ergebnisrechnung folgt mit Story 015.
- Folge der Strenge: Ein Zwischenstand ohne Sichten ist ungültig (Story 008). `nachweis_freigabe_test.gd` legte ihn mit `null` an und wurde auf einen gültigen Zwischenstand umgestellt.
- Offen: `erl_ti_gueltig` (Erlös bei `t_i`) prüft diese Story nicht; `eintrag_fertigstellen` verwendet `erl_ti` ungeprüft. Gehört zu Story 015 oder einem eigenen Punkt.
- Der Rest (Zusammenspiel/Markt) hat noch keine Eintragsform; Story 015 liest `fenster_wert_gueltig`.
- Review-Nachbesserung: Die Tests lesen je Eingriff einen eigenen Kontrollverlauf (Verlaufsschlüssel = Eingriffs-ID). Neu: Betrieb in Kontrolle_2 gesättigt (AC-27 Satz 2), Betrieb an t_z gesättigt, gesättigtes teu nur in Kontrolle_1 (Haupt gültig, Fenster gültig, E1 ohne Grund), unbekanntes Fenster liefert falsch.
- AC-2 ist teilweise erfüllt: Es gibt noch keine Stelle, die c_teu, c_wz und c_wt am Eintrag berechnet (`NachweisErklaerwert.beitraege` hat in `src/` keinen Aufrufer; die Ergebnisrechnung kommt mit Story 015). `gueltig_je_erklaerwert` und `beitraege_gueltig` sind Bausteine und per Test belegt; Story 015 muss sie dort aufrufen, damit c_teu von E1 am Eintrag 0 wird. Stufe und Betrag von E1 bleiben, weil `teu_gueltig` das Fenster nicht ungültig macht (belegt).
- Auslegung (Koordinator): „Der erste Grund bleibt“ gilt weiter. Regel 12 nennt je Satz genau einen Grund, und ein Eintrag mit früherem Grund ist schon ohne Stufe und Betrag; AC-27 („alle Eingriffe“) betrifft damit die Einträge, die sonst Werte hätten. Das GDD bleibt unverändert.
- Offen (advisory): `nachweis_messung.gd` setzt `gueltig` auch bei fehlender Schiffe-Sicht oder falschem `gueltig_ab_s` auf falsch (Abweichung von der GDD-Formel); solche Fälle werden dadurch als „Wert ungültig“ geführt. Nicht geändert.
- Offen (advisory): Ein Zwischenstand mit `sichten = null` führt zu „Wert ungültig“ statt zu „Zwischenstand fehlt“.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Kontrollverläufe in den Tests nicht getrennt, Erklärwert-Baustein unverdrahtet); behoben: eigene Kontrollverläufe je Eingriff, Tests für AC-28 und AC-27 Satz 2, unbekanntes Fenster. AC-28 am Eintrag ist an Story 015 übergeben (dort vermerkt), weil die Ergebnisrechnung der Erklärwerte erst dort entsteht. Auslegung „erster Grund bleibt“ nach Regel 12 durch den Koordinator. Eigene Läufe grün: unit und integration nachweis, unit simulationskern, unit prognose.
