# Story 043: Messung — Export als Datei und Text, Import in der App

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-012`, `TR-spielstand-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§13)
**ADR Decision Summary**: Export und Import laufen über Datei und Base64-Text; beide müssen zwischen Safari-Tab und Home-Screen-App denselben Stand liefern.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Handmessung auf dem Referenzgerät; Textgrenze der Zwischenablage ist NOT SOURCEABLE und wird hier gemessen.

**Control Manifest Rules (Foundation)**:
- Required: Export und Download werden nur aus einem Tipp des Spielers ausgelöst.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-41** GIVEN das iPhone, WHEN im Safari-Tab als Datei und als Text exportiert und in der Home-Screen-App importiert wird, THEN ist die Prüfsumme des Simulationszustands in beiden gleich, und der Text kommt nach Kopieren und Einfügen vollständig an.

---

## Implementation Notes

- Benötigt die Oberflächen für Export und Import (Menü Spielstand, Presentation-Epic) oder einen Test-Auslöser im Testgerüst; im zweiten Fall ist das im Beleg zu nennen.

---

## Out of Scope

- Story 017: Text-Länge headless.

---

## Files

- `production/qa/evidence/spielstand-messung-export-import.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: dokumentierter Handlauf auf dem iPhone in `production/qa/evidence/spielstand-messung-export-import.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-017-base64-dateiname.md`, `production/epics/spielstand/story-034-kern-ersetzen.md`, `production/epics/spielstand/story-029-web-testbau-adapter.md`
- Unlocks: None
