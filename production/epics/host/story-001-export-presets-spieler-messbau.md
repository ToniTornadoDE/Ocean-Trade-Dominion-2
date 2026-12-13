# Story 001: Export-Presets Spieler und Messbau

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: keines; Anforderungen aus ADR-0003 §1 (Epic Host)
**Requirement**: kein eigenes TR; setzt die Export-Regeln aus ADR-0003 §1 um (Grundlage von TR-messung-002 und TR-messung-009)

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Der Web-Export läuft im Single-Thread-Build (`thread_support=false`, `extensions_support=false`, Renderer Compatibility). Ein zweites Preset mit Feature-Tag `messbau` dient Messungen am Gerät; im Spieler-Preset fehlt das Tag.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Export liegt nach dem Wissensstand des Modells; Web-Exportvorlagen sind in `.godot-sdk/` installiert. `docs/engine-reference/godot/modules/web-export.md` vor dem Schreiben der Optionen lesen.

**Control Manifest Rules (this layer)**:
- Required: `variant/thread_support=false`, `variant/extensions_support=false`, Renderer Compatibility; ein Build mit Threads braucht eine neue ADR.
- Required: Das zweite Preset trägt das Feature-Tag `messbau`, im Spieler-Preset fehlt es.
- Forbidden: Keine Auslieferung ohne HTTPS (gilt für jeden Test am iPhone).

---

## Acceptance Criteria

- [x] `export_presets.cfg` enthält ein Web-Preset „Spieler“ und ein Web-Preset „Messbau“, beide mit `variant/thread_support=false`, `variant/extensions_support=false` und Renderer Compatibility.
- [x] Nur das Messbau-Preset trägt das Feature-Tag `messbau`; ein Test liest die Datei und prüft beide Richtungen.
- [x] Beide Presets schließen `tests/` vom Export aus.
- [x] Beide Presets lassen sich headless mit den installierten Web-Exportvorlagen exportieren (Exit-Code 0); die Ausgabe liegt außerhalb des Repos (gitignored).

---

## Implementation Notes

- Hauptszene beider Presets ist die Host-Szene (`src/host/host.tscn`); solange sie fehlt, nimmt ein Platzhalter-Eintrag den Pfad auf und Story 008 setzt ihn.
- Das Web-Manifest (`display: standalone`) und der Service Worker gehören **nicht** hierher (ADR „Offline-Start, Service Worker und PWA-Manifest“, später).
- Exportziel und Skriptaufruf stehen als Befehl im Smoke-Bericht, nicht als hartcodierter Pfad im Repo.

---

## Out of Scope

- Story 002: Testbau-Preset und Testgerüst-Szene
- Story 003: Versionskennung im Export
- Web-Plattform-Bündel (Zoom, Safe Area, PWA): eigenes Epic nach eigener ADR

---

## Files

- `export_presets.cfg` (von .gitignore erfasst, siehe Bericht)
- `tests/unit/host/host_export_presets_test.gd`
- `tests/unit/host/host_export_presets_test.gd.uid`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: Smoke-Check-Bericht `production/qa/smoke-[Datum].md` mit dem Exportlauf beider Presets (ADVISORY).

**Status**: [x] Created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/host/story-002-export-preset-testbau-testgeruest-szene.md`, `production/epics/host/story-003-build-kennung-im-export.md`, `production/epics/host/story-020-spike-process-takt-und-max-fps.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 4/4 passing
**Deviations**: Keine. Hinweis: ADR-0003-Presets um Testbau erweitert durch Story 002.
**Test Evidence**: tests/unit/host/host_export_presets_test.gd (grün) und production/qa/smoke-2026-12-12.md (Exportlauf Spieler, Messbau: Exit 0)
**Reviewed by**: lead-programmer (Code-Review in dieser Sitzung; Engine-Helfer nicht gestartet, Engine-Prüfung durch den Reviewer selbst)

## Calls beyond the design
- Spieler und Messbau schließen `tests/*` aus; Renderer-Prüfung liest `project.godot` (gl_compatibility) · kept 2026-12-13
