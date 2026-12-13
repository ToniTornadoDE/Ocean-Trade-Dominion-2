# Story 002: Export-Preset Testbau mit Testgerüst-Szene

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: keines; Anforderungen aus ADR-0003 §1 (Epic Host, Befund R3)
**Requirement**: kein eigenes TR; trägt Spielstand AC-38 und den Abbruchtest am iPhone (ADR-0002, Klausel „WebKit-Rollback-Test“)

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Ein drittes Web-Preset mit Feature-Tag `testbau` hat als Hauptszene eine Testgerüst-Szene unter `tests/web/`, nicht `Host`. Nur dieses Preset exportiert `tests/web/`. Die Testgerüst-Szene erzeugt Kern, Spielstand-Adapter und Fakes selbst; der Host übergibt `testbau` immer als `false`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Wie Story 001; Web-Export und Feature-Tags sind nur durch Spikes belegt.

**Control Manifest Rules (this layer)**:
- Required: Hauptszene des Testbau-Presets ist eine Testgerüst-Szene unter `tests/web/`; nur dieses Preset exportiert `tests/web/`, Spieler und Messbau schließen `tests/` aus.
- Required: `testbau` und `messbau` sind nie zugleich gesetzt.
- Forbidden: Kein Host-Code setzt `KernEinstellungen.testbau = true`.

---

## Acceptance Criteria

- [x] `export_presets.cfg` enthält ein drittes Web-Preset „Testbau“ mit Feature-Tag `testbau` und denselben Single-Thread-Optionen wie Story 001; das Tag `messbau` fehlt dort.
- [x] Die Hauptszene des Presets ist `tests/web/testgeruest_web.tscn` (ein minimaler Platzhalter, der beim Start eine Zeile „Testgerüst bereit“ ausgibt); sie ist nicht `Host`.
- [x] Das Preset nimmt `tests/web/` in den Export auf; Spieler und Messbau schließen `tests/` aus (Test liest die Preset-Datei).
- [x] Das Preset lässt sich headless exportieren (Exit-Code 0).

---

## Implementation Notes

- Die Szene bleibt ein Platzhalter. Kern-, Adapter- und Fake-Aufbau liefern die Epics Spielstand und Simulationskern; dort steht auch Spielstand AC-38.
- Die Szene ruft `KernEinstellungen.testbau = true` erst, wenn der Kern existiert; hier nur der Rahmen.

---

## Out of Scope

- Spielstand AC-38 und der Abbruchtest am iPhone (Epic Spielstand)
- Aufbau von Kern und Fakes im Testgerüst (Epics Simulationskern, Spielstand)

---

## Files

- `export_presets.cfg`
- `project.godot` (Feature-Override `run/main_scene.testbau`)
- `tests/web/testgeruest_web.tscn`
- `tests/web/testgeruest_web.gd`
- `tests/unit/host/host_export_presets_test.gd`
- `production/qa/smoke-2026-12-12.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: Smoke-Check-Bericht `production/qa/smoke-[Datum].md` mit dem Exportlauf des Testbau-Presets (ADVISORY).

**Status**: [x] Created

---

## Dependencies

- Depends on: `production/epics/host/story-001-export-presets-spieler-messbau.md`
- Unlocks: `production/epics/host/story-003-build-kennung-im-export.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 4/4 passing
**Deviations**: Keine. Hinweis: `testgeruest_web.gd` trägt inzwischen zusätzlich die Rollback-Umleitung (`?szene=rollback`) einer anderen Story; nicht Teil dieser Prüfung.
**Test Evidence**: tests/unit/host/host_export_presets_test.gd (grün) und production/qa/smoke-2026-12-12.md (Testbau: Exit 0, Paket enthält tests/web/)
**Reviewed by**: lead-programmer (Code-Review in dieser Sitzung; Engine-Helfer nicht gestartet, Engine-Prüfung durch den Reviewer selbst)

## Calls beyond the design
- Testbau schließt `tests/unit/*`, `tests/integration/*`, `tests/smoke/*` aus statt `tests/*` · kept 2026-12-13
