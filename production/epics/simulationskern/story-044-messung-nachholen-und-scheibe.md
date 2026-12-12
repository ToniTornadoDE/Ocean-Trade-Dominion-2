# Story 044: Messung Nachholen und Scheibenzeit am Referenzgerät

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h Aufbau; die Messung am iPhone ist Handzeit)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Acceptance Criteria, Messung im Spike)
**Requirement**: `TR-kern-008`, `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story misst am Prüfpunkt A mit dem echten Kern: 48 Stunden Nachholen auf dem iPhone 18 Pro (reine Rechenzeit unter `nachhol_budget_us`, Nachholtempo über 1) und die Scheibenzeit (erste Prognose-Anzeige unter `prognose_erstanzeige_us`, jede Scheibe höchstens `scheiben_budget_us` + `c_max_us`). Die Messung liefert Zahlen für die Revisionsklausel „Messung an Prüfpunkt A“ von ADR-0001.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§7 Sonden, §8 Messungen: nur verweisen); ADR-0001 Revisionsklausel
**ADR Decision Summary**: Sonden laufen nur im Messbau und ändern keinen Zustand. Werte unter 10 ms im Safari-Tab gelten als „nicht gemessen“; Headless-Zeiten sind nur Regressionshinweise. Die Messliste `production/estimates/pruefpunkt-a-messliste.md` ändert das Testgerüst nie.
**ADR Version**: 2026-12-07 (ADR-0008), 2026-12-11 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Messbau-Preset mit Feature-Tag `messbau`; Sonden lesen `KernEinstellungen.messbau`. Safari löst nur 1 ms auf. Keine Messung einzelner Scheiben unter 10 ms berichten.

**Control Manifest Rules (this layer)**:
- Required: Sonden laufen nur im Messbau; `testbau` und `messbau` nie zugleich
- Forbidden: einzelne Scheiben unter 10 ms als Messwert berichten
- Guardrail: Kern, Nachholen 48 h gemessen 414 ms (Spike 2, künstliche Ereignisse); mit echten Fachsystemen erneut zu messen

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-51** GIVEN das Referenzgerät und die `SZ`-Dichte, WHEN 48 Stunden nachgeholt werden, THEN liegt die reine Rechenzeit unter `nachhol_budget_us`, und das Nachholtempo liegt über 1. *(Spike 2: JA mit künstlichen Ereignissen, 414 ms, Nachholtempo 212 285-fach.)*
- [ ] **AC-52** GIVEN das Referenzgerät, WHEN eine Prognose startet beziehungsweise eine Scheibe läuft, THEN liegt die erste Anzeige unter `prognose_erstanzeige_us` beziehungsweise die Scheibe bei höchstens `scheiben_budget_us` + `c_max_us`. *(Spike 2: JA mit künstlichen Ereignissen, erste Anzeige 7 ms, längste Scheibe 9 ms, 0 von 149 Scheiben darüber; beide Zeiten unter der Messschwelle.)*

---

## Implementation Notes

- **Offener Punkt:** Für die Revisionsklausel fehlen in `production/estimates/pruefpunkt-a-messliste.md` feste Grenzwerte (Gate-Check 2026-12-12, Bedenken 4). Die Story misst und protokolliert; ob eine Messung die ADR erneut öffnet, kann sie erst entscheiden, wenn die Grenzwerte feststehen. Das ist eine Entscheidungslücke, kein ADR-Block.
- Die Zeitbox der Messliste gilt (höchstens 2,5 h Bau an A: D5-Rechenzeit, Dauerlast, Prognose-Laufzeit).
- Ergebnisse gehen als Messprotokoll in `production/qa/evidence/`.

---

## Out of Scope

- Story 045: Journal und Kontrollverlauf-Bauart
- Host-Epic: Sonden-Steuerung (`MessbauSteuerung`)

---

## Files

- `tests/integration/simulationskern/simulationskern_messung_nachholen_test.gd` (headless-Regressionshinweis)
- `production/qa/evidence/simulationskern-messung-nachholen.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_messung_nachholen_test.gd` OR playtest doc (Messprotokoll am iPhone)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-040-nachweis-vorlauf-und-fensterende.md`, `story-043-golden-run.md`; fachlich `production/epics/host/EPIC.md` (Messbau)
- Unlocks: `story-045-messung-journal-und-kontrollbauart.md`
