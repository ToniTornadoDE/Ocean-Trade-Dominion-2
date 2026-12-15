# Story 026: Spielstart mit echten Systemen und echten Regeldaten

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch technical-director; übernimmt AC-2 aus host/024, sonst Zyklus host/024 -> host/025 -> host/024)

## Context

**GDD**: `design/gdd/einstieg.md`; `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0003 (Host, §2 Reihenfolge); ADR-0005 (Anmeldung, §8 `apis_verdrahten`)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

`HostStart.starten` (host/024) nimmt eine fertige Liste. Diese Story baut die Liste in Produktion: alle 9 Stellen der `Kern.SYSTEMORDNUNG` mit echten Klassen, Regeldaten-Objekte aus dem `LadeBefund` (weltdaten/030), und `Host.starten` ruft `HostStart`.

---

## Acceptance Criteria

- [ ] **AC-1** (vormals host/024 AC-2) Ein Integrationstest startet über `Host.starten` mit den echten Regeldaten und prüft: alle 9 Stellen mit Klassen aus `src/` besetzt, E bleibt 0, kein `ereignisphase_fehlt`.
- [ ] **AC-2** Die Regeldaten-Objekte der Systeme kommen nur aus dem `LadeBefund`; kein Konstruktor bekommt hartcodierte Werte.
- [ ] **AC-3** `Host.starten` ruft `HostStart` genau einmal; scheitert der Start, gilt host/024 AC-3 weiter.
- [ ] **AC-4** Kein Import aus `tests/support/` in `src/` (Scan oder Test).
- [ ] **AC-6** (vormals host/025 AC-4) Der Start mit den echten Regeldaten meldet Wirtschaft an (host/025): Fracht hält die `WirtschaftApi`, Engpass hat `wirtschaft_setzen` erhalten, E bleibt 0.
- [ ] **AC-5** Retained Screenshot des gestarteten Spiels in `production/qa/evidence/`, sobald der Start Sichtbares ändert; sonst begründet entfallen.

## Out of Scope

- Fachlogik der Hüllen identitaet, investitionen, ki; Änderungen an `design/` und `docs/`.

## Files

- `src/host/**`
- `tests/integration/host/host_spielstart_test.gd` (neu)

## Test Evidence

**Story Type**: Integration
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/host/story-025-wirtschaft-anmelden-und-verdrahten.md`, `production/epics/weltdaten/story-030-regeldaten-abschnitte-der-fachsysteme-und-ladepfad.md`, `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`, `production/epics/investitionen/story-001-modulhuelle-abschnitt-und-startzustand.md`, `production/epics/ki/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: Sprintziel „Start mit den echten Regeldaten“ (Definition of Done Sprint 19/20)
