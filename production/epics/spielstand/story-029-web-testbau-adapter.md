# Story 029: Web-Testbau gegen `IdbAdapter` — AC-38, Teil ohne Kern

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001`, `TR-spielstand-003`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Validation Criteria); ADR-0008 §6 (Testbau)
**ADR Decision Summary**: Im Web-Testbau laufen die Prüfungen AC-16, AC-21, AC-37 und AC-44 gegen den IndexedDB-Adapter; der Testbau baut `ST` über einen Test-Seam mit der Fake-Uhr `U`, und der Block gleicht `platz_st.bin` byteweise.
**ADR Version**: 2026-12-12 (ADR-0008: 2026-12-07)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Chromium über das Playwright-Plugin (`playwright@claude-plugins-official`); Safari am iPhone als Handprüfung.

**Control Manifest Rules (Foundation)**:
- Required: Web-Testbauten laufen im Preset `testbau`; Seams hängen an `KernEinstellungen.testbau`.
- Required: Die Datenbank ist eine andere als `/userfs`.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-38; die Prüfungen AC-21 und AC-44 gegen `IdbAdapter` folgen in Story 036):*

- [ ] **AC-38** (Teil) GIVEN der IndexedDB-Adapter im Web-Build, WHEN die Prüfungen aus AC-16 und AC-37 gegen ihn laufen, THEN bestehen beide.
- [ ] **AC-38** (Block) Der Web-Testbau baut `ST` mit der Fake-Uhr `U`; der Block gleicht `platz_st.bin` voll byteweise, 2^62+1 kommt bitgleich zurück.
- [ ] **AC-38** (Datenbank) Die Datenbank ist eine andere als `/userfs`.
- [ ] Die Läufe sind als Playwright-Test (`@playwright/test`, falls das Projekt eine Suite hat) oder über das Playwright-Plugin dokumentiert; ein Handlauf auf dem iPhone steht im Beleg.

---

## Implementation Notes

- Ein Test-Seam für „nie antworten“ und „abbrechen“ hängt hinter `testbau` in der Brücke (Story 026).
- Die Szene gehört zum Testgerüst (Host-Story 002); der Aufbau von Kern und Fakes im Testgerüst liefert das Epic simulationskern.

---

## Out of Scope

- Story 036: AC-21 und AC-44 gegen `IdbAdapter` (brauchen den Kern).

---

## Files

- `tests/web/testgeruest_web.gd`
- `tests/web/spielstand_web_test.gd`
- `production/qa/evidence/spielstand-web-testbau.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Playwright-Lauf in Chromium mit Protokoll und Handlauf am iPhone in `production/qa/evidence/spielstand-web-testbau.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-012-platzschreiben.md`, `production/epics/spielstand/story-010-ladepipeline-plaetze-lesen.md`, `production/epics/spielstand/story-027-idb-adapter.md`, `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md`; `production/epics/host/story-002-export-preset-testbau-testgeruest-szene.md`
- Unlocks: Story 036
