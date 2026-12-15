# Story 061: Gründung und Fork erfassen den ersten Fehlertyp

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0005 (FehlerPort); simulationskern/046

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Älterer Sprintende-Befund: Beim Start hält der Kern den ersten Fehlertyp fest, bei `welt_gruenden` und im `KernFork` nicht.

---

## Acceptance Criteria

- [ ] **AC-1** `welt_gruenden` hält den ersten Fehlertyp fest, der während der Gründung gemeldet wird, genauso wie der Start.
- [ ] **AC-2** Der `KernFork` hält seinen ersten Fehlertyp getrennt vom Hauptverlauf fest.
- [ ] **AC-3** Je ein Testfall für Gründung und Fork; der Starttest bleibt unverändert grün.

---

## Implementation Notes

- Kann das doppelte Test-Setup mit dem Helfer unter `tests/support/` (Aufgabe S19-A8) zusammenlegen.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/kern/**`
- `tests/unit/simulationskern/`

## Test Evidence

**Story Type**: Logic
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/simulationskern/story-056-folgeplan-und-stammobjekt-bei-gruendung.md`, `production/epics/simulationskern/story-046-kern-fehler-melden.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
