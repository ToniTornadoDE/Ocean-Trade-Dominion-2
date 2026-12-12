# Story 007: HostScheiben, Überzugsregel

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/simulationskern.md` (Formeln, `scheiben_budget`; Bildzeit nicht überziehen)
**Requirement**: Überzugsregel nach ADR-0003 §4; kein eigenes Host-TR (Budgettreue trägt TR-kern-013 im Epic Simulationskern)

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Liegt der Median der Bildabstände über 60 Bilder mehr als `reserve_us` über dem Soll-Takt, senkt der Host das Budget schrittweise um `reserve_us` bis höchstens `budget_min_us`. Hält das Fenster wieder, steigt das Budget zurück. `reserve_us` muss mindestens 1 000 µs betragen.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Rein rechnerisch; Messung im Web gehört zur Dauerlast an Prüfpunkt A.

**Control Manifest Rules (this layer)**:
- Required: Überzugsregel mit 60-Bilder-Fenster, Schritt `reserve_us`, Untergrenze `budget_min_us`.
- Required: `reserve_us` ≥ 1 000 µs (Safari-Auflösung 1 ms).
- Guardrail: Host im Leerlauf unter 0,2 ms je Iteration (zu messen).

---

## Acceptance Criteria

- [ ] Liegt der Median der letzten 60 Abstände mehr als `reserve_us` über dem Soll-Takt, sinkt das Budget je Auswertung um `reserve_us`, nie unter `budget_min_us`.
- [ ] Hält ein Fenster den Soll-Takt wieder, steigt das Budget schrittweise um `reserve_us` zurück, nie über den Wert der Formel aus Story 006.
- [ ] Ein `reserve_us` unter 1 000 wird beim Laden der Einstellungen abgelehnt (Test mit 999 und 1 000).
- [ ] Der Zustand der Regel wird nur über Bildabstände verändert, nicht über eine Uhr, damit der Test deterministisch bleibt.

---

## Implementation Notes

- Die Auswertung läuft einmal je 60 Bilder im Host-`_process`, nicht je Bild.
- Soll-Takt ist `frame_us` des Zielgeräts aus der Klasse-B-Datei; der gemessene Median ist ein anderer Wert (nicht verwechseln).

---

## Out of Scope

- Budget-Formel und Bildkosten: Story 006
- Dauerlast-Messung (Prüfpunkt A, Messliste)

---

## Files

- `src/host/host_scheiben.gd`
- `tests/unit/host/host_scheiben_ueberzug_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_scheiben_ueberzug_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-006-host-scheiben-messen-und-budget.md`
- Unlocks: `production/epics/host/story-008-host-knoten-hauptschleife.md`
