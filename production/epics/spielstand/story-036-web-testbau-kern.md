# Story 036: Web-Testbau mit Kern — AC-21 und AC-44 gegen `IdbAdapter`

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-006`, `TR-spielstand-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Validation Criteria); ADR-0008 §6
**ADR Decision Summary**: Die Prüfungen aus AC-16, AC-21, AC-37 und AC-44 laufen im Web-Testbau gegen den IndexedDB-Adapter, in Chromium über Playwright und von Hand auf dem iPhone.
**ADR Version**: 2026-12-12 (ADR-0008: 2026-12-07)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Benötigt den echten Kern im Testgerüst mit `KernEinstellungen.testbau = true`.

**Control Manifest Rules (Foundation)**:
- Required: Web-Testbauten laufen im Preset `testbau`; Safari am iPhone nicht über Playwright-WebKit.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-38, Rest):*

- [ ] **AC-38** (Rest) GIVEN der IndexedDB-Adapter im Web-Build, WHEN die Prüfungen aus AC-21 und AC-44 gegen ihn laufen, THEN bestehen beide in Chromium und von Hand auf dem iPhone.

---

## Implementation Notes

- Zwei Tabs in Chromium über das Playwright-Plugin; „nie antworten“ über den Test-Haken der Brücke (Story 026).

---

## Out of Scope

- Story 029: AC-16 und AC-37 gegen `IdbAdapter`.

---

## Files

- `tests/web/spielstand_web_kern_test.gd`
- `production/qa/evidence/spielstand-web-testbau-kern.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Playwright-Lauf in Chromium und Handlauf am iPhone in `production/qa/evidence/spielstand-web-testbau-kern.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-029-web-testbau-adapter.md`, `production/epics/spielstand/story-033-kern-journal-log.md`, `production/epics/spielstand/story-035-kern-waechter-zwei-instanzen.md`
- Unlocks: None
