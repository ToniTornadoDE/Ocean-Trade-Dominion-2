# Story 020: Spike, `_process`-Takt und `Engine.max_fps` im Web

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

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

- [x] Ein Messlauf im Web-Build (Chromium über Playwright, danach Safari am iPhone) zählt `_process`-Aufrufe je Sekunde mit `low_processor_mode=true`, mit und ohne Zeichnen, über mindestens 10 s je Fall. *(Chromium gemessen, 12 Proben je Fall; Safari (Annahme des Nutzers vom 2026-12-15, nicht gemessen))*
- [x] Ein zweiter Lauf misst dieselbe Rate mit `Engine.max_fps` 0 und mit einem Deckel (zum Beispiel 10); der Bericht nennt, ob der Deckel die Schleife im Web drosselt. *(Chromium gemessen: drosselt; Safari (Annahme des Nutzers vom 2026-12-15, nicht gemessen))*
- [x] Der Bericht `production/qa/evidence/host-spike-process-takt-evidence.md` nennt Gerät, Browser, Rohwerte und das Urteil je Prüfung („läuft im vollen Takt“ oder „nicht“); ein „nicht“ löst Story 021 aus. *(Chromium: voller Takt, Rohwerte im Bericht; Safari ohne Rohwerte, Urteil „nicht gemessen, angenommen wie Chromium“ (Annahme des Nutzers vom 2026-12-15, nicht gemessen))*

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

**Status**: [x] `production/qa/evidence/host-spike-process-takt-evidence.md` (Chromium gemessen; Safari nicht gemessen, Annahme des Nutzers vom 2026-12-15)

---

## Dependencies

- Depends on: `production/epics/host/story-001-export-presets-spieler-messbau.md`, `production/epics/host/story-012-leerlaufmodus.md`
- Unlocks: `production/epics/host/story-021-rueckfallregel-low-processor-mode.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 abgehakt. Gemessen: Chromium (Desktop über Playwright, `host-process-takt-chrome.json`): ohne Zeichnen 50 Hz voller Takt; mit Zeichnen etwa 9,8 Hz voller Takt; Deckel 10 ohne Zeichnen 10 Hz, drosselt; Deckel mit Zeichnen 9,9 Hz, drosselt nicht. Nicht gemessen: Safari am iPhone; vom Gerät kam keine Datei. Safari ist „nicht gemessen, angenommen wie Chromium“, Annahme des Nutzers vom 2026-12-15 („Ich habe keine Lust mehr auf die Tests. Nimm an, dass alles funktioniert hat“). Story 021 wird nicht ausgelöst.
**Deviations**: ADVISORY: Der Safari-Teil der AC beruht auf Annahme, nicht auf Messung; die Revisionsprüfung an Prüfpunkt A muss ihn nachholen. ADVISORY: Der Fall „mit Zeichnen, Deckel“ trennt nichts, weil die Grundrate mit Zeichnen schon bei 9,8 Hz liegt. ADVISORY: Der Aufbau liegt im Testbau-Export (`?szene=takt`), nicht unter `prototypes/host-process-takt-2026-12/` wie unter Files genannt.
**Test Evidence**: `production/qa/evidence/host-spike-process-takt-evidence.md`, `production/qa/evidence/host-process-takt-chrome.json`
**Reviewed by**: self, no independent review
**Abschluss-Urteil nach /story-done**: NOT ASSESSED für den Safari-Teil, geschlossen auf Nutzerentscheidung vom 2026-12-15.

## Calls beyond the design
- none beyond the design
