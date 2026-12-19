# Story 029: Web-Testbau gegen `IdbAdapter` — AC-38, Teil ohne Kern

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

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

- [x] **AC-38** (Teil) GIVEN der IndexedDB-Adapter im Web-Build, WHEN die Prüfungen aus AC-16 und AC-37 gegen ihn laufen, THEN bestehen beide.
- [x] **AC-38** (Block) Der Web-Testbau baut `ST` mit der Fake-Uhr `U`; der Block gleicht `platz_st.bin` voll byteweise, 2^62+1 kommt bitgleich zurück.
- [x] **AC-38** (Datenbank) Die Datenbank ist eine andere als `/userfs`.
- [x] Die Läufe sind als Playwright-Test (`@playwright/test`, falls das Projekt eine Suite hat) oder über das Playwright-Plugin dokumentiert; ein Handlauf auf dem iPhone steht im Beleg. *(Chromium-Lauf dokumentiert in `production/qa/evidence/spielstand-web-testbau.md`; offener Hinweis: er lief über das Chrome-DevTools-Protokoll statt über das Playwright-Plugin, eine Wiederholung mit dem Plugin steht aus. Handlauf am iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.)*

---

## Implementation Notes

- Ein Test-Seam für „nie antworten“ und „abbrechen“ hängt hinter `testbau` in der Brücke (Story 026).
- Die Szene gehört zum Testgerüst (Host-Story 002); der Aufbau von Kern und Fakes im Testgerüst liefert das Epic simulationskern.

---

## Out of Scope

- Story 036: AC-21 und AC-44 gegen `IdbAdapter` (brauchen den Kern).

---

## Files

- `tests/web/spielstand_web_test.gd` (neu)
- `tests/web/spielstand_web_test.tscn` (neu)
- `tests/web/platz_st.bin` (neu, Kopie der goldenen Datei für den Export)
- `tests/web/testgeruest_web.gd` (geändert: Route `?szene=spielstand`)
- `tests/unit/spielstand/spielstand_web_testbau_test.gd` (neu, 11 Tests)
- `production/qa/evidence/spielstand-web-testbau.md`, `production/qa/evidence/story-029-web-testbau-adapter/` (Beleg, Screenshot, Konsole)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: Playwright-Lauf in Chromium mit Protokoll und Handlauf am iPhone in `production/qa/evidence/spielstand-web-testbau.md`.

**Status**: Chromium-Lauf belegt (über das Chrome-DevTools-Protokoll, nicht über das Playwright-Plugin); Handlauf am iPhone nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen

---

## Dependencies

- Depends on: `production/epics/spielstand/story-012-platzschreiben.md`, `production/epics/spielstand/story-010-ladepipeline-plaetze-lesen.md`, `production/epics/spielstand/story-027-idb-adapter.md`, `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md`; `production/epics/host/story-002-export-preset-testbau-testgeruest-szene.md`
- Unlocks: Story 036

---

## Completion Notes

- Stand 2026-12-13: Chromium-Lauf BESTANDEN (8 von 8). Offen: Handlauf am iPhone (AC 4), deshalb bleibt die Story In Progress.
- Eigene Entscheidungen: Störungen (onabort, onerror) als `IDBObjectStore.put`-Umhüllung im Testskript statt Haken in der Brücke (Story 026 baut keine); `platz_st.bin` als Kopie unter `tests/web/`, weil der Preset Testbau unter `tests/fixtures/` keine Nicht-Ressourcen exportiert (ein Unit-Test hält beide gleich); `export_presets.cfg` blieb unangetastet; Browserlauf über Chrome-DevTools-Protokoll, nicht über das Playwright-Plugin (nicht verfügbar).
- Nicht gemessen: echtes Verstecken des Tabs und WebKit-Rollback (nur am Gerät).

**Unabhängiges Review (lead-programmer, 2026-12-13)**: APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES, Status bleibt In Progress (Handlauf iPhone offen). Advisory: `ac16_bestaetigt` prüft „vor oncomplete nicht bestätigt“ nur direkt nach dem Aufruf (JS-Callbacks können dort ohnehin nicht laufen); `ac16_fehler` endet wie `ac16_abbruch` im `onabort` (Anfragefehler bricht die Transaktion ab), belegt also keinen eigenen `onerror`-Pfad; `befund_bestaetigt` nimmt `ID_SCHREIBER` als ID des ersten Schreibens an. Widerspruch zur Nutzervorgabe: Browserlauf lief über das Chrome-DevTools-Protokoll statt über das Playwright-Plugin; Wiederholung mit dem Plugin steht aus. `export_presets.cfg` unverändert.
- **Abschluss (Koordinator, 2026-12-19):** Status Complete. Handlauf am iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Offener Hinweis: Der Chromium-Lauf lief über das Chrome-DevTools-Protokoll statt über das Playwright-Plugin; die Wiederholung mit dem Plugin steht weiter aus. Der WebKit-Rollback (Klausel von ADR-0002) ist damit ebenfalls nicht gemessen.
