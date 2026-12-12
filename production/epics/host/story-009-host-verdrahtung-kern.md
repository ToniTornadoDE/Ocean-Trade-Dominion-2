# Story 009: Verdrahtung von Kern, Ports und Einstellungen

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/simulationskern.md` (Dependencies, Host-Eingänge)
**Requirement**: Verdrahtung nach ADR-0003 §2; stützt TR-messung-002 (Eingänge erreichen Kern und Spielstand); kein eigenes Host-TR

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Der Host erzeugt Regeldaten, Spielstand-Adapter und Kern (`RefCounted`, ohne Knoten) und injiziert `HostUhr` und `HostScheiben`. Dieselbe `HostUhr`-Instanz erhält der Spielstand. Der Kern bekommt den `HausfarbenLeser` und als letzten Parameter `KernEinstellungen` mit `testbau = false` und `messbau` aus dem Feature-Tag.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `OS.has_feature("messbau")` liest das Feature-Tag aus Story 001; im Editor und headless fehlt es.

**Control Manifest Rules (this layer)**:
- Required: Der Host übergibt `testbau` immer als `false`; `messbau` setzt er aus `OS.has_feature("messbau")`; beide zugleich sind ein Programmfehler und der Start scheitert.
- Required: Dieselbe `HostUhr`-Instanz geht an Kern und Spielstand.
- Required: Der Host übergibt den `HausfarbenLeser` aus `Darstellung.hausfarben()`, nie den Leser `Darstellung`.

---

## Acceptance Criteria

- [ ] Der Host erzeugt `Kern` mit `Kern._init(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)`; im Test mit Fake-Kern prüft ein Aufruf-Protokoll die Parameter und ihre Reihenfolge.
- [ ] Kern und Spielstand halten dieselbe `HostUhr`-Instanz (Identitätsvergleich).
- [ ] `KernEinstellungen.testbau` ist immer `false`; `messbau` ist `true` genau dann, wenn das Feature-Tag gesetzt ist (Tag-Quelle im Test injiziert).
- [ ] Meldet die Tag-Quelle `testbau` und `messbau` zugleich, scheitert der Start mit einem Fehler.

---

## Implementation Notes

- Reihenfolge der Erzeugung: Regeldaten (Lader aus ADR-0004), Spielstand-Adapter, Uhr, Scheiben, Einstellungen, Kern.
- Der Adapter und die Anmeldungen vor dem Laden folgen in Story 010; der Welt-Seed in Story 015.
- Die Fachsysteme erhalten dieselbe `KernEinstellungen`-Instanz im Konstruktor (Registrierung mit `Kern.modul_registrieren` gehört zu den Epics der Fachsysteme).

---

## Out of Scope

- Wahl des Spielstand-Adapters und Anmeldung von Eigenabschnitt und Nachweis: Story 010
- Gründung: Story 015
- Inhalt von `Kern`, `KernEinstellungen`, Spielstand und Lader (Epics Simulationskern, Spielstand, Weltdaten)

---

## Files

- `src/host/host.gd`
- `tests/integration/host/host_verdrahtung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/host/host_verdrahtung_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-004-host-uhr.md`, `production/epics/host/story-005-host-eingaenge-zeitzone-build-kennung.md`, `production/epics/host/story-008-host-knoten-hauptschleife.md`; Epics Simulationskern, Spielstand, Weltdaten (Kern, `KernEinstellungen`, `SpeicherPort`, Lader)
- Unlocks: `production/epics/host/story-010-host-anmeldungen-vor-dem-laden.md`, `production/epics/host/story-015-gruendung-und-welt-seed.md`, `production/epics/host/story-018-messbau-steuerung-grundlage.md`
