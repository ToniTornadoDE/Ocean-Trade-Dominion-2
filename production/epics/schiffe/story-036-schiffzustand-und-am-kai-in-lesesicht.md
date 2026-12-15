# Story 036: `SchiffZustand` und `am_kai()` in die Lesesicht

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md`
**ADR Governing Implementation**: ADR-0005 §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Review Sprint 18, Empfehlung 2, und Befund engpass/022: Engpass führt `ZUSTAND_AM_KAI = 4` als Zahl, weil der Scan `SchiffZustand` verbietet. Sauber ist ein Zugang über die Lesesicht. Review NIEDRIG 5: `schiffe_lesesicht.gd:48` kopiert den ganzen Abschnitt je Aufbau.

---

## Acceptance Criteria

- [ ] **AC-1** `SchiffeLesesicht` bietet `am_kai(schiff)` und die Zustandswerte als eigene Konstanten an; fremde Systeme brauchen `SchiffZustand` nicht mehr.
- [ ] **AC-2** Werte und Prüfsumme bleiben unverändert (Golden-Run-Fixtures grün).
- [ ] **AC-3** Kosten des Aufbaus von `SchiffeLesesicht` gemessen und in den Completion Notes; ein Umbau nur bei Befund.

---

## Implementation Notes

- Liefert die Grundlage für engpass/035 und brennpunkte/019.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/schiffe/**`
- `tests/unit/schiffe/`

## Test Evidence

**Story Type**: Logic
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/schiffe/story-030-lesesicht.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
