# Story 021: Gleichheit und Belege der Führung

> **Epic**: Einstieg
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt, Belege eingetragen)

## Context

**GDD**: `design/gdd/einstieg.md` (AC-22, AC-23, AC-24)
**UX**: `design/ux/einstieg.md` (EI-UX-AC-20, -21)
**Requirement**: `TR-einstieg-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Zum Schluss belegt das Epic, dass die Führung die Simulation nicht verändert und alle Bildschirme stimmen.

**ADR Governing Implementation**: ADR-0008 (Golden-Run, gdUnit4); ADR-0005 §7 (Einstieg ist Nicht-Sender)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1 Gleiche Simulation (GDD AC-22).** Zwei Läufe derselben Welt über 48 Spielstunden, einer mit Teil 1, Teil 2 und Wiederholen, haben gleiche Prüfsumme und gleiches Kommando-Log.
- [ ] **AC-2 Bilder (GDD AC-23, EI-UX-AC-21).** Alle dort genannten Bilder liegen in `production/qa/evidence/`, im Tab und in der App, und sind auf dem iPhone von Hand bestätigt.
- [ ] **AC-3 Playtest (GDD AC-24).** Der Playtest mit fünf Personen ist durchgeführt und als Bericht abgelegt.

---

## Implementation Notes

- AC-2 und AC-3 brauchen den Nutzer: iPhone und Testpersonen.

---

## Out of Scope

- Änderungen aus dem Playtest (eigene Stories)

---

## Files

- `tests/integration/einstieg/`, `production/qa/evidence/`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/einstieg/einstieg_gleichheit_test.gd` — must exist and pass
- Bilder und Playtest-Bericht

**Status**: AC-1: `tests/integration/host/host_fuehrung_gleichheit_test.gd`, grün. AC-2: Bilder aus Chrome liegen vor (`production/qa/evidence/einstieg-014-evidence.md`), die Bestätigung auf dem iPhone fehlt. AC-3: Playtest fehlt.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-019-teil-2-prognose.md`, `production/epics/einstieg/story-020-einstieg-wiederholen.md`
