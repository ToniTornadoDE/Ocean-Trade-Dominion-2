# Story 005: Host-Eingänge Zeitzonen-Versatz und Build-Kennung

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/test-messung.md`
**Requirement**: `TR-messung-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Der Host ist der einzige Ort für Uhr und Plattform. Wanduhr, Zeitzonen-Versatz und Build-Kennung sind seine Eingänge; der Kern sieht keine Wanduhr. Die Wanduhr liefert Story 004.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `JavaScriptBridge` nur im Host; Callbacks halten ihre Referenz, jede Callback-Funktion hat genau einen `Array`-Parameter. Der Versatz im Web kommt aus `Date.getTimezoneOffset` (Vorzeichen umgekehrt).

**Control Manifest Rules (this layer)**:
- Required: Plattformzugriff nur im Host und im Spielstand-Adapter.
- Required: Der Spielstand erhält den Zeitzonen-Versatz vom Host (ADR-0002 §6, `dateiname(zeitzone_versatz_s)`).
- Forbidden: Kein Code außer Host und Spielstand-Adapter nutzt `JavaScriptBridge`.

---

## Acceptance Criteria

- [x] `HostEingaenge.zeitzone_versatz_s()` liefert im Web `-getTimezoneOffset() · 60` (Vorzeichen umgekehrt, Sekunden). Ein Test mit austauschbarer JS-Quelle prüft +120 min → −7 200 s und −60 min → +3 600 s.
- [x] Fehlt der Wert (Quelle liefert `null`, keinen Wert oder Unsinn), gilt 0.
- [x] `HostEingaenge.build_kennung()` liefert die Kennung aus Story 003 als Text mit höchstens 32 Byte; fehlt sie, liefert die Methode einen leeren Text (Annahme, in der Story bestätigen oder ändern).
- [x] Die JS-Quelle und die Kennungsquelle sind injizierbar, damit der Unit-Test ohne Browser läuft.

---

## Implementation Notes

- Open point: ADR-0003 §3 nennt für den Versatz `Time.get_time_zone_from_system()`, TR-messung-002 und ADR-0002 §6 den Weg über `Date.getTimezoneOffset`. Die Story folgt dem TR im Web; außerhalb des Webs (Headless, Desktop) gilt 0, bis ein Test etwas anderes verlangt. Das Ergebnis dem Nutzer melden, falls ADR-0003 §3 anzupassen ist.
- Klasse `HostEingaenge` (`src/host/host_eingaenge.gd`) ist ein Vorschlag, in der ADR nicht benannt.

---

## Out of Scope

- Setzen der Kennung im Export: Story 003
- Weitergabe der Eingänge an Spielstand und Messung: Story 009

---

## Files

- `src/host/host_eingaenge.gd`
- `src/host/host_eingaenge.gd.uid`
- `tests/unit/host/host_eingaenge_test.gd`
- `tests/unit/host/host_eingaenge_test.gd.uid`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_eingaenge_test.gd` — must exist and pass.

**Status**: [x] Created, 18 Tests grün (Suite 231/231)

---

## Dependencies

- Depends on: `production/epics/host/story-003-build-kennung-im-export.md`, `production/epics/host/story-004-host-uhr.md`
- Unlocks: `production/epics/host/story-009-host-verdrahtung-kern.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 4/4 passing
**Deviations**: ADR-0003 §3 (Zeile 114) nennt `Time.get_time_zone_from_system()`; Code folgt TR-messung-002 (`Date.getTimezoneOffset`). Der Widerspruch ist gemeldet, die ADR nicht geändert.
**Test Evidence**: tests/unit/host/host_eingaenge_test.gd (18 Tests, grün)
**Reviewed by**: lead-programmer (Code-Review in dieser Sitzung; Engine-Helfer nicht gestartet, Engine-Prüfung durch den Reviewer selbst)

## Calls beyond the design
- Fehlende oder zu lange Kennung (über 32 Byte) liefert leeren Text; Annahme der Story bestätigt · kept 2026-12-13
- Versatz über 24 Stunden, NaN, Inf oder Nicht-Zahl gilt als Unsinn und liefert 0; gebrochene Minuten werden gerundet · kept 2026-12-13
- Außerhalb des Webs liefert der Versatz 0 · kept 2026-12-13
