# Story 037: Band „Probe im Browser“ und `persist()` — Tab und App

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§1); die Darstellung folgt ADR-0007 (Lesesicht des Spielstands)
**ADR Decision Summary**: Im Tab steht das Band „Probe im Browser“ dauerhaft, in der App fehlt es; ein Tipp auf das Band öffnet das Menü Spielstand. `persist()` läuft in der App bis true.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Build; Chromium mit und ohne Emulation von `display-mode: standalone` über das Playwright-Plugin `playwright@claude-plugins-official`, nicht den eingebauten Browser.

**Control Manifest Rules (Foundation)**:
- Required: Die Darstellung nutzt nie den Spielstand-Adapter oder `JavaScriptBridge` direkt; sie liest die Lesesicht des Spielstands.
- Required: UI-Stories haben gespeicherte Screenshots in `production/qa/evidence/`.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-39** GIVEN Chromium ohne beziehungsweise mit Emulation von `display-mode: standalone`, WHEN gestartet wird, THEN steht ohne Emulation das Band „Probe im Browser“, mit Emulation fehlt es, und `persist()` wird aufgerufen. Auf dem iPhone wird dasselbe im Safari-Tab und in der App von Hand geprüft. Je Fall liegt ein Screenshot in `production/qa/evidence/`.

---

## Implementation Notes

- Ort und Aktion nach UX-Spec `design/ux/spielstand.md` (SP-1) und GDD UI Requirements, Tabelle Meldungen: Hinweisband oben, dauerhaft, Tipp öffnet das Menü Spielstand.
- Die Oberfläche (Bänder, Menü) gehört dem Presentation-Epic; diese Story liefert die Lesesicht des Spielstands und den Beleg. Ohne Presentation-Epic läuft der Beleg über das Testgerüst.

---

## Out of Scope

- Story 038, 039: weitere Meldungen.
- Das Menü Spielstand (UX SP-2 bis SP-17), siehe Abschlussbericht.

---

## Files

- `src/spielstand/spielstand_lesesicht.gd`
- `tests/web/spielstand_band_test.gd`
- `production/qa/evidence/spielstand-band-tab.png`
- `production/qa/evidence/spielstand-band-app.png`
- `production/qa/evidence/spielstand-band-iphone.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: je ein gespeicherter Screenshot für Tab und App (Chromium) und iPhone-Handprüfung in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-028-tab-app-erkennung.md`, `production/epics/spielstand/story-029-web-testbau-adapter.md`; Epic Presentation: Hinweisband (noch keine Story)
- Unlocks: Story 038, 039
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante bleibt stehen. Grund: Das Hinweisband gehört in ein Presentation-Epic, das noch keine Stories hat.
