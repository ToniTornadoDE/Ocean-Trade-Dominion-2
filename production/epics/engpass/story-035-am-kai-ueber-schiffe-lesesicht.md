# Story 035: Am Kai über `SchiffeLesesicht.am_kai()` statt Zahl 4

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md`
**ADR Governing Implementation**: ADR-0005 §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund engpass/022: `ZUSTAND_AM_KAI = 4` steht als Zahl in Engpass. Bricht still, wenn Schiffe die Zustände neu ordnet.

---

## Acceptance Criteria

- [ ] **AC-1** Engpass fragt „Schiff am Kai“ über `SchiffeLesesicht.am_kai()`; die Konstante 4 entfällt.
- [ ] **AC-2** Der Scan von Engpass (engpass/024) und simulationskern/059 bleiben grün; die Ausnahme für Engpass entfällt.
- [ ] **AC-3** engpass/022-Tests laufen unverändert grün.

---

## Implementation Notes

- Keine über die ACs hinaus.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/engpass/**`
- `tests/unit/engpass/`

## Test Evidence

**Story Type**: Logic
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/schiffe/story-036-schiffzustand-und-am-kai-in-lesesicht.md`, `production/epics/engpass/story-022-invariante-belegt.md`, `production/epics/simulationskern/story-059-architektur-scan-paragraf-8-alle-systeme.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
