# Story 020: Spike, `_process`-Takt und `Engine.max_fps` im Web

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: keines; ADR-0003 Engine Compatibility, Prüfungen (1) und (2), und Validation Criteria
**Requirement**: Gerätefrage aus ADR-0003 („zu prüfen“); trägt die Revisionsklausel „Messung an Prüfpunkt A“

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: `low_processor_mode` bleibt dauerhaft an; bei offener Arbeit läuft die Schleife im vollen Takt (`max_fps = 0`). Ob `_process` im Web mit `low_processor_mode=true` im vollen `requestAnimationFrame`-Takt läuft, auch ohne Zeichnen, und ob `Engine.max_fps` die Schleife im Web drosselt, ist nicht geprüft.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zähler über `Engine.get_process_frames()` je Sekunde; das Ergebnis entscheidet über Story 021 (Rückfallregel). Das Gerät ist das iPhone 18 Pro, die Auslieferung nur über HTTPS; Browser-Prüfungen mit Playwright, Safari am Gerät von Hand.

**Control Manifest Rules (this layer)**:
- Required: Auslieferung nur über HTTPS, auch für jeden Test am iPhone.
- Required: Messwerte unter 10 ms Einzelzeit gelten als nicht gemessen; es zählt die Rate über volle Sekunden.
- Forbidden: Keine Änderung der ADR durch diese Story; ein Befund geht als Revisionsanlass an den Nutzer.

---

## Acceptance Criteria

- [ ] Ein Messlauf im Web-Build (Chromium über Playwright, danach Safari am iPhone) zählt `_process`-Aufrufe je Sekunde mit `low_processor_mode=true`, mit und ohne Zeichnen, über mindestens 10 s je Fall.
- [ ] Ein zweiter Lauf misst dieselbe Rate mit `Engine.max_fps` 0 und mit einem Deckel (zum Beispiel 10); der Bericht nennt, ob der Deckel die Schleife im Web drosselt.
- [ ] Der Bericht `production/qa/evidence/host-spike-process-takt-evidence.md` nennt Gerät, Browser, Rohwerte und das Urteil je Prüfung („läuft im vollen Takt“ oder „nicht“); ein „nicht“ löst Story 021 aus.

---

## Implementation Notes

- Der Aufbau läuft im Messbau- oder Testbau-Preset mit einem Spike-Knoten, nicht im Host-Code des Spielers; er bleibt außerhalb von `src/host/` (z. B. `prototypes/host-process-takt-2026-12/`).
- Die Rate auf dem iPhone liest ein Mensch am Gerät ab; Playwright kann das echte Gerät nicht steuern.

---

## Out of Scope

- Rückfallregel selbst: Story 021
- Dauerlast (Akku, Wärme) an Prüfpunkt A

---

## Files

- `prototypes/host-process-takt-2026-12/`
- `production/qa/evidence/host-spike-process-takt-evidence.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: dokumentierter Playtest `production/qa/evidence/host-spike-process-takt-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-001-export-presets-spieler-messbau.md`, `production/epics/host/story-012-leerlaufmodus.md`
- Unlocks: `production/epics/host/story-021-rueckfallregel-low-processor-mode.md`
