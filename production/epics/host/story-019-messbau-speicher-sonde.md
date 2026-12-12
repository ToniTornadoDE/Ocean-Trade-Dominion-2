# Story 019: Speicher-Sonde im Messbau (WASM-Heap-Höchststand)

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: keines; ADR-0008 §7 (Speicher) und ADR-0003 §1
**Requirement**: Sonde der Messbau-Steuerung nach ADR-0003 §1 / ADR-0008 §7; Gerätefrage „Weg ungeprüft, im ersten Bau-Spike zu bestätigen“

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform (ADR-0008 §7 für die Sonde)
**ADR Decision Summary**: `OS.get_static_memory_usage()` liefert im Web 0. Die Speicher-Sonde hat zwei Implementierungen: Desktop und Headless nutzen `OS.get_static_memory_usage()`, der Web-Build liest den Höchststand des WASM-Heaps (ein Head-Include-Skript fängt `WebAssembly.instantiate` ab und liest `memory.buffer.byteLength` über `JavaScriptBridge`). Dieser Weg ist **ungeprüft**.
**ADR Version**: 2026-12-12 (ADR-0003); ADR-0008: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Web-Weg ist nicht belegt und vor dem Bau am Gerät zu bestätigen; Callbacks halten ihre Referenz. Das Head-Include gehört ins Messbau-Preset (Story 001).

**Control Manifest Rules (this layer)**:
- Required: Speicher-Sonde über `JavaScriptBridge` nur in `MessbauSteuerung`; Vergleich gegen `memory_ceiling_mb` (512, Annahme in `project.yaml`).
- Required: Sonden außerhalb des Kerns lesen `KernEinstellungen.messbau` nicht.
- Forbidden: Nie `OS.get_static_memory_usage()` als Web-Messwert (liefert 0).

---

## Acceptance Criteria

- [ ] `SpeicherSonde` hat die Implementierungen Desktop/Headless (`OS.get_static_memory_usage()`) und Web (WASM-Heap-Höchststand); die Wahl folgt einer injizierten Plattform-Quelle, beide Zweige sind unit-getestet.
- [ ] Ein Messlauf im Messbau-Web-Build auf dem Gerät liefert einen Heap-Wert größer 0; der Wert, das Gerät und der Browser stehen in `production/qa/evidence/host-speicher-sonde-evidence.md`. Liefert der Weg nichts, ist das Ergebnis „Weg nicht tragfähig“ mit Begründung, nicht eine Null.
- [ ] Der Höchststand wird gegen `memory_ceiling_mb` verglichen; ein Wert darüber wird als Überschreitung gemeldet (Unit-Test mit festen Werten).
- [ ] Ist die Sonde nicht aktiv (Spieler-Preset), existiert keine Instanz.

---

## Implementation Notes

- Head-Include-Skript: `tools/web/heap_hook.js` (Vorschlag); es hält die Referenz auf `memory` und wirkt nur im Messbau-Preset.
- Ergibt der Gerätelauf, dass der Weg nicht trägt, bleibt die Story offen und der Befund geht als Revisionsanlass an `technical-director` (ADR-0008, Klasse-Wert `memory_measure`).

---

## Out of Scope

- Antwortzeit-Sonde und Kosten je Ereignisart
- Festlegen von `memory_ceiling_mb` aus Messwerten (Gate-Check 2026-12-12, Bedenken 5)

---

## Files

- `src/host/speicher_sonde.gd`
- `src/host/messbau_steuerung.gd`
- `tools/web/heap_hook.js`
- `tests/unit/host/host_speicher_sonde_test.gd`
- `production/qa/evidence/host-speicher-sonde-evidence.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/unit/host/host_speicher_sonde_test.gd` für die Zweige und der Gerätebericht `production/qa/evidence/host-speicher-sonde-evidence.md` (dokumentierter Playtest).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-018-messbau-steuerung-grundlage.md`, `production/epics/host/story-001-export-presets-spieler-messbau.md`
- Unlocks: None
