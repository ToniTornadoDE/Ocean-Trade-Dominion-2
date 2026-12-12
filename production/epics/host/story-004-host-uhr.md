# Story 004: HostUhr

> **Epic**: Host
> **Status**: In Progress
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-12

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 1 bis 3, Uhr)
**Requirement**: `TR-messung-002` (Teil Wanduhr UTC); Uhrweg nach ADR-0003 §3
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: `HostUhr.jetzt_s()` liefert `int(floor(Time.get_unix_time_from_system()))`. Dieselbe Instanz geht an Kern und Spielstand; in Tests ersetzt eine Fake-Uhr sie für beide.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Time.get_unix_time_from_system()` ist am 2026-11-23 in 4.7.2 geprüft. `@abstract` (4.5) für `UhrPort` stammt aus ADR-0001.

**Control Manifest Rules (this layer)**:
- Required: `HostUhr.jetzt_s()` liefert `int(floor(Time.get_unix_time_from_system()))`.
- Forbidden: Nie `Node`, `Time`, `OS`, `Engine` oder `JavaScriptBridge` im Kern.
- Guardrail: Plausibilität und Rückfrage bleiben im Kern, nicht in `HostUhr`.

---

## Acceptance Criteria

- [ ] `HostUhr extends UhrPort` und liefert ganzzahlige Sekunden ab UTC-Epoche (abgerundet, nie gerundet).
- [ ] Die Zeitquelle ist austauschbar (Callable, im Test ein fester Wert mit Nachkommastellen); ein Wert von x,999 liefert x.
- [ ] `HostUhr` führt keine Plausibilitätsprüfung aus: Ein Rücksprung der Quelle wird unverändert durchgereicht.

---

## Implementation Notes

- Die einzige Stelle mit `Time.get_unix_time_from_system()` ist der Standardwert der Quelle in `host_uhr.gd`.
- Doc-Kommentar an der Klasse und an `jetzt_s()`.

---

## Out of Scope

- `UhrPort` selbst (Epic Simulationskern)
- Verdrahtung der einen Instanz an Kern und Spielstand: Story 009
- Zeitzonen-Versatz: Story 005

---

## Files

- `src/host/host_uhr.gd`
- `tests/unit/host/host_uhr_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_uhr_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-005-ports-uhr-scheibe-speicher.md` (Basisklasse `UhrPort`)
- Unlocks: `production/epics/host/story-009-host-verdrahtung-kern.md`
