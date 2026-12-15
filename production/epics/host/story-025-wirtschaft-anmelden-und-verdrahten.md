# Story 025: Wirtschaft im Host anmelden und verdrahten

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md`
**ADR Governing Implementation**: ADR-0005 §8 (`apis_verdrahten`)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Älterer Sprintende-Befund: Der Host meldet Wirtschaft nicht an. Danach muss `Fracht.apis_verdrahten` die `WirtschaftApi` wieder holen, und der Host muss `Engpass.wirtschaft_setzen` rufen.

---

## Acceptance Criteria

- [ ] **AC-1** Der Host meldet Wirtschaft an der Startstelle (host/024) an.
- [ ] **AC-2** Nach der Anmeldung holt `Fracht.apis_verdrahten` die `WirtschaftApi`; ein Test prüft, dass sie nicht null ist.
- [ ] **AC-3** Der Host ruft `Engpass.wirtschaft_setzen` mit der `WirtschaftApi`; ein Test prüft den Aufruf.
- [ ] **AC-4** Start mit den echten Regeldaten: E bleibt 0.

---

## Implementation Notes

- Hängt an `Weltdaten.betriebskosten_tag` (weltdaten/028), sonst fehlt Wirtschaft im echten Start die Methode.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/host/**`
- `tests/integration/host/`

## Test Evidence

**Story Type**: Integration
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/host/story-024-startstelle-anmelden-kern-starten-startweg.md`, `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md`, `production/epics/engpass/story-018-wert-ersatz.md`, `production/epics/fracht/story-017-wegplan-nach-laden-und-fork.md`, `production/epics/weltdaten/story-028-betriebskosten-tag-in-echten-weltdaten.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
