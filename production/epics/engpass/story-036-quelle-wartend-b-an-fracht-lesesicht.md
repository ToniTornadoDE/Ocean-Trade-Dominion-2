# Story 036: `EngpassPaarSicht.Quelle.wartend_b` an `Fracht.lesesicht` anbinden

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md`
**ADR Governing Implementation**: ADR-0005 §3 und §7

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund engpass/029: `EngpassPaarSicht.Quelle.wartend_b` ist nicht an die Lesesicht von Fracht angebunden (Engpass-Story 019). Review Sprint 18, Empfehlung 1: nach simulationskern/057.

---

## Acceptance Criteria

- [ ] **AC-1** Im echten Kern liest Engpass `wartend_b` über das `LesesichtRegister` aus der Fracht-Lesesicht, nicht aus einem Double.
- [ ] **AC-2** Integrationstest durch den echten Kern ohne eingespeistes Register: wartende Ladung in B ändert die Paarsicht.
- [ ] **AC-3** Fehlt die Lesesicht, meldet Engpass einen benannten Fehler; E steigt um 1.

---

## Implementation Notes

- Keine über die ACs hinaus.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/engpass/**`
- `tests/integration/engpass/`

## Test Evidence

**Story Type**: Integration
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/simulationskern/story-057-lesesicht-register-befuellen.md`, `production/epics/engpass/story-029-integration-bremse-und-rueckgabe.md`, `production/epics/engpass/story-019-lesesicht-paar-und-lage.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
