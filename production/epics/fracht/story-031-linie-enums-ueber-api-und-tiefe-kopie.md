# Story 031: Fracht ohne fremde Klassen, tiefe Kopie in der Lesesicht, Zählung E

> **Epic**: Fracht und Nachfrage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md`
**ADR Governing Implementation**: ADR-0005 §3 und §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Review Sprint 18: MITTEL 2 (Linie-Enums in `wegplan_cache.gd:66`, `fracht.gd:701`, `704`), NIEDRIG 3 (`fracht_lesesicht.gd:49` kopiert `plaene` flach, §3 verlangt tief), NIEDRIG 4 (Doc in `fracht.gd:716` sagt „zählt in F“, der Code zählt E).

---

## Acceptance Criteria

- [ ] **AC-1** Fracht nutzt die Linie-Enums nur über liniennetz/029; der Eintrag für Fracht verschwindet aus der Ausnahmeliste von simulationskern/059.
- [ ] **AC-2** Test: Eine `FrachtLesesicht` bleibt unverändert, nachdem der Wegplan neu gerechnet wurde (oder `plaene` wird tief kopiert).
- [ ] **AC-3** Doc-Kommentar in `fracht.gd` (heute Z. 716) nennt E. Der GDD-Teil ist Aufgabe S19-A3.

---

## Implementation Notes

- Keine über die ACs hinaus.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/fracht/**`
- `tests/unit/fracht/`

## Test Evidence

**Story Type**: Logic
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/liniennetz/story-029-linie-enums-in-api-und-lesesicht.md`, `production/epics/fracht/story-024-statische-pruefung-ganzzahl-und-ordnung.md`, `production/epics/simulationskern/story-059-architektur-scan-paragraf-8-alle-systeme.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
