# Story 022: Planungsformeln der Klasse B

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Formeln, Klasse B: Planungsformeln)
**Requirement**: `TR-kern-008`, `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Klasse-B-Formeln planen Rechenzeit und Speicher: `scheiben_budget`, `scheiben_anzahl`, `q_ns`, `nachhol_rechenzeit`, `ereignis_puffer`, `nachhol_wandzeit`, `nachhol_tempo`, `kontroll_rechenzeit`, `prognose_rechenzeit`. Ihre Ergebnisse dürfen den Zustand nie beeinflussen. Diese Story baut die reinen Funktionen.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3)
**ADR Decision Summary**: Alle `*_us`-Budgets sind Wanduhr-Mikrosekunden des Hauptthreads, gemessen über `ScheibenPort.messen_us()`; die Planung ist Klasse B und hat keinen Einfluss auf die Prüfsumme.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Rein ganzzahlig mit `rund_div` und `fest_mul` aus Story 002; keine Fließkommaformel, auch nicht für Planung. Kein `Dictionary`-Durchlauf.

**Control Manifest Rules (this layer)**:
- Required: Klasse-B-Ergebnisse beeinflussen nie den Zustand
- Required: Benannte Schwellen kommen aus der Klasse-B-Datei, nie als Konstante im Test
- Guardrail: Kern, Nachholen 48 h gemessen 414 ms; die gültige Zahl liefert Prüfpunkt A

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-27** GIVEN die Eingaben aus der Fixture, WHEN die Planungsformeln rechnen, THEN gilt: `scheiben_budget` 8667, bei `render_us` = 30000 `budget_min_us`; `scheiben_anzahl` 0 bei Abwesenheit 0, 1 bei Rechenzeit 0, 231 bei 1999987/8667; `q_ns` 11566 bei 2880/347, 10^9 am Deckel; `nachhol_rechenzeit` 1999987; `ereignis_puffer` 0 beim Überspringen, 5760 bei 48 Stunden, `puffer_max` bei 90 Tagen.
- [ ] **AC-28** GIVEN die Eingaben aus der Fixture, WHEN das Planungsmodell rechnet, THEN ist `nachhol_wandzeit` 3850077, `nachhol_tempo` 44929, `kontroll_rechenzeit` 8039948 bei k = 3 und 0 bei k = 0, `prognose_rechenzeit` 93332.

---

## Implementation Notes

- Lies die Formeln in „Klasse B: Planungsformeln, nicht im Zustand“ (GDD Zeilen 246 bis 385) und halte jede Eingabe der Beispiele als Fixture fest; die erwarteten Werte stehen oben.
- Das Budget des Hosts (`HostScheiben.budget_us()`) rechnet dieselbe Formel mit Bildkosten; der Host-Epic nutzt diese Funktionen und baut sie nicht neu.
- `budget_min_us`, `budget_max_us`, `reserve_us`, `puffer_max` kommen aus Klasse B.

---

## Out of Scope

- Story 023: Scheiben im Lauf
- Host-Epic: Überzugsregel und Medianbildung

---

## Files

- `src/kern/planung.gd`
- `tests/fixtures/simulationskern/planung_eingaben.json`
- `tests/unit/simulationskern/simulationskern_planungsformeln_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_planungsformeln_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-002-festkomma-arithmetik.md`, `story-005-ports-uhr-scheibe-speicher.md`
- Unlocks: `story-023-nachholen-in-scheiben.md`, `story-035-kontingente-ergebnis-und-rest.md`
