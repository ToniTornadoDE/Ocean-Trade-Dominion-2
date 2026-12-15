# Story 028: `Weltdaten.betriebskosten_tag(klasse)` in den echten Weltdaten

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/weltdaten.md`; `design/gdd/wirtschaft-und-abrechnung.md`
**ADR Governing Implementation**: ADR der Weltdaten (Lader, Ganzzahlen)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund wirtschaft/014: `Weltdaten.betriebskosten_tag(klasse)` gibt es nur im Fixture W1. Die echten Weltdaten brauchen die Methode.

---

## Acceptance Criteria

- [ ] **AC-1** `Weltdaten.betriebskosten_tag(klasse)` liefert den Ganzzahlwert aus den Regeldaten für jede Schiffsklasse.
- [ ] **AC-2** Eine unbekannte Klasse liefert einen benannten Fehler über den Fehlerweg des Laders, keinen stillen Standardwert.
- [ ] **AC-3** Test mit den echten Regeldaten: Werte gleich denen, die wirtschaft/014 aus dem Fixture W1 erwartet, oder Abweichung in den Completion Notes begründet.

---

## Implementation Notes

- Keine Änderung an den Regeldaten-Werten ohne Quelle; fehlt ein Wert, game-designer fragen.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/weltdaten/**`
- `tests/unit/weltdaten/`

## Test Evidence

**Story Type**: Logic
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/weltdaten/story-027-vorlaeufiger-mvp-quelldatenbestand.md`
- Bezug (keine Kante, sonst Zyklus über die Epic-Kante `fracht/004 -> Epic weltdaten`): `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
