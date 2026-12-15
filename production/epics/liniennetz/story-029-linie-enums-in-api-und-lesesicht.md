# Story 029: Linie-Enums in `LiniennetzApi` bzw. Lesesicht

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md`
**ADR Governing Implementation**: ADR-0005 §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Review Sprint 18, Empfehlung 2: `Linie.Status` und `Linie.Richtung` werden von Fracht und Brennpunkte direkt aus der Klasse `Linie` gelesen.

---

## Acceptance Criteria

- [ ] **AC-1** `Linie.Status` und `Linie.Richtung` sind über `LiniennetzApi` oder die Liniennetz-Lesesicht erreichbar; die Werte bleiben gleich.
- [ ] **AC-2** Der Liniennetz-Scan (liniennetz/027) bleibt grün; Prüfsummen unverändert.

---

## Implementation Notes

- Nur Bereitstellen. Die Nutzer stellen in fracht/031 und brennpunkte/019 um.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/liniennetz/**`
- `tests/unit/liniennetz/`

## Test Evidence

**Story Type**: Logic
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/liniennetz/story-027-architektur-scan.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
