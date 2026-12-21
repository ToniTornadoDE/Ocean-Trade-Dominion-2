# Story 006: Status 3 bei Kauf im Fenster

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt test-first, Commit 379cb647)

## Context

**GDD**: `design/gdd/test-messung.md` (Regel 7, Status 3; Entscheidung des Nutzers 2026-11-22, Cross-Review S3-b)
**Requirement**: `TR-messung-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§4); ADR-0005 §7 (Nachtrag 2026-12-15)
**ADR Decision Summary**: Käufe nach `t_i` liest die Test-Messung über `LesesichtPort.log_lesen(ab_index, max_n)`; sie liefert Kopien der Log-Einträge mit Spielzeit. Lesen, nie Schreiben.
**ADR Version**: ADR-0007 2026-12-11; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff-API; `log_lesen` liefert Kopien, nie das Log selbst halten.

**Control Manifest Rules (this layer)**:
- Required: Die Test-Messung liest Käufe über `LesesichtPort.log_lesen(ab_index, max_n)` und sendet nichts (Presentation, ADR-0007 §4).
- Forbidden: Darstellung und Test-Messung senden nie über `KommandoPort`.

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-28** (Regel 7, Cross-Review S3-b) GIVEN ein Fenster mit E1 `takt_setzen` bei `t_i` = T, einem `kai_kaufen` bei T + 600 und E2 `grundsatz_setzen` bei T + 1 200, beide mit vollständigem Abschluss, WHEN das Fenster Bereit wird, THEN hat E1 Status 3 mit `sp`, `se`, `vergleich` und `abstand` wie der Nachweis, E2 Status 0, der Kauf Status 1, und `trefferquote_pm` zählt nur E2. Ein `schiff_kaufen` bei T − 60 ändert nichts.

---

## Implementation Notes

*Derived from ADR-0007 §4:*

- Kaufarten: `schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`, `linie_aufloesen`; nur angenommene Spielerkäufe im selben Nachweis-Fenster nach `t_i` des Eingriffs.
- Lesen in Blöcken über `log_lesen(ab_index, max_n)` ab dem Log-Index des Eingriffs; das Budget aus TR-messung-008 (Story 014) im Blick behalten, keine ganze Log-Kopie.
- Der Teil „`trefferquote_pm` zählt nur E2“ wird im Werkzeug ausgewertet (Story 013); hier genügt, dass E1 Status 3 trägt.

---

## Out of Scope

- Story 013: Auswertung der Trefferquote.

---

## Files

- `src/systeme/messung/messung_eingriffe.gd`
- `tests/unit/messung/messung_status_kauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/messung/messung_status_kauf_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/messung/story-005-eingriffssaetze-bei-bereit.md`
- Unlocks: `production/epics/messung/story-013-auswertung-trefferquote-und-runden.md`

## Completion Notes (2026-12-22)

- Log nur über `log_lesen`: Startindex per Verdopplung und Halbierung über die Spielzeit, danach Blöcke zu 64 Einträgen.
- Kauf zählt bei gleichem Besitzer, nach dem Eingriff in Log-Reihenfolge und vor dem Fensterende.
- Tests: `tests/unit/messung/messung_status_kauf_test.gd` 7 Fälle grün.
