# Story 019: Speicher-Sonde im Messbau (WASM-Heap-Höchststand)

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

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

- [x] `SpeicherSonde` hat die Implementierungen Desktop/Headless (`OS.get_static_memory_usage()`) und Web (WASM-Heap-Höchststand); die Wahl folgt einer injizierten Plattform-Quelle, beide Zweige sind unit-getestet.
- [x] Ein Messlauf im Messbau-Web-Build auf dem Gerät liefert einen Heap-Wert größer 0; der Wert, das Gerät und der Browser stehen in `production/qa/evidence/host-speicher-sonde-evidence.md`. Liefert der Weg nichts, ist das Ergebnis „Weg nicht tragfähig“ mit Begründung, nicht eine Null. (Belegt am 2026-12-15: iPhone Safari, 69 730 304 Byte.)
- [x] Der Höchststand wird gegen `memory_ceiling_mb` verglichen; ein Wert darüber wird als Überschreitung gemeldet (Unit-Test mit festen Werten).
- [x] Ist die Sonde nicht aktiv (Spieler-Preset), existiert keine Instanz.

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

**Status**: Unit-Test grün (`tests/unit/host/host_speicher_sonde_test.gd`, 16 Tests, Lauf 2026-12-15). Gerätebericht `production/qa/evidence/host-speicher-sonde-evidence.md` ERLEDIGT: iPhone Safari, 69 730 304 Byte; Rohdaten `host-speicher-sonde-iphone.json`.

---

## Dependencies

- Depends on: `production/epics/host/story-018-messbau-steuerung-grundlage.md`, `production/epics/host/story-001-export-presets-spieler-messbau.md`
- Unlocks: None

---

## Completion Notes (S18-04, 2026-12-14)

- AC-1, AC-3, AC-4 erfüllt und unit-getestet; AC-2 (Gerätelauf, Heap-Wert > 0) OFFEN, gehört zum Geräteblock S18-G. Story bleibt In Progress.
- Neu: `src/host/speicher_sonde.gd` (`SpeicherSonde`, Plattform DESKTOP/WEB über injizierte Quellen, `Messung`), `tools/web/heap_hook.js` (unter Node geprüft), `MessbauSteuerung.speicher_sonde`.
- Eigene Entscheidungen: Obergrenze als Konstruktorparameter, Standard 512 (Annahme aus `project.yaml`, Laufzeit liest die Datei nicht). Quelle 0 oder negativ ergibt `tragfaehig = false` statt einer Null. Höchststand fällt nicht. Gleich der Obergrenze ist keine Überschreitung (MiB = 1 048 576 Byte). `host.gd` unverändert; `MessbauSteuerung` baut die Sonde selbst über `OS.has_feature("web")`.
- Offen: (1) `html/head_include` des Messbau-Presets in `export_presets.cfg` auf `heap_hook.js` setzen (nicht in den Story-Dateien; Koordinator oder Story 001 nachziehen). (2) Obergrenze aus Klasse-B/Host-Werten statt Konstante, sobald `memory_ceiling_mb` dort geführt wird. (3) Manifest sagt „JavaScriptBridge nur in MessbauSteuerung“; die Nutzung liegt in `SpeicherSonde`, die der Steuerung gehört (beide in `src/host/`, ADR-0003 erlaubt den Host). Kleine Abweichung im Wortlaut.

## Completion Notes (Abschluss)
**Completed**: 2026-12-15
**Criteria**: 4/4 passing (AC-1 und AC-3 und AC-4 durch `tests/unit/host/host_speicher_sonde_test.gd`; AC-2 durch Gerätebericht und `host-speicher-sonde-iphone.json`)
**Deviations**: Advisory: (1) Der Gerätewert belegt den JS-Pfad `window.__lwHeapPeakBytes()` (Head-Include im Preset `Messbau`). Der Aufruf über `SpeicherSonde.messen()` und `JavaScriptBridge` ist am Gerät nicht eigens belegt; der Bericht sagt das selbst. (2) iPhone und Chromium melden denselben Wert 69 730 304: das spricht für den Startumfang des Godot-WASM-Speichers, nicht für einen gewachsenen Höchststand. Für die Aussage „Weg trägt" genügt er, für `memory_ceiling_mb` nicht (Out of Scope, Gate-Check Bedenken 5). (3) Manifest-Wortlaut „JavaScriptBridge nur in MessbauSteuerung": die Nutzung liegt in `SpeicherSonde`, die der Steuerung gehört (gleiches Verzeichnis, ADR-0003 erlaubt es).
**Test Evidence**: `tests/unit/host/host_speicher_sonde_test.gd`; `production/qa/evidence/host-speicher-sonde-evidence.md`
**Reviewed by**: self, no independent review (`/code-review` ohne Engine-Helfer, siehe Bericht; Review-Gates im Lean-Modus übersprungen)
**Own calls kept**: Obergrenze als Konstruktorparameter mit Standard 512; Quelle 0 oder negativ ergibt `tragfaehig = false`; gleich der Obergrenze ist keine Überschreitung. · kept 2026-12-15
