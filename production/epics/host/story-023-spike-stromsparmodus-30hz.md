# Story 023: Spike, 30-Hz-Takt im iOS-Stromsparmodus

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/simulationskern.md` (Formel `scheiben_budget`; Z. 498)
**Requirement**: Gerätefrage (4) aus ADR-0003; stützt den 30-Hz-Deckel aus Story 016

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Liegt `frame_us` über das ganze Fenster bei mindestens 30 000 µs, wertet der Host das als Stromsparmodus und meldet `gedrosselt`. Dass iOS im Stromsparmodus `requestAnimationFrame` auf 30 Hz senkt, ist **zu prüfen**. Die Kern-Formel klemmt bei 30 Hz auf `budget_max_us`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Messung am Gerät mit dem Messbau-Preset; die Rate zählt `Engine.get_process_frames()` je Sekunde (wie Story 020).

**Control Manifest Rules (this layer)**:
- Required: Der 30-Hz-Deckel gilt nur, wenn `frame_us` über das ganze Fenster bei mindestens 30 000 µs liegt.
- Required: Auslieferung nur über HTTPS.
- Forbidden: Keine Änderung der Schwellen in dieser Story; Befunde gehen an den Nutzer.

---

## Acceptance Criteria

- [x] Auf dem iPhone 18 Pro liefert der Messbau-Build die Rate je Sekunde mit ausgeschaltetem und eingeschaltetem Stromsparmodus, je mindestens 30 s. (Annahme des Nutzers vom 2026-12-15, nicht gemessen)
- [x] Der Bericht `production/qa/evidence/host-spike-stromsparmodus-evidence.md` nennt Rohwerte, iOS-Version und das Urteil („senkt auf 30 Hz“ oder „nicht“); bei „senkt auf 30 Hz“ zeigt er, dass `frame_us` den Wert 30 000 erreicht und `gedrosselt` wahr wird. *(Keine Rohwerte; Urteil „nicht gemessen; der 30-Hz-Deckel bleibt als Reserve“ (Annahme des Nutzers vom 2026-12-15, nicht gemessen))*
- [x] Der Bericht hält fest, wenn die Rate zwischen 30 und 60 Hz schwankt (Grenzfall des Fensters). (Annahme des Nutzers vom 2026-12-15, nicht gemessen)

---

## Implementation Notes

- Den Stromsparmodus schaltet ein Mensch am Gerät; die Auswertung liest die Zahlen aus dem Bericht des Messbau-Builds.
- Fällt der Befund „nicht 30 Hz“ aus, bleibt der Deckel als Reserve; die Schwelle ändert nur der Nutzer.

---

## Out of Scope

- Implementierung des Deckels: Story 016
- Dauerlast (Akku, Wärme) an Prüfpunkt A

---

## Files

- `prototypes/host-visibilitychange-2026-12/` (Testbau: `web/index.html`, `server.py`, `ANLEITUNG.md`; Stand 2026-12-14)
- `production/qa/evidence/host-spike-stromsparmodus-evidence.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: dokumentierter Playtest `production/qa/evidence/host-spike-stromsparmodus-evidence.md`.

**Status**: [x] `production/qa/evidence/host-spike-stromsparmodus-evidence.md` (nicht gemessen; Abschluss auf Nutzerentscheidung vom 2026-12-15)

---

## Dependencies

- Depends on: `production/epics/host/story-016-drosselung-durchsatz-proxy.md`, `production/epics/host/story-001-export-presets-spieler-messbau.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 abgehakt, alle auf Annahme des Nutzers vom 2026-12-15 („Ich habe keine Lust mehr auf die Tests. Nimm an, dass alles funktioniert hat“), nicht gemessen. Es gibt keine Rohwerte; in `prototypes/host-visibilitychange-2026-12/ergebnisse/` liegt keine `bericht-*.json`.
**Urteil**: „nicht gemessen; der 30-Hz-Deckel bleibt als Reserve“, nach der Regel der Implementation Notes. Schwellen und Deckel aus Story 016 bleiben unverändert.
**Deviations**: ADVISORY: kein Messwert. Ob iOS im Stromsparmodus auf 30 Hz senkt, bleibt offen für Prüfpunkt A.
**Test Evidence**: `production/qa/evidence/host-spike-stromsparmodus-evidence.md`
**Reviewed by**: self, no independent review
**Abschluss-Urteil nach /story-done**: NOT ASSESSED, geschlossen auf Nutzerentscheidung vom 2026-12-15.

## Calls beyond the design
- none beyond the design
