# Story 020: Adapter für `BrennpunkteQuellen` und `BrennpunktKatalogSichten` auf echte Lesesichten

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md`
**ADR Governing Implementation**: ADR-0005 §3 und §8

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund brennpunkte/006–009: Die Ports `BrennpunkteQuellen` und `BrennpunktKatalogSichten` sind nur mit Doubles belegt. Review Sprint 18, Empfehlung 1: Adapter nach simulationskern/057.

---

## Acceptance Criteria

- [ ] **AC-1** Je Port ein Adapter, der aus dem `LesesichtRegister` des Verlaufs liest; im Fork aus dem Register des Forks.
- [ ] **AC-2** Integrationstest durch den echten Kern ohne eingespeistes Register: ein Engpass im Szenario erscheint als Befund in der Brennpunkte-Lesesicht.
- [ ] **AC-3** Die Unit-Tests mit Doubles bleiben grün.

---

## Implementation Notes

- Keine über die ACs hinaus.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/brennpunkte/**`
- `tests/integration/brennpunkte/`

## Test Evidence

**Story Type**: Integration
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/simulationskern/story-057-lesesicht-register-befuellen.md`, `production/epics/brennpunkte/story-009-katalog-und-ziel-linie.md`, `production/epics/brennpunkte/story-019-art-und-nutz-ohne-fremde-klassen.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
