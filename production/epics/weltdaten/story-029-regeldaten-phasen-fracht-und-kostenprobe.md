# Story 029: Regeldaten: Phasen der Fracht-Ereignisarten und Kostenprobe-Werte

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md`; `design/gdd/ereignisse.md`
**ADR Governing Implementation**: ADR-0001 (Phasen je Ereignisart)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Zwei ältere Sprintende-Befunde: (1) Für die Fracht-Ereignisarten fehlen die Phasen in den Regeldaten; ein Start meldet 5× `ereignisphase_fehlt`. (2) Die Kostenprobe-Werte aus ereignisse/011 stehen nicht in den echten Regeldaten.

---

## Acceptance Criteria

- [ ] **AC-1** Die fünf Fracht-Ereignisarten stehen mit Kennung und Phase in `assets/data/regeldaten/regeldaten.json`, wie bei Schiffe (schiffe/016 AC-B2).
- [ ] **AC-2** Ein Start über den Startweg mit den echten Regeldaten meldet kein `ereignisphase_fehlt` (E bleibt 0).
- [ ] **AC-3** Die Kostenprobe-Werte aus ereignisse/011 stehen in den echten Regeldaten; der Test von ereignisse/011 läuft auch gegen sie grün.
- [ ] **AC-4** Smoke-Check nach `production/qa/smoke-[date].md`.

---

## Implementation Notes

- Phasenwerte aus dem Fracht-GDD bzw. ADR-0001; fehlt ein Wert dort, als GDD-Aufgabe melden statt raten.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `assets/data/regeldaten/regeldaten.json`
- `tests/integration/fracht/`

## Test Evidence

**Story Type**: Config/Data
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/weltdaten/story-027-vorlaeufiger-mvp-quelldatenbestand.md`
- Bezug (keine Kante, sonst Zyklus über die Epic-Kante `fracht/004 -> Epic weltdaten`): `production/epics/ereignisse/story-007-weltplan-und-planen.md`, `production/epics/ereignisse/story-011-kosten-je-spieltag.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
