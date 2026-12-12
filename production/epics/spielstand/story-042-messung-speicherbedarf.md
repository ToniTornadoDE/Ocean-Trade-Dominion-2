# Story 042: Messung — Speicherbedarf mit `navigator.storage.estimate`

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Performance Implications)
**ADR Decision Summary**: Der Speicherbedarf wird über `navigator.storage.estimate` vor und nach dem Anlegen einer Welt und nach N Journal-Einträgen gemessen.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Messung auf dem Referenzgerät.

**Control Manifest Rules (Foundation)**:
- Required: Eine Story, die eine offene Messung trägt, misst sie über ihre Abnahmekriterien.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-43** GIVEN `navigator.storage.estimate` vor und nach dem Anlegen einer Welt sowie nach N Journal-Einträgen, WHEN gemessen wird, THEN sind `o_idb`, `o_eintrag` und `klein_bytes` dokumentiert, und `speicher_bytes` ist gegen den gemessenen Zuwachs geprüft.

---

## Implementation Notes

- Nutzt `speicher_schaetzung()` aus Story 028; das GDD nennt N nicht, `/dev-story` legt es im Protokoll fest.

---

## Out of Scope

- Story 040: Schreibdauer.

---

## Files

- `tests/web/messung_speicherbedarf.gd`
- `production/qa/evidence/spielstand-messung-speicherbedarf.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Messprotokoll vom iPhone in `production/qa/evidence/spielstand-messung-speicherbedarf.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-028-tab-app-erkennung.md`, `production/epics/spielstand/story-031-kern-neue-welt.md`, `production/epics/spielstand/story-033-kern-journal-log.md`
- Unlocks: None
