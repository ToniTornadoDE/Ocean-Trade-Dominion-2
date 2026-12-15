# Story 022: Spike, `visibilitychange`-Callback vor dem Einfrieren in Safari

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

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

- [x] Ein Testbau mit Host-Callback zählt auf dem iPhone, in wie vielen von mindestens 9 Wechseln, je 3 für Tab verlassen, App wechseln und Bildschirm sperren (Stichprobe statt 30 Wechsel, Nutzerentscheidung vom 2026-12-15; fällt ein Wechsel durch, lautet das Urteil „unzuverlässig“), der `visibilitychange`-Callback vor dem Einfrieren lief; der Bericht trennt die Fälle. *(Stichprobe nicht gelaufen; ein abgebrochener Teillauf mit 3 begonnenen Wechseln `tab_verlassen` steht als Rohdaten im Bericht (Annahme des Nutzers vom 2026-12-15, nicht gemessen))*
- [x] Derselbe Lauf zählt `pagehide` einzeln. *(Teillauf: 0 von 3; Stichprobe (Annahme des Nutzers vom 2026-12-15, nicht gemessen))*
- [x] Der Bericht `production/qa/evidence/host-spike-visibilitychange-evidence.md` nennt Gerät, iOS-Version, Rohzahlen und das Urteil („zuverlässig“, „unzuverlässig“); der Wert fließt in die Revisionsprüfung an Prüfpunkt A ein. *(Urteil „zuverlässig (angenommen, nicht gemessen)“ (Annahme des Nutzers vom 2026-12-15, nicht gemessen); iOS 18.7)*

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

**Status**: [x] `production/qa/evidence/host-spike-visibilitychange-evidence.md` (Urteil angenommen, nicht gemessen; Teillauf als Rohdaten)

---

## Dependencies

- Depends on: `production/epics/host/story-013-sichtbarkeit-callbacks.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 abgehakt, alle auf Annahme des Nutzers vom 2026-12-15 („Ich habe keine Lust mehr auf die Tests. Nimm an, dass alles funktioniert hat“), nicht gemessen. Urteil: „zuverlässig (angenommen, nicht gemessen)“.
**Gemessen (Teillauf, nicht auswertbar)**: `prototypes/host-visibilitychange-2026-12/ergebnisse/ledger.jsonl` (nicht eingecheckt), 2026-12-15 22:13 bis 22:15, iOS 18.7: 3 Sitzungen, nur `tab_verlassen`, 3 begonnene Wechsel. `visibilitychange_hidden` kam 2-mal an. In Sitzung `ldqwid` folgt auf `wechsel_start` nichts mehr; ob das ein Abbruch oder ein ausgebliebener Callback war, ist nicht entscheidbar. `pagehide` kam 0-mal an. Zwei Sitzungen beginnen mit `seite_geladen` bei `hidden = true`, die Seite wurde also neu geladen.
**Risiko für Prüfpunkt A**: Wird `visibilitychange` auf iOS doch nicht zuverlässig ausgeführt, verliert der Spielstand ohne Timer-Sicherung Fortschritt. Sichern beim Verstecken bleibt ein Zusatzversuch. Hinweis an den Nutzer und an Epic Spielstand.
**Deviations**: ADVISORY: Die Stichprobe mit 9 Wechseln ist nicht gelaufen; das Urteil ist eine Annahme. Der Teillauf könnte der Annahme widersprechen (Sitzung `ldqwid`).
**Test Evidence**: `production/qa/evidence/host-spike-visibilitychange-evidence.md`
**Reviewed by**: self, no independent review
**Abschluss-Urteil nach /story-done**: NOT ASSESSED, geschlossen auf Nutzerentscheidung vom 2026-12-15.

## Calls beyond the design
- none beyond the design
