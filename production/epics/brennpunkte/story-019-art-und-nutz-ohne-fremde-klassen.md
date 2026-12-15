# Story 019: `ART_`/`NUTZ_` ohne fremde konkrete Klassen

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md`
**ADR Governing Implementation**: ADR-0005 §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Review Sprint 18, MITTEL 2: `brennpunkt_katalog.gd` (Z. 212–222) nutzt `SchiffeSystem`, `Liniennetz` und `Engpass` für die Konstanten `ART_` und `NUTZ_`.

---

## Acceptance Criteria

- [ ] **AC-1** Brennpunkte bezieht `ART_`/`NUTZ_` nur über `*Api` oder Lesesichten (liniennetz/029, schiffe/036); der Eintrag für Brennpunkte verschwindet aus der Ausnahmeliste von simulationskern/059.
- [ ] **AC-2** Katalog-Tests (brennpunkte/009) laufen unverändert grün.

---

## Implementation Notes

- Keine über die ACs hinaus.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/brennpunkte/**`
- `tests/unit/brennpunkte/`

## Test Evidence

**Story Type**: Logic
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/liniennetz/story-029-linie-enums-in-api-und-lesesicht.md`, `production/epics/schiffe/story-036-schiffzustand-und-am-kai-in-lesesicht.md`, `production/epics/brennpunkte/story-009-katalog-und-ziel-linie.md`, `production/epics/simulationskern/story-059-architektur-scan-paragraf-8-alle-systeme.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
