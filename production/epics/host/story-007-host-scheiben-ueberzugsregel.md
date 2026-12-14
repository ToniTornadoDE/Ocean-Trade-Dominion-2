# Story 007: HostScheiben, Überzugsregel

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] Liegt der Median der letzten 60 Abstände mehr als `reserve_us` über dem Soll-Takt, sinkt das Budget je Auswertung um `reserve_us`, nie unter `budget_min_us`.
- [x] Hält ein Fenster den Soll-Takt wieder, steigt das Budget schrittweise um `reserve_us` zurück, nie über den Wert der Formel aus Story 006.
- [x] Ein `reserve_us` unter 1 000 wird beim Laden der Einstellungen abgelehnt (Test mit 999 und 1 000).
- [x] Der Zustand der Regel wird nur über Bildabstände verändert, nicht über eine Uhr, damit der Test deterministisch bleibt.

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

**Status**: [x] `tests/unit/host/host_scheiben_ueberzug_test.gd`, 8 Tests grün (2026-12-14)

---

## Dependencies

- Depends on: `production/epics/host/story-006-host-scheiben-messen-und-budget.md`
- Unlocks: `production/epics/host/story-008-host-knoten-hauptschleife.md`

---

## Completion Notes

**Completed**: 2026-12-14. Tests: 8 in `host_scheiben_ueberzug_test.gd` (Fixture `tests/fixtures/host/scheiben_werte.json` aus Story 006).

- Umsetzung in `HostScheiben`: `abstand_melden` wertet nach je 60 Abständen aus (`_ueberzug_auswerten`); Stufen senken das Budget um `reserve_us`; Obergrenze der Stufen `ceil((budget_max_us - budget_min_us) / reserve_us)`, damit sie nicht unbegrenzt wachsen und die Erholung sofort beginnt. `ueberzug_stufen()` liest den Zustand (für Tests und Messbau).
- Entscheidungen: Die Auswertung hängt in `abstand_melden` (zählt Bildabstände), nicht in einer eigenen Methode des Host-`_process`; so bleibt sie ohne Uhr deterministisch, und Story 008 ruft nur `abstand_melden` je Bild. Median über 60 (gerade Anzahl) = abgerundeter Mittelwert der beiden mittleren Werte. Schwelle ist strikt „mehr als `reserve_us`“ über dem Soll-Takt (`Werte.frame_us`).
- `reserve_us` < 1 000 lehnt `Werte.aus_dictionary` ab (Ergebnis `null`). Der Lader aus Weltdaten prüft denselben Bereich nach ADR-0004 §6; diese Prüfung im Host ist die zweite Absicherung.
- Offen: Dauerlast-Messung im Web (Prüfpunkt A) und Leerlauf-Guardrail (< 0,2 ms) sind nicht Teil dieser Story.
