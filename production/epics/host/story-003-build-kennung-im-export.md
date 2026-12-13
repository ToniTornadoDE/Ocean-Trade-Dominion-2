# Story 003: Versionskennung im Export setzen

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/test-messung.md`
**Requirement**: `TR-messung-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform (nur teilweise)
**ADR Decision Summary**: ADR-0003 benennt die Build-Kennung als Host-Eingang (weiter in ADR-0008). **Wie der Export sie setzt, regelt keine ADR**; die geplante ADR „Build und Auslieferung“ (`architecture.md`, „Später“) nennt sie nicht. Diese Story füllt die Lücke mit dem einfachsten Weg und hält ihn schriftlich für diese ADR fest.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Welche Projekt- oder Export-Option die Kennung trägt und ob sie im Web-Build zur Laufzeit lesbar ist, ist zu prüfen (`docs/engine-reference/godot/modules/web-export.md`).

**Control Manifest Rules (this layer)**:
- Required: Plattformzugriff (`Time`, `OS`, `Engine`, `JavaScriptBridge`) nur im Host und im Spielstand-Adapter.
- Required: Die Kennung hat höchstens 32 Byte.
- Guardrail: Keine neue Architekturentscheidung stillschweigend treffen; die Wahl steht im Evidence-Eintrag.

---

## Acceptance Criteria

- [x] Jedes der drei Presets setzt beim Export eine Versionskennung von höchstens 32 Byte (UTF-8).
- [x] Der gewählte Weg (Option, Quelle der Kennung, z. B. Git-Kurzhash plus Datum) steht in `production/qa/evidence/host-build-kennung-evidence.md` mit dem Vermerk „Eingabe für die ADR Build und Auslieferung“.
- [x] Ein Exportlauf zeigt, dass der Wert im exportierten Projekt steht (Smoke-Bericht); die Laufzeit-Lesung prüft Story 005.

---

## Implementation Notes

- Open point: Der Weg ist nicht entschieden. Vorschlag zur Prüfung: eine Projekteinstellung, die ein Exportskript setzt (`tools/build/`), gelesen über `ProjectSettings` im Host. Gelingt das nicht, wählt die Story den nächsten Weg und begründet ihn im Evidence-Eintrag.
- Fehlt die Kennung (z. B. Editor-Lauf), ist das ein erwarteter Fall; Story 005 legt den Rückgabewert fest.

---

## Out of Scope

- Lesen der Kennung zur Laufzeit und Weitergabe: Story 005
- Die ADR „Build und Auslieferung“ selbst

---

## Files

- `tools/build/build_kennung.sh`
- `tests/unit/host/host_build_kennung_test.gd`
- `production/qa/evidence/host-build-kennung-evidence.md`
- `production/qa/smoke-2026-12-12.md`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: Smoke-Check-Bericht `production/qa/smoke-[Datum].md` (ADVISORY) und der Evidence-Eintrag oben.

**Status**: [x] Created

---

## Dependencies

- Depends on: `production/epics/host/story-001-export-presets-spieler-messbau.md`, `production/epics/host/story-002-export-preset-testbau-testgeruest-szene.md`
- Unlocks: `production/epics/host/story-005-host-eingaenge-zeitzone-build-kennung.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 3/3 passing
**Deviations**: Keine. Advisory: Kennung nicht mit `-dirty` markiert; Export braucht Git (beides im Evidence-Eintrag vermerkt).
**Test Evidence**: production/qa/evidence/host-build-kennung-evidence.md, production/qa/smoke-2026-12-12.md, tests/unit/host/host_build_kennung_test.gd (grün)
**Reviewed by**: lead-programmer (Code-Review in dieser Sitzung; Engine-Helfer nicht gestartet, Engine-Prüfung durch den Reviewer selbst)

## Calls beyond the design
- Kennung `<Hash7>-<JJJJMMTT>` (16 Byte) als Projekteinstellung `linienwerk/build_kennung`, gesetzt in einer Projektkopie · kept 2026-12-13
