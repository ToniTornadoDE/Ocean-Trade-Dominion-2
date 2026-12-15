# Story 022: Spike, `visibilitychange`-Callback vor dem Einfrieren in Safari

> **Epic**: Host
> **Status**: In Progress (Testbau bereit, Gerätenachweis offen)
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Edge Cases „Tab und Abbruch“)
**Requirement**: Gerätefrage (3) aus ADR-0003; hängt an `TR-zeitraffer-010` (Sichtbarkeit) und TR-spielstand-005 (Zusatzversuch beim Verstecken)

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Der Host ruft im Callback `sichtbarkeit_setzen(false)`; ob der Callback in Safari noch vor dem Einfrieren des Tabs läuft, ist **zu prüfen**. Spike 3 fand bei `pagehide` 0 von 68 und bei `visibilitychange` 8 von 74 erhaltenen Schreibvorgängen; `freeze` und `resume` kamen nie. Sichern beim Verstecken bleibt deshalb ein Zusatzversuch.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Callback kommt aus `JavaScriptBridge.create_callback` (Referenz gehalten, ein `Array`-Parameter). Das echte Gerät steuert nur ein Mensch; Playwright deckt Chromium und höchstens WebKit auf dem Desktop ab.

**Control Manifest Rules (this layer)**:
- Required: Sichern beim Verstecken ist nie der einzige Weg, Daten zu bestätigen.
- Required: Auslieferung nur über HTTPS.
- Forbidden: Keine Änderung des Sicherungsverhaltens in dieser Story; ein Befund geht als Hinweis an den Nutzer und an Epic Spielstand.

---

## Acceptance Criteria

- [ ] Ein Testbau mit Host-Callback zählt auf dem iPhone, in wie vielen von mindestens 9 Wechseln, je 3 für Tab verlassen, App wechseln und Bildschirm sperren (Stichprobe statt 30 Wechsel, Nutzerentscheidung vom 2026-12-15; fällt ein Wechsel durch, lautet das Urteil „unzuverlässig“), der `visibilitychange`-Callback vor dem Einfrieren lief; der Bericht trennt die Fälle.
- [ ] Derselbe Lauf zählt `pagehide` einzeln.
- [ ] Der Bericht `production/qa/evidence/host-spike-visibilitychange-evidence.md` nennt Gerät, iOS-Version, Rohzahlen und das Urteil („zuverlässig“, „unzuverlässig“); der Wert fließt in die Revisionsprüfung an Prüfpunkt A ein.

---

## Implementation Notes

- Der Aufbau nutzt den Host-Callback aus Story 013 und schreibt ein Zählerereignis an einen HTTPS-Server (Muster von Spike 3), nicht in IndexedDB.
- Eine Lücken-Erkennung (Story 014) fängt ein verpasstes Ereignis ohnehin auf; die Messung gibt nur die Zuverlässigkeit an.

---

## Out of Scope

- Anpassung der Sicherungspunkte (Epic Spielstand)
- Dauerlast-Messung an Prüfpunkt A

---

## Files

- `prototypes/host-visibilitychange-2026-12/` (Testbau: `web/index.html`, `server.py`, `ANLEITUNG.md`; Stand 2026-12-14)
- `production/qa/evidence/host-spike-visibilitychange-evidence.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: dokumentierter Playtest `production/qa/evidence/host-spike-visibilitychange-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-013-sichtbarkeit-callbacks.md`
- Unlocks: None
